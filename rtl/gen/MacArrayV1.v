// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MacArrayV1
// Git hash  : a524a8776051a8fc9dbcb1ae15443640b2378f9f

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
  wire       [4:0]    _zz__zz_fp_products_0;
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
  wire       [4:0]    _zz__zz_fp_products_1;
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
  wire       [4:0]    _zz__zz_fp_products_2;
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
  wire       [4:0]    _zz__zz_fp_products_3;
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
  wire       [4:0]    _zz__zz_fp_products_4;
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
  wire       [4:0]    _zz__zz_fp_products_5;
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
  wire       [4:0]    _zz__zz_fp_products_6;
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
  wire       [4:0]    _zz__zz_fp_products_7;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_0;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_1;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_2;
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
  wire       [4:0]    _zz__zz_fp_sum_l0_3;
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
  wire       [4:0]    _zz__zz_fp_sum_l1_0;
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
  wire       [4:0]    _zz__zz_fp_sum_l1_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_20;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_20_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_20_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_20_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_13;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_13_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_13_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_13_3;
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
  wire       [31:0]   _zz__zz_when_MacArrayV1_l201_1;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_2;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_2_1;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l251_2_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_1;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_2;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l257_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_0;
  wire       [31:0]   _zz__zz_when_MacArrayV1_l201_3;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_5;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_5_1;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l251_5_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_1_1;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_1_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_1_3;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l257_1_4;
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
  wire       [4:0]    _zz__zz_dequant_fp16_1;
  wire       [31:0]   _zz__zz_when_MacArrayV1_l201_5;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_8;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_8_1;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l251_8_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_2_1;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_2_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_2_3;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l257_2_4;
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
  wire       [4:0]    _zz__zz_dequant_fp16_2;
  wire       [31:0]   _zz__zz_when_MacArrayV1_l201_7;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_11;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_11_1;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l251_11_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_3_1;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_3_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_3_3;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l257_3_4;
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
  wire       [4:0]    _zz__zz_dequant_fp16_3;
  wire       [31:0]   _zz__zz_when_MacArrayV1_l201_9;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_14;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_14_1;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l251_14_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_4;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_4_1;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_4_2;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l257_4_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_4;
  wire       [31:0]   _zz__zz_when_MacArrayV1_l201_11;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_17;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_17_1;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l251_17_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_5;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_5_1;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_5_2;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l257_5_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_5;
  wire       [31:0]   _zz__zz_when_MacArrayV1_l201_13;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_20;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_20_1;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l251_20_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_6;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_6_1;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_6_2;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l257_6_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_6;
  wire       [31:0]   _zz__zz_when_MacArrayV1_l201_15;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_23;
  wire       [10:0]   _zz__zz_when_MacArrayV1_l251_23_1;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l251_23_2;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_7;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_7_1;
  wire       [6:0]    _zz__zz_when_MacArrayV1_l257_7_2;
  wire       [0:0]    _zz__zz_when_MacArrayV1_l257_7_3;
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
  wire       [4:0]    _zz__zz_dequant_fp16_7;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_23;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_23_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_23_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_23_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_15;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_15_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_15_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_15_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_6_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_6_9;
  wire       [4:0]    _zz__zz_accum_fp_0;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_26;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_26_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_26_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_26_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_17;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_17_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_17_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_17_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_7_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_7_9;
  wire       [4:0]    _zz__zz_accum_fp_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_29;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_29_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_29_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_29_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_19;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_19_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_19_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_19_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_7;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_8_8;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_8_9;
  wire       [4:0]    _zz__zz_accum_fp_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_32;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_32_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_32_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_32_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_21;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_21_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_21_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_21_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_9_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_9_8;
  wire       [4:0]    _zz__zz_accum_fp_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_35;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_35_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_35_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_35_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_23;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_23_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_23_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_23_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_10_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_10_8;
  wire       [4:0]    _zz__zz_accum_fp_4;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_38;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_38_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_38_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_38_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_25;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_25_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_25_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_25_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_11_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_11_8;
  wire       [4:0]    _zz__zz_accum_fp_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_41;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_41_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_41_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_41_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_27;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_27_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_27_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_27_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_12_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_12_8;
  wire       [4:0]    _zz__zz_accum_fp_6;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_44;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_44_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_44_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l232_44_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_29;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l298_29_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l298_29_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l298_29_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_3;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_4;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_5;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_6;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l304_13_7;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l304_13_8;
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
  wire       [15:0]   _zz_when_Fp16Ops_l76;
  wire       [15:0]   _zz_when_Fp16Ops_l76_1;
  wire       [15:0]   _zz_when_Fp16Ops_l76_2;
  wire       [15:0]   _zz_when_Fp16Ops_l76_3;
  reg        [15:0]   _zz_fp_products_0;
  wire                _zz_fp_products_0_1;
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
  reg        [9:0]    _zz_fp_products_0_2;
  wire                when_Fp16Ops_l128;
  wire                when_Fp16Ops_l130;
  wire                when_Fp16Ops_l78;
  wire                when_Fp16Ops_l80;
  wire                when_Fp16Ops_l82;
  wire       [15:0]   _zz_when_Fp16Ops_l76_4;
  wire       [15:0]   _zz_when_Fp16Ops_l76_5;
  wire       [15:0]   _zz_when_Fp16Ops_l76_6;
  wire       [15:0]   _zz_when_Fp16Ops_l76_7;
  reg        [15:0]   _zz_fp_products_1;
  wire                _zz_fp_products_1_1;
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
  reg        [9:0]    _zz_fp_products_1_2;
  wire                when_Fp16Ops_l128_1;
  wire                when_Fp16Ops_l130_1;
  wire                when_Fp16Ops_l78_1;
  wire                when_Fp16Ops_l80_1;
  wire                when_Fp16Ops_l82_1;
  wire       [15:0]   _zz_when_Fp16Ops_l76_8;
  wire       [15:0]   _zz_when_Fp16Ops_l76_9;
  wire       [15:0]   _zz_when_Fp16Ops_l76_10;
  wire       [15:0]   _zz_when_Fp16Ops_l76_11;
  reg        [15:0]   _zz_fp_products_2;
  wire                _zz_fp_products_2_1;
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
  reg        [9:0]    _zz_fp_products_2_2;
  wire                when_Fp16Ops_l128_2;
  wire                when_Fp16Ops_l130_2;
  wire                when_Fp16Ops_l78_2;
  wire                when_Fp16Ops_l80_2;
  wire                when_Fp16Ops_l82_2;
  wire       [15:0]   _zz_when_Fp16Ops_l76_12;
  wire       [15:0]   _zz_when_Fp16Ops_l76_13;
  wire       [15:0]   _zz_when_Fp16Ops_l76_14;
  wire       [15:0]   _zz_when_Fp16Ops_l76_15;
  reg        [15:0]   _zz_fp_products_3;
  wire                _zz_fp_products_3_1;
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
  reg        [9:0]    _zz_fp_products_3_2;
  wire                when_Fp16Ops_l128_3;
  wire                when_Fp16Ops_l130_3;
  wire                when_Fp16Ops_l78_3;
  wire                when_Fp16Ops_l80_3;
  wire                when_Fp16Ops_l82_3;
  wire       [15:0]   _zz_when_Fp16Ops_l76_16;
  wire       [15:0]   _zz_when_Fp16Ops_l76_17;
  wire       [15:0]   _zz_when_Fp16Ops_l76_18;
  wire       [15:0]   _zz_when_Fp16Ops_l76_19;
  reg        [15:0]   _zz_fp_products_4;
  wire                _zz_fp_products_4_1;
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
  reg        [9:0]    _zz_fp_products_4_2;
  wire                when_Fp16Ops_l128_4;
  wire                when_Fp16Ops_l130_4;
  wire                when_Fp16Ops_l78_4;
  wire                when_Fp16Ops_l80_4;
  wire                when_Fp16Ops_l82_4;
  wire       [15:0]   _zz_when_Fp16Ops_l76_20;
  wire       [15:0]   _zz_when_Fp16Ops_l76_21;
  wire       [15:0]   _zz_when_Fp16Ops_l76_22;
  wire       [15:0]   _zz_when_Fp16Ops_l76_23;
  reg        [15:0]   _zz_fp_products_5;
  wire                _zz_fp_products_5_1;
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
  reg        [9:0]    _zz_fp_products_5_2;
  wire                when_Fp16Ops_l128_5;
  wire                when_Fp16Ops_l130_5;
  wire                when_Fp16Ops_l78_5;
  wire                when_Fp16Ops_l80_5;
  wire                when_Fp16Ops_l82_5;
  wire       [15:0]   _zz_when_Fp16Ops_l76_24;
  wire       [15:0]   _zz_when_Fp16Ops_l76_25;
  wire       [15:0]   _zz_when_Fp16Ops_l76_26;
  wire       [15:0]   _zz_when_Fp16Ops_l76_27;
  reg        [15:0]   _zz_fp_products_6;
  wire                _zz_fp_products_6_1;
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
  reg        [9:0]    _zz_fp_products_6_2;
  wire                when_Fp16Ops_l128_6;
  wire                when_Fp16Ops_l130_6;
  wire                when_Fp16Ops_l78_6;
  wire                when_Fp16Ops_l80_6;
  wire                when_Fp16Ops_l82_6;
  wire       [15:0]   _zz_when_Fp16Ops_l76_28;
  wire       [15:0]   _zz_when_Fp16Ops_l76_29;
  wire       [15:0]   _zz_when_Fp16Ops_l76_30;
  wire       [15:0]   _zz_when_Fp16Ops_l76_31;
  reg        [15:0]   _zz_fp_products_7;
  wire                _zz_fp_products_7_1;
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
  reg        [9:0]    _zz_fp_products_7_2;
  wire                when_Fp16Ops_l128_7;
  wire                when_Fp16Ops_l130_7;
  wire                when_Fp16Ops_l78_7;
  wire                when_Fp16Ops_l80_7;
  wire                when_Fp16Ops_l82_7;
  wire       [15:0]   fp_sum_l0_0;
  wire       [15:0]   fp_sum_l0_1;
  wire       [15:0]   fp_sum_l0_2;
  wire       [15:0]   fp_sum_l0_3;
  wire       [15:0]   _zz_when_Fp16Ops_l184;
  wire       [15:0]   _zz_when_Fp16Ops_l186;
  reg        [15:0]   _zz_fp_sum_l0_0;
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
  reg        [9:0]    _zz_fp_sum_l0_0_1;
  wire                when_Fp16Ops_l304;
  wire                when_Fp16Ops_l306;
  wire                when_Fp16Ops_l172;
  wire                when_Fp16Ops_l182;
  wire       [15:0]   _zz_when_Fp16Ops_l184_1;
  wire       [15:0]   _zz_when_Fp16Ops_l186_1;
  reg        [15:0]   _zz_fp_sum_l0_1;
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
  reg        [9:0]    _zz_fp_sum_l0_1_1;
  wire                when_Fp16Ops_l304_1;
  wire                when_Fp16Ops_l306_1;
  wire                when_Fp16Ops_l172_1;
  wire                when_Fp16Ops_l182_1;
  wire       [15:0]   _zz_when_Fp16Ops_l184_2;
  wire       [15:0]   _zz_when_Fp16Ops_l186_2;
  reg        [15:0]   _zz_fp_sum_l0_2;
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
  reg        [9:0]    _zz_fp_sum_l0_2_1;
  wire                when_Fp16Ops_l304_2;
  wire                when_Fp16Ops_l306_2;
  wire                when_Fp16Ops_l172_2;
  wire                when_Fp16Ops_l182_2;
  wire       [15:0]   _zz_when_Fp16Ops_l184_3;
  wire       [15:0]   _zz_when_Fp16Ops_l186_3;
  reg        [15:0]   _zz_fp_sum_l0_3;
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
  reg        [9:0]    _zz_fp_sum_l0_3_1;
  wire                when_Fp16Ops_l304_3;
  wire                when_Fp16Ops_l306_3;
  wire                when_Fp16Ops_l172_3;
  wire                when_Fp16Ops_l182_3;
  wire       [15:0]   fp_sum_l1_0;
  wire       [15:0]   fp_sum_l1_1;
  wire       [15:0]   _zz_when_Fp16Ops_l184_4;
  wire       [15:0]   _zz_when_Fp16Ops_l186_4;
  reg        [15:0]   _zz_fp_sum_l1_0;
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
  reg        [9:0]    _zz_fp_sum_l1_0_1;
  wire                when_Fp16Ops_l304_4;
  wire                when_Fp16Ops_l306_4;
  wire                when_Fp16Ops_l172_4;
  wire                when_Fp16Ops_l182_4;
  wire       [15:0]   _zz_when_Fp16Ops_l184_5;
  wire       [15:0]   _zz_when_Fp16Ops_l186_5;
  reg        [15:0]   _zz_fp_sum_l1_1;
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
  reg        [9:0]    _zz_fp_sum_l1_1_1;
  wire                when_Fp16Ops_l304_5;
  wire                when_Fp16Ops_l306_5;
  wire                when_Fp16Ops_l172_5;
  wire                when_Fp16Ops_l182_5;
  wire       [15:0]   _zz_fp_dot_result;
  wire       [15:0]   _zz_fp_dot_result_1;
  reg        [15:0]   fp_dot_result;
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
  wire                _zz_fp_dot_result_2;
  wire       [4:0]    _zz_fp_dot_result_3;
  wire       [4:0]    _zz_when_Fp16Ops_l213_26;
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
  wire       [7:0]    _zz_fp_dot_result_4;
  reg        [9:0]    _zz_fp_dot_result_5;
  wire                when_Fp16Ops_l304_6;
  wire                when_Fp16Ops_l306_6;
  wire                when_Fp16Ops_l172_6;
  wire                when_Fp16Ops_l182_6;
  wire       [2:0]    fp_row_idx;
  wire       [15:0]   dequant_fp16_0;
  wire       [15:0]   dequant_fp16_1;
  wire       [15:0]   dequant_fp16_2;
  wire       [15:0]   dequant_fp16_3;
  wire       [15:0]   dequant_fp16_4;
  wire       [15:0]   dequant_fp16_5;
  wire       [15:0]   dequant_fp16_6;
  wire       [15:0]   dequant_fp16_7;
  reg        [15:0]   _zz_when_Fp16Ops_l76_32;
  wire                _zz_when_MacArrayV1_l201;
  wire       [31:0]   _zz_when_MacArrayV1_l201_1;
  wire                when_MacArrayV1_l194;
  reg        [4:0]    _zz_when_MacArrayV1_l213;
  wire                when_MacArrayV1_l201;
  wire                when_MacArrayV1_l201_1;
  wire                when_MacArrayV1_l201_2;
  wire                when_MacArrayV1_l201_3;
  wire                when_MacArrayV1_l201_4;
  wire                when_MacArrayV1_l201_5;
  wire                when_MacArrayV1_l201_6;
  wire                when_MacArrayV1_l201_7;
  wire                when_MacArrayV1_l201_8;
  wire                when_MacArrayV1_l201_9;
  wire                when_MacArrayV1_l201_10;
  wire                when_MacArrayV1_l201_11;
  wire                when_MacArrayV1_l201_12;
  wire                when_MacArrayV1_l201_13;
  wire                when_MacArrayV1_l201_14;
  wire                when_MacArrayV1_l201_15;
  wire                when_MacArrayV1_l201_16;
  wire                when_MacArrayV1_l201_17;
  wire                when_MacArrayV1_l201_18;
  wire                when_MacArrayV1_l201_19;
  wire                when_MacArrayV1_l201_20;
  wire                when_MacArrayV1_l201_21;
  wire                when_MacArrayV1_l201_22;
  wire                when_MacArrayV1_l201_23;
  wire                when_MacArrayV1_l201_24;
  wire                when_MacArrayV1_l201_25;
  wire                when_MacArrayV1_l201_26;
  wire                when_MacArrayV1_l201_27;
  wire                when_MacArrayV1_l201_28;
  wire                when_MacArrayV1_l201_29;
  wire                when_MacArrayV1_l201_30;
  reg        [9:0]    _zz_when_MacArrayV1_l251;
  reg                 _zz_when_MacArrayV1_l251_1;
  wire                when_MacArrayV1_l213;
  wire                when_MacArrayV1_l214;
  wire                when_MacArrayV1_l215;
  wire                when_MacArrayV1_l216;
  wire                when_MacArrayV1_l217;
  wire                when_MacArrayV1_l218;
  wire                when_MacArrayV1_l219;
  wire                when_MacArrayV1_l220;
  wire                when_MacArrayV1_l221;
  wire                when_MacArrayV1_l222;
  wire                when_MacArrayV1_l223;
  wire                when_MacArrayV1_l224;
  wire                when_MacArrayV1_l225;
  wire                when_MacArrayV1_l226;
  wire                when_MacArrayV1_l227;
  wire                when_MacArrayV1_l228;
  wire                when_MacArrayV1_l229;
  wire                when_MacArrayV1_l230;
  wire                when_MacArrayV1_l231;
  wire                when_MacArrayV1_l232;
  wire                when_MacArrayV1_l233;
  wire                when_MacArrayV1_l234;
  wire                when_MacArrayV1_l235;
  wire                when_MacArrayV1_l236;
  wire                when_MacArrayV1_l237;
  wire                when_MacArrayV1_l238;
  wire                when_MacArrayV1_l239;
  wire                when_MacArrayV1_l240;
  wire                when_MacArrayV1_l241;
  wire                when_MacArrayV1_l242;
  wire                when_MacArrayV1_l243;
  wire       [10:0]   _zz_when_MacArrayV1_l251_2;
  wire                when_MacArrayV1_l251;
  wire       [6:0]    _zz_when_MacArrayV1_l257;
  reg        [9:0]    _zz_when_Fp16Ops_l76_33;
  wire                when_MacArrayV1_l257;
  wire                when_MacArrayV1_l259;
  wire       [15:0]   _zz_when_Fp16Ops_l76_34;
  wire       [15:0]   _zz_when_Fp16Ops_l76_35;
  reg        [15:0]   _zz_dequant_fp16_0;
  wire                _zz_dequant_fp16_0_1;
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
  reg        [9:0]    _zz_dequant_fp16_0_2;
  wire                when_Fp16Ops_l128_8;
  wire                when_Fp16Ops_l130_8;
  wire                when_Fp16Ops_l78_8;
  wire                when_Fp16Ops_l80_8;
  wire                when_Fp16Ops_l82_8;
  reg        [15:0]   _zz_when_Fp16Ops_l76_36;
  wire                _zz_when_MacArrayV1_l201_2;
  wire       [31:0]   _zz_when_MacArrayV1_l201_3;
  wire                when_MacArrayV1_l194_1;
  reg        [4:0]    _zz_when_MacArrayV1_l213_1;
  wire                when_MacArrayV1_l201_31;
  wire                when_MacArrayV1_l201_32;
  wire                when_MacArrayV1_l201_33;
  wire                when_MacArrayV1_l201_34;
  wire                when_MacArrayV1_l201_35;
  wire                when_MacArrayV1_l201_36;
  wire                when_MacArrayV1_l201_37;
  wire                when_MacArrayV1_l201_38;
  wire                when_MacArrayV1_l201_39;
  wire                when_MacArrayV1_l201_40;
  wire                when_MacArrayV1_l201_41;
  wire                when_MacArrayV1_l201_42;
  wire                when_MacArrayV1_l201_43;
  wire                when_MacArrayV1_l201_44;
  wire                when_MacArrayV1_l201_45;
  wire                when_MacArrayV1_l201_46;
  wire                when_MacArrayV1_l201_47;
  wire                when_MacArrayV1_l201_48;
  wire                when_MacArrayV1_l201_49;
  wire                when_MacArrayV1_l201_50;
  wire                when_MacArrayV1_l201_51;
  wire                when_MacArrayV1_l201_52;
  wire                when_MacArrayV1_l201_53;
  wire                when_MacArrayV1_l201_54;
  wire                when_MacArrayV1_l201_55;
  wire                when_MacArrayV1_l201_56;
  wire                when_MacArrayV1_l201_57;
  wire                when_MacArrayV1_l201_58;
  wire                when_MacArrayV1_l201_59;
  wire                when_MacArrayV1_l201_60;
  wire                when_MacArrayV1_l201_61;
  reg        [9:0]    _zz_when_MacArrayV1_l251_3;
  reg                 _zz_when_MacArrayV1_l251_4;
  wire                when_MacArrayV1_l213_1;
  wire                when_MacArrayV1_l214_1;
  wire                when_MacArrayV1_l215_1;
  wire                when_MacArrayV1_l216_1;
  wire                when_MacArrayV1_l217_1;
  wire                when_MacArrayV1_l218_1;
  wire                when_MacArrayV1_l219_1;
  wire                when_MacArrayV1_l220_1;
  wire                when_MacArrayV1_l221_1;
  wire                when_MacArrayV1_l222_1;
  wire                when_MacArrayV1_l223_1;
  wire                when_MacArrayV1_l224_1;
  wire                when_MacArrayV1_l225_1;
  wire                when_MacArrayV1_l226_1;
  wire                when_MacArrayV1_l227_1;
  wire                when_MacArrayV1_l228_1;
  wire                when_MacArrayV1_l229_1;
  wire                when_MacArrayV1_l230_1;
  wire                when_MacArrayV1_l231_1;
  wire                when_MacArrayV1_l232_1;
  wire                when_MacArrayV1_l233_1;
  wire                when_MacArrayV1_l234_1;
  wire                when_MacArrayV1_l235_1;
  wire                when_MacArrayV1_l236_1;
  wire                when_MacArrayV1_l237_1;
  wire                when_MacArrayV1_l238_1;
  wire                when_MacArrayV1_l239_1;
  wire                when_MacArrayV1_l240_1;
  wire                when_MacArrayV1_l241_1;
  wire                when_MacArrayV1_l242_1;
  wire                when_MacArrayV1_l243_1;
  wire       [10:0]   _zz_when_MacArrayV1_l251_5;
  wire                when_MacArrayV1_l251_1;
  wire       [6:0]    _zz_when_MacArrayV1_l257_1;
  reg        [9:0]    _zz_when_Fp16Ops_l76_37;
  wire                when_MacArrayV1_l257_1;
  wire                when_MacArrayV1_l259_1;
  wire       [15:0]   _zz_when_Fp16Ops_l76_38;
  wire       [15:0]   _zz_when_Fp16Ops_l76_39;
  reg        [15:0]   _zz_dequant_fp16_1;
  wire                _zz_dequant_fp16_1_1;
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
  reg        [9:0]    _zz_dequant_fp16_1_2;
  wire                when_Fp16Ops_l128_9;
  wire                when_Fp16Ops_l130_9;
  wire                when_Fp16Ops_l78_9;
  wire                when_Fp16Ops_l80_9;
  wire                when_Fp16Ops_l82_9;
  reg        [15:0]   _zz_when_Fp16Ops_l76_40;
  wire                _zz_when_MacArrayV1_l201_4;
  wire       [31:0]   _zz_when_MacArrayV1_l201_5;
  wire                when_MacArrayV1_l194_2;
  reg        [4:0]    _zz_when_MacArrayV1_l213_2;
  wire                when_MacArrayV1_l201_62;
  wire                when_MacArrayV1_l201_63;
  wire                when_MacArrayV1_l201_64;
  wire                when_MacArrayV1_l201_65;
  wire                when_MacArrayV1_l201_66;
  wire                when_MacArrayV1_l201_67;
  wire                when_MacArrayV1_l201_68;
  wire                when_MacArrayV1_l201_69;
  wire                when_MacArrayV1_l201_70;
  wire                when_MacArrayV1_l201_71;
  wire                when_MacArrayV1_l201_72;
  wire                when_MacArrayV1_l201_73;
  wire                when_MacArrayV1_l201_74;
  wire                when_MacArrayV1_l201_75;
  wire                when_MacArrayV1_l201_76;
  wire                when_MacArrayV1_l201_77;
  wire                when_MacArrayV1_l201_78;
  wire                when_MacArrayV1_l201_79;
  wire                when_MacArrayV1_l201_80;
  wire                when_MacArrayV1_l201_81;
  wire                when_MacArrayV1_l201_82;
  wire                when_MacArrayV1_l201_83;
  wire                when_MacArrayV1_l201_84;
  wire                when_MacArrayV1_l201_85;
  wire                when_MacArrayV1_l201_86;
  wire                when_MacArrayV1_l201_87;
  wire                when_MacArrayV1_l201_88;
  wire                when_MacArrayV1_l201_89;
  wire                when_MacArrayV1_l201_90;
  wire                when_MacArrayV1_l201_91;
  wire                when_MacArrayV1_l201_92;
  reg        [9:0]    _zz_when_MacArrayV1_l251_6;
  reg                 _zz_when_MacArrayV1_l251_7;
  wire                when_MacArrayV1_l213_2;
  wire                when_MacArrayV1_l214_2;
  wire                when_MacArrayV1_l215_2;
  wire                when_MacArrayV1_l216_2;
  wire                when_MacArrayV1_l217_2;
  wire                when_MacArrayV1_l218_2;
  wire                when_MacArrayV1_l219_2;
  wire                when_MacArrayV1_l220_2;
  wire                when_MacArrayV1_l221_2;
  wire                when_MacArrayV1_l222_2;
  wire                when_MacArrayV1_l223_2;
  wire                when_MacArrayV1_l224_2;
  wire                when_MacArrayV1_l225_2;
  wire                when_MacArrayV1_l226_2;
  wire                when_MacArrayV1_l227_2;
  wire                when_MacArrayV1_l228_2;
  wire                when_MacArrayV1_l229_2;
  wire                when_MacArrayV1_l230_2;
  wire                when_MacArrayV1_l231_2;
  wire                when_MacArrayV1_l232_2;
  wire                when_MacArrayV1_l233_2;
  wire                when_MacArrayV1_l234_2;
  wire                when_MacArrayV1_l235_2;
  wire                when_MacArrayV1_l236_2;
  wire                when_MacArrayV1_l237_2;
  wire                when_MacArrayV1_l238_2;
  wire                when_MacArrayV1_l239_2;
  wire                when_MacArrayV1_l240_2;
  wire                when_MacArrayV1_l241_2;
  wire                when_MacArrayV1_l242_2;
  wire                when_MacArrayV1_l243_2;
  wire       [10:0]   _zz_when_MacArrayV1_l251_8;
  wire                when_MacArrayV1_l251_2;
  wire       [6:0]    _zz_when_MacArrayV1_l257_2;
  reg        [9:0]    _zz_when_Fp16Ops_l76_41;
  wire                when_MacArrayV1_l257_2;
  wire                when_MacArrayV1_l259_2;
  wire       [15:0]   _zz_when_Fp16Ops_l76_42;
  wire       [15:0]   _zz_when_Fp16Ops_l76_43;
  reg        [15:0]   _zz_dequant_fp16_2;
  wire                _zz_dequant_fp16_2_1;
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
  reg        [9:0]    _zz_dequant_fp16_2_2;
  wire                when_Fp16Ops_l128_10;
  wire                when_Fp16Ops_l130_10;
  wire                when_Fp16Ops_l78_10;
  wire                when_Fp16Ops_l80_10;
  wire                when_Fp16Ops_l82_10;
  reg        [15:0]   _zz_when_Fp16Ops_l76_44;
  wire                _zz_when_MacArrayV1_l201_6;
  wire       [31:0]   _zz_when_MacArrayV1_l201_7;
  wire                when_MacArrayV1_l194_3;
  reg        [4:0]    _zz_when_MacArrayV1_l213_3;
  wire                when_MacArrayV1_l201_93;
  wire                when_MacArrayV1_l201_94;
  wire                when_MacArrayV1_l201_95;
  wire                when_MacArrayV1_l201_96;
  wire                when_MacArrayV1_l201_97;
  wire                when_MacArrayV1_l201_98;
  wire                when_MacArrayV1_l201_99;
  wire                when_MacArrayV1_l201_100;
  wire                when_MacArrayV1_l201_101;
  wire                when_MacArrayV1_l201_102;
  wire                when_MacArrayV1_l201_103;
  wire                when_MacArrayV1_l201_104;
  wire                when_MacArrayV1_l201_105;
  wire                when_MacArrayV1_l201_106;
  wire                when_MacArrayV1_l201_107;
  wire                when_MacArrayV1_l201_108;
  wire                when_MacArrayV1_l201_109;
  wire                when_MacArrayV1_l201_110;
  wire                when_MacArrayV1_l201_111;
  wire                when_MacArrayV1_l201_112;
  wire                when_MacArrayV1_l201_113;
  wire                when_MacArrayV1_l201_114;
  wire                when_MacArrayV1_l201_115;
  wire                when_MacArrayV1_l201_116;
  wire                when_MacArrayV1_l201_117;
  wire                when_MacArrayV1_l201_118;
  wire                when_MacArrayV1_l201_119;
  wire                when_MacArrayV1_l201_120;
  wire                when_MacArrayV1_l201_121;
  wire                when_MacArrayV1_l201_122;
  wire                when_MacArrayV1_l201_123;
  reg        [9:0]    _zz_when_MacArrayV1_l251_9;
  reg                 _zz_when_MacArrayV1_l251_10;
  wire                when_MacArrayV1_l213_3;
  wire                when_MacArrayV1_l214_3;
  wire                when_MacArrayV1_l215_3;
  wire                when_MacArrayV1_l216_3;
  wire                when_MacArrayV1_l217_3;
  wire                when_MacArrayV1_l218_3;
  wire                when_MacArrayV1_l219_3;
  wire                when_MacArrayV1_l220_3;
  wire                when_MacArrayV1_l221_3;
  wire                when_MacArrayV1_l222_3;
  wire                when_MacArrayV1_l223_3;
  wire                when_MacArrayV1_l224_3;
  wire                when_MacArrayV1_l225_3;
  wire                when_MacArrayV1_l226_3;
  wire                when_MacArrayV1_l227_3;
  wire                when_MacArrayV1_l228_3;
  wire                when_MacArrayV1_l229_3;
  wire                when_MacArrayV1_l230_3;
  wire                when_MacArrayV1_l231_3;
  wire                when_MacArrayV1_l232_3;
  wire                when_MacArrayV1_l233_3;
  wire                when_MacArrayV1_l234_3;
  wire                when_MacArrayV1_l235_3;
  wire                when_MacArrayV1_l236_3;
  wire                when_MacArrayV1_l237_3;
  wire                when_MacArrayV1_l238_3;
  wire                when_MacArrayV1_l239_3;
  wire                when_MacArrayV1_l240_3;
  wire                when_MacArrayV1_l241_3;
  wire                when_MacArrayV1_l242_3;
  wire                when_MacArrayV1_l243_3;
  wire       [10:0]   _zz_when_MacArrayV1_l251_11;
  wire                when_MacArrayV1_l251_3;
  wire       [6:0]    _zz_when_MacArrayV1_l257_3;
  reg        [9:0]    _zz_when_Fp16Ops_l76_45;
  wire                when_MacArrayV1_l257_3;
  wire                when_MacArrayV1_l259_3;
  wire       [15:0]   _zz_when_Fp16Ops_l76_46;
  wire       [15:0]   _zz_when_Fp16Ops_l76_47;
  reg        [15:0]   _zz_dequant_fp16_3;
  wire                _zz_dequant_fp16_3_1;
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
  reg        [9:0]    _zz_dequant_fp16_3_2;
  wire                when_Fp16Ops_l128_11;
  wire                when_Fp16Ops_l130_11;
  wire                when_Fp16Ops_l78_11;
  wire                when_Fp16Ops_l80_11;
  wire                when_Fp16Ops_l82_11;
  reg        [15:0]   _zz_when_Fp16Ops_l76_48;
  wire                _zz_when_MacArrayV1_l201_8;
  wire       [31:0]   _zz_when_MacArrayV1_l201_9;
  wire                when_MacArrayV1_l194_4;
  reg        [4:0]    _zz_when_MacArrayV1_l213_4;
  wire                when_MacArrayV1_l201_124;
  wire                when_MacArrayV1_l201_125;
  wire                when_MacArrayV1_l201_126;
  wire                when_MacArrayV1_l201_127;
  wire                when_MacArrayV1_l201_128;
  wire                when_MacArrayV1_l201_129;
  wire                when_MacArrayV1_l201_130;
  wire                when_MacArrayV1_l201_131;
  wire                when_MacArrayV1_l201_132;
  wire                when_MacArrayV1_l201_133;
  wire                when_MacArrayV1_l201_134;
  wire                when_MacArrayV1_l201_135;
  wire                when_MacArrayV1_l201_136;
  wire                when_MacArrayV1_l201_137;
  wire                when_MacArrayV1_l201_138;
  wire                when_MacArrayV1_l201_139;
  wire                when_MacArrayV1_l201_140;
  wire                when_MacArrayV1_l201_141;
  wire                when_MacArrayV1_l201_142;
  wire                when_MacArrayV1_l201_143;
  wire                when_MacArrayV1_l201_144;
  wire                when_MacArrayV1_l201_145;
  wire                when_MacArrayV1_l201_146;
  wire                when_MacArrayV1_l201_147;
  wire                when_MacArrayV1_l201_148;
  wire                when_MacArrayV1_l201_149;
  wire                when_MacArrayV1_l201_150;
  wire                when_MacArrayV1_l201_151;
  wire                when_MacArrayV1_l201_152;
  wire                when_MacArrayV1_l201_153;
  wire                when_MacArrayV1_l201_154;
  reg        [9:0]    _zz_when_MacArrayV1_l251_12;
  reg                 _zz_when_MacArrayV1_l251_13;
  wire                when_MacArrayV1_l213_4;
  wire                when_MacArrayV1_l214_4;
  wire                when_MacArrayV1_l215_4;
  wire                when_MacArrayV1_l216_4;
  wire                when_MacArrayV1_l217_4;
  wire                when_MacArrayV1_l218_4;
  wire                when_MacArrayV1_l219_4;
  wire                when_MacArrayV1_l220_4;
  wire                when_MacArrayV1_l221_4;
  wire                when_MacArrayV1_l222_4;
  wire                when_MacArrayV1_l223_4;
  wire                when_MacArrayV1_l224_4;
  wire                when_MacArrayV1_l225_4;
  wire                when_MacArrayV1_l226_4;
  wire                when_MacArrayV1_l227_4;
  wire                when_MacArrayV1_l228_4;
  wire                when_MacArrayV1_l229_4;
  wire                when_MacArrayV1_l230_4;
  wire                when_MacArrayV1_l231_4;
  wire                when_MacArrayV1_l232_4;
  wire                when_MacArrayV1_l233_4;
  wire                when_MacArrayV1_l234_4;
  wire                when_MacArrayV1_l235_4;
  wire                when_MacArrayV1_l236_4;
  wire                when_MacArrayV1_l237_4;
  wire                when_MacArrayV1_l238_4;
  wire                when_MacArrayV1_l239_4;
  wire                when_MacArrayV1_l240_4;
  wire                when_MacArrayV1_l241_4;
  wire                when_MacArrayV1_l242_4;
  wire                when_MacArrayV1_l243_4;
  wire       [10:0]   _zz_when_MacArrayV1_l251_14;
  wire                when_MacArrayV1_l251_4;
  wire       [6:0]    _zz_when_MacArrayV1_l257_4;
  reg        [9:0]    _zz_when_Fp16Ops_l76_49;
  wire                when_MacArrayV1_l257_4;
  wire                when_MacArrayV1_l259_4;
  wire       [15:0]   _zz_when_Fp16Ops_l76_50;
  wire       [15:0]   _zz_when_Fp16Ops_l76_51;
  reg        [15:0]   _zz_dequant_fp16_4;
  wire                _zz_dequant_fp16_4_1;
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
  reg        [9:0]    _zz_dequant_fp16_4_2;
  wire                when_Fp16Ops_l128_12;
  wire                when_Fp16Ops_l130_12;
  wire                when_Fp16Ops_l78_12;
  wire                when_Fp16Ops_l80_12;
  wire                when_Fp16Ops_l82_12;
  reg        [15:0]   _zz_when_Fp16Ops_l76_52;
  wire                _zz_when_MacArrayV1_l201_10;
  wire       [31:0]   _zz_when_MacArrayV1_l201_11;
  wire                when_MacArrayV1_l194_5;
  reg        [4:0]    _zz_when_MacArrayV1_l213_5;
  wire                when_MacArrayV1_l201_155;
  wire                when_MacArrayV1_l201_156;
  wire                when_MacArrayV1_l201_157;
  wire                when_MacArrayV1_l201_158;
  wire                when_MacArrayV1_l201_159;
  wire                when_MacArrayV1_l201_160;
  wire                when_MacArrayV1_l201_161;
  wire                when_MacArrayV1_l201_162;
  wire                when_MacArrayV1_l201_163;
  wire                when_MacArrayV1_l201_164;
  wire                when_MacArrayV1_l201_165;
  wire                when_MacArrayV1_l201_166;
  wire                when_MacArrayV1_l201_167;
  wire                when_MacArrayV1_l201_168;
  wire                when_MacArrayV1_l201_169;
  wire                when_MacArrayV1_l201_170;
  wire                when_MacArrayV1_l201_171;
  wire                when_MacArrayV1_l201_172;
  wire                when_MacArrayV1_l201_173;
  wire                when_MacArrayV1_l201_174;
  wire                when_MacArrayV1_l201_175;
  wire                when_MacArrayV1_l201_176;
  wire                when_MacArrayV1_l201_177;
  wire                when_MacArrayV1_l201_178;
  wire                when_MacArrayV1_l201_179;
  wire                when_MacArrayV1_l201_180;
  wire                when_MacArrayV1_l201_181;
  wire                when_MacArrayV1_l201_182;
  wire                when_MacArrayV1_l201_183;
  wire                when_MacArrayV1_l201_184;
  wire                when_MacArrayV1_l201_185;
  reg        [9:0]    _zz_when_MacArrayV1_l251_15;
  reg                 _zz_when_MacArrayV1_l251_16;
  wire                when_MacArrayV1_l213_5;
  wire                when_MacArrayV1_l214_5;
  wire                when_MacArrayV1_l215_5;
  wire                when_MacArrayV1_l216_5;
  wire                when_MacArrayV1_l217_5;
  wire                when_MacArrayV1_l218_5;
  wire                when_MacArrayV1_l219_5;
  wire                when_MacArrayV1_l220_5;
  wire                when_MacArrayV1_l221_5;
  wire                when_MacArrayV1_l222_5;
  wire                when_MacArrayV1_l223_5;
  wire                when_MacArrayV1_l224_5;
  wire                when_MacArrayV1_l225_5;
  wire                when_MacArrayV1_l226_5;
  wire                when_MacArrayV1_l227_5;
  wire                when_MacArrayV1_l228_5;
  wire                when_MacArrayV1_l229_5;
  wire                when_MacArrayV1_l230_5;
  wire                when_MacArrayV1_l231_5;
  wire                when_MacArrayV1_l232_5;
  wire                when_MacArrayV1_l233_5;
  wire                when_MacArrayV1_l234_5;
  wire                when_MacArrayV1_l235_5;
  wire                when_MacArrayV1_l236_5;
  wire                when_MacArrayV1_l237_5;
  wire                when_MacArrayV1_l238_5;
  wire                when_MacArrayV1_l239_5;
  wire                when_MacArrayV1_l240_5;
  wire                when_MacArrayV1_l241_5;
  wire                when_MacArrayV1_l242_5;
  wire                when_MacArrayV1_l243_5;
  wire       [10:0]   _zz_when_MacArrayV1_l251_17;
  wire                when_MacArrayV1_l251_5;
  wire       [6:0]    _zz_when_MacArrayV1_l257_5;
  reg        [9:0]    _zz_when_Fp16Ops_l76_53;
  wire                when_MacArrayV1_l257_5;
  wire                when_MacArrayV1_l259_5;
  wire       [15:0]   _zz_when_Fp16Ops_l76_54;
  wire       [15:0]   _zz_when_Fp16Ops_l76_55;
  reg        [15:0]   _zz_dequant_fp16_5;
  wire                _zz_dequant_fp16_5_1;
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
  reg        [9:0]    _zz_dequant_fp16_5_2;
  wire                when_Fp16Ops_l128_13;
  wire                when_Fp16Ops_l130_13;
  wire                when_Fp16Ops_l78_13;
  wire                when_Fp16Ops_l80_13;
  wire                when_Fp16Ops_l82_13;
  reg        [15:0]   _zz_when_Fp16Ops_l76_56;
  wire                _zz_when_MacArrayV1_l201_12;
  wire       [31:0]   _zz_when_MacArrayV1_l201_13;
  wire                when_MacArrayV1_l194_6;
  reg        [4:0]    _zz_when_MacArrayV1_l213_6;
  wire                when_MacArrayV1_l201_186;
  wire                when_MacArrayV1_l201_187;
  wire                when_MacArrayV1_l201_188;
  wire                when_MacArrayV1_l201_189;
  wire                when_MacArrayV1_l201_190;
  wire                when_MacArrayV1_l201_191;
  wire                when_MacArrayV1_l201_192;
  wire                when_MacArrayV1_l201_193;
  wire                when_MacArrayV1_l201_194;
  wire                when_MacArrayV1_l201_195;
  wire                when_MacArrayV1_l201_196;
  wire                when_MacArrayV1_l201_197;
  wire                when_MacArrayV1_l201_198;
  wire                when_MacArrayV1_l201_199;
  wire                when_MacArrayV1_l201_200;
  wire                when_MacArrayV1_l201_201;
  wire                when_MacArrayV1_l201_202;
  wire                when_MacArrayV1_l201_203;
  wire                when_MacArrayV1_l201_204;
  wire                when_MacArrayV1_l201_205;
  wire                when_MacArrayV1_l201_206;
  wire                when_MacArrayV1_l201_207;
  wire                when_MacArrayV1_l201_208;
  wire                when_MacArrayV1_l201_209;
  wire                when_MacArrayV1_l201_210;
  wire                when_MacArrayV1_l201_211;
  wire                when_MacArrayV1_l201_212;
  wire                when_MacArrayV1_l201_213;
  wire                when_MacArrayV1_l201_214;
  wire                when_MacArrayV1_l201_215;
  wire                when_MacArrayV1_l201_216;
  reg        [9:0]    _zz_when_MacArrayV1_l251_18;
  reg                 _zz_when_MacArrayV1_l251_19;
  wire                when_MacArrayV1_l213_6;
  wire                when_MacArrayV1_l214_6;
  wire                when_MacArrayV1_l215_6;
  wire                when_MacArrayV1_l216_6;
  wire                when_MacArrayV1_l217_6;
  wire                when_MacArrayV1_l218_6;
  wire                when_MacArrayV1_l219_6;
  wire                when_MacArrayV1_l220_6;
  wire                when_MacArrayV1_l221_6;
  wire                when_MacArrayV1_l222_6;
  wire                when_MacArrayV1_l223_6;
  wire                when_MacArrayV1_l224_6;
  wire                when_MacArrayV1_l225_6;
  wire                when_MacArrayV1_l226_6;
  wire                when_MacArrayV1_l227_6;
  wire                when_MacArrayV1_l228_6;
  wire                when_MacArrayV1_l229_6;
  wire                when_MacArrayV1_l230_6;
  wire                when_MacArrayV1_l231_6;
  wire                when_MacArrayV1_l232_6;
  wire                when_MacArrayV1_l233_6;
  wire                when_MacArrayV1_l234_6;
  wire                when_MacArrayV1_l235_6;
  wire                when_MacArrayV1_l236_6;
  wire                when_MacArrayV1_l237_6;
  wire                when_MacArrayV1_l238_6;
  wire                when_MacArrayV1_l239_6;
  wire                when_MacArrayV1_l240_6;
  wire                when_MacArrayV1_l241_6;
  wire                when_MacArrayV1_l242_6;
  wire                when_MacArrayV1_l243_6;
  wire       [10:0]   _zz_when_MacArrayV1_l251_20;
  wire                when_MacArrayV1_l251_6;
  wire       [6:0]    _zz_when_MacArrayV1_l257_6;
  reg        [9:0]    _zz_when_Fp16Ops_l76_57;
  wire                when_MacArrayV1_l257_6;
  wire                when_MacArrayV1_l259_6;
  wire       [15:0]   _zz_when_Fp16Ops_l76_58;
  wire       [15:0]   _zz_when_Fp16Ops_l76_59;
  reg        [15:0]   _zz_dequant_fp16_6;
  wire                _zz_dequant_fp16_6_1;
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
  reg        [9:0]    _zz_dequant_fp16_6_2;
  wire                when_Fp16Ops_l128_14;
  wire                when_Fp16Ops_l130_14;
  wire                when_Fp16Ops_l78_14;
  wire                when_Fp16Ops_l80_14;
  wire                when_Fp16Ops_l82_14;
  reg        [15:0]   _zz_when_Fp16Ops_l76_60;
  wire                _zz_when_MacArrayV1_l201_14;
  wire       [31:0]   _zz_when_MacArrayV1_l201_15;
  wire                when_MacArrayV1_l194_7;
  reg        [4:0]    _zz_when_MacArrayV1_l213_7;
  wire                when_MacArrayV1_l201_217;
  wire                when_MacArrayV1_l201_218;
  wire                when_MacArrayV1_l201_219;
  wire                when_MacArrayV1_l201_220;
  wire                when_MacArrayV1_l201_221;
  wire                when_MacArrayV1_l201_222;
  wire                when_MacArrayV1_l201_223;
  wire                when_MacArrayV1_l201_224;
  wire                when_MacArrayV1_l201_225;
  wire                when_MacArrayV1_l201_226;
  wire                when_MacArrayV1_l201_227;
  wire                when_MacArrayV1_l201_228;
  wire                when_MacArrayV1_l201_229;
  wire                when_MacArrayV1_l201_230;
  wire                when_MacArrayV1_l201_231;
  wire                when_MacArrayV1_l201_232;
  wire                when_MacArrayV1_l201_233;
  wire                when_MacArrayV1_l201_234;
  wire                when_MacArrayV1_l201_235;
  wire                when_MacArrayV1_l201_236;
  wire                when_MacArrayV1_l201_237;
  wire                when_MacArrayV1_l201_238;
  wire                when_MacArrayV1_l201_239;
  wire                when_MacArrayV1_l201_240;
  wire                when_MacArrayV1_l201_241;
  wire                when_MacArrayV1_l201_242;
  wire                when_MacArrayV1_l201_243;
  wire                when_MacArrayV1_l201_244;
  wire                when_MacArrayV1_l201_245;
  wire                when_MacArrayV1_l201_246;
  wire                when_MacArrayV1_l201_247;
  reg        [9:0]    _zz_when_MacArrayV1_l251_21;
  reg                 _zz_when_MacArrayV1_l251_22;
  wire                when_MacArrayV1_l213_7;
  wire                when_MacArrayV1_l214_7;
  wire                when_MacArrayV1_l215_7;
  wire                when_MacArrayV1_l216_7;
  wire                when_MacArrayV1_l217_7;
  wire                when_MacArrayV1_l218_7;
  wire                when_MacArrayV1_l219_7;
  wire                when_MacArrayV1_l220_7;
  wire                when_MacArrayV1_l221_7;
  wire                when_MacArrayV1_l222_7;
  wire                when_MacArrayV1_l223_7;
  wire                when_MacArrayV1_l224_7;
  wire                when_MacArrayV1_l225_7;
  wire                when_MacArrayV1_l226_7;
  wire                when_MacArrayV1_l227_7;
  wire                when_MacArrayV1_l228_7;
  wire                when_MacArrayV1_l229_7;
  wire                when_MacArrayV1_l230_7;
  wire                when_MacArrayV1_l231_7;
  wire                when_MacArrayV1_l232_7;
  wire                when_MacArrayV1_l233_7;
  wire                when_MacArrayV1_l234_7;
  wire                when_MacArrayV1_l235_7;
  wire                when_MacArrayV1_l236_7;
  wire                when_MacArrayV1_l237_7;
  wire                when_MacArrayV1_l238_7;
  wire                when_MacArrayV1_l239_7;
  wire                when_MacArrayV1_l240_7;
  wire                when_MacArrayV1_l241_7;
  wire                when_MacArrayV1_l242_7;
  wire                when_MacArrayV1_l243_7;
  wire       [10:0]   _zz_when_MacArrayV1_l251_23;
  wire                when_MacArrayV1_l251_7;
  wire       [6:0]    _zz_when_MacArrayV1_l257_7;
  reg        [9:0]    _zz_when_Fp16Ops_l76_61;
  wire                when_MacArrayV1_l257_7;
  wire                when_MacArrayV1_l259_7;
  wire       [15:0]   _zz_when_Fp16Ops_l76_62;
  wire       [15:0]   _zz_when_Fp16Ops_l76_63;
  reg        [15:0]   _zz_dequant_fp16_7;
  wire                _zz_dequant_fp16_7_1;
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
  reg        [9:0]    _zz_dequant_fp16_7_2;
  wire                when_Fp16Ops_l128_15;
  wire                when_Fp16Ops_l130_15;
  wire                when_Fp16Ops_l78_15;
  wire                when_Fp16Ops_l80_15;
  wire                when_Fp16Ops_l82_15;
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
  wire                when_MacArrayV1_l301;
  wire                when_MacArrayV1_l315;
  wire                when_MacArrayV1_l318;
  wire       [15:0]   _zz_when_Fp16Ops_l184_6;
  wire       [15:0]   _zz_when_Fp16Ops_l186_6;
  reg        [15:0]   _zz_accum_fp_0;
  wire                _zz_when_Fp16Ops_l173_14;
  wire                _zz_when_Fp16Ops_l173_15;
  wire       [4:0]    _zz_when_Fp16Ops_l213_27;
  wire       [4:0]    _zz_when_Fp16Ops_l213_28;
  wire                when_Fp16Ops_l184_7;
  wire                when_Fp16Ops_l186_7;
  wire                when_Fp16Ops_l178_7;
  wire                when_Fp16Ops_l180_7;
  wire                when_Fp16Ops_l170_7;
  wire                when_Fp16Ops_l173_7;
  wire       [10:0]   _zz_when_Fp16Ops_l224_27;
  wire       [10:0]   _zz_when_Fp16Ops_l224_28;
  wire                _zz_when_Fp16Ops_l224_29;
  wire                _zz_when_Fp16Ops_l224_30;
  wire       [4:0]    _zz_when_Fp16Ops_l213_29;
  wire       [4:0]    _zz_when_Fp16Ops_l213_30;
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
  wire       [7:0]    _zz_when_Fp16Ops_l304_6;
  reg        [9:0]    _zz_accum_fp_0_1;
  wire                when_Fp16Ops_l304_7;
  wire                when_Fp16Ops_l306_7;
  wire                when_Fp16Ops_l172_7;
  wire                when_Fp16Ops_l182_7;
  wire                when_MacArrayV1_l318_1;
  wire       [15:0]   _zz_when_Fp16Ops_l184_7;
  wire       [15:0]   _zz_when_Fp16Ops_l186_7;
  reg        [15:0]   _zz_accum_fp_1;
  wire                _zz_when_Fp16Ops_l173_16;
  wire                _zz_when_Fp16Ops_l173_17;
  wire       [4:0]    _zz_when_Fp16Ops_l213_31;
  wire       [4:0]    _zz_when_Fp16Ops_l213_32;
  wire                when_Fp16Ops_l184_8;
  wire                when_Fp16Ops_l186_8;
  wire                when_Fp16Ops_l178_8;
  wire                when_Fp16Ops_l180_8;
  wire                when_Fp16Ops_l170_8;
  wire                when_Fp16Ops_l173_8;
  wire       [10:0]   _zz_when_Fp16Ops_l224_31;
  wire       [10:0]   _zz_when_Fp16Ops_l224_32;
  wire                _zz_when_Fp16Ops_l224_33;
  wire                _zz_when_Fp16Ops_l224_34;
  wire       [4:0]    _zz_when_Fp16Ops_l213_33;
  wire       [4:0]    _zz_when_Fp16Ops_l213_34;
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
  wire       [7:0]    _zz_when_Fp16Ops_l304_7;
  reg        [9:0]    _zz_accum_fp_1_1;
  wire                when_Fp16Ops_l304_8;
  wire                when_Fp16Ops_l306_8;
  wire                when_Fp16Ops_l172_8;
  wire                when_Fp16Ops_l182_8;
  wire                when_MacArrayV1_l318_2;
  wire       [15:0]   _zz_when_Fp16Ops_l184_8;
  wire       [15:0]   _zz_when_Fp16Ops_l186_8;
  reg        [15:0]   _zz_accum_fp_2;
  wire                _zz_when_Fp16Ops_l173_18;
  wire                _zz_when_Fp16Ops_l173_19;
  wire       [4:0]    _zz_when_Fp16Ops_l213_35;
  wire       [4:0]    _zz_when_Fp16Ops_l213_36;
  wire                when_Fp16Ops_l184_9;
  wire                when_Fp16Ops_l186_9;
  wire                when_Fp16Ops_l178_9;
  wire                when_Fp16Ops_l180_9;
  wire                when_Fp16Ops_l170_9;
  wire                when_Fp16Ops_l173_9;
  wire       [10:0]   _zz_when_Fp16Ops_l224_35;
  wire       [10:0]   _zz_when_Fp16Ops_l224_36;
  wire                _zz_when_Fp16Ops_l224_37;
  wire                _zz_when_Fp16Ops_l224_38;
  wire       [4:0]    _zz_when_Fp16Ops_l213_37;
  wire       [4:0]    _zz_when_Fp16Ops_l213_38;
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
  wire       [7:0]    _zz_when_Fp16Ops_l304_8;
  reg        [9:0]    _zz_accum_fp_2_1;
  wire                when_Fp16Ops_l304_9;
  wire                when_Fp16Ops_l306_9;
  wire                when_Fp16Ops_l172_9;
  wire                when_Fp16Ops_l182_9;
  wire                when_MacArrayV1_l318_3;
  wire       [15:0]   _zz_when_Fp16Ops_l184_9;
  wire       [15:0]   _zz_when_Fp16Ops_l186_9;
  reg        [15:0]   _zz_accum_fp_3;
  wire                _zz_when_Fp16Ops_l173_20;
  wire                _zz_when_Fp16Ops_l173_21;
  wire       [4:0]    _zz_when_Fp16Ops_l213_39;
  wire       [4:0]    _zz_when_Fp16Ops_l213_40;
  wire                when_Fp16Ops_l184_10;
  wire                when_Fp16Ops_l186_10;
  wire                when_Fp16Ops_l178_10;
  wire                when_Fp16Ops_l180_10;
  wire                when_Fp16Ops_l170_10;
  wire                when_Fp16Ops_l173_10;
  wire       [10:0]   _zz_when_Fp16Ops_l224_39;
  wire       [10:0]   _zz_when_Fp16Ops_l224_40;
  wire                _zz_when_Fp16Ops_l224_41;
  wire                _zz_when_Fp16Ops_l224_42;
  wire       [4:0]    _zz_when_Fp16Ops_l213_41;
  wire       [4:0]    _zz_when_Fp16Ops_l213_42;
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
  wire       [7:0]    _zz_when_Fp16Ops_l304_9;
  reg        [9:0]    _zz_accum_fp_3_1;
  wire                when_Fp16Ops_l304_10;
  wire                when_Fp16Ops_l306_10;
  wire                when_Fp16Ops_l172_10;
  wire                when_Fp16Ops_l182_10;
  wire                when_MacArrayV1_l318_4;
  wire       [15:0]   _zz_when_Fp16Ops_l184_10;
  wire       [15:0]   _zz_when_Fp16Ops_l186_10;
  reg        [15:0]   _zz_accum_fp_4;
  wire                _zz_when_Fp16Ops_l173_22;
  wire                _zz_when_Fp16Ops_l173_23;
  wire       [4:0]    _zz_when_Fp16Ops_l213_43;
  wire       [4:0]    _zz_when_Fp16Ops_l213_44;
  wire                when_Fp16Ops_l184_11;
  wire                when_Fp16Ops_l186_11;
  wire                when_Fp16Ops_l178_11;
  wire                when_Fp16Ops_l180_11;
  wire                when_Fp16Ops_l170_11;
  wire                when_Fp16Ops_l173_11;
  wire       [10:0]   _zz_when_Fp16Ops_l224_43;
  wire       [10:0]   _zz_when_Fp16Ops_l224_44;
  wire                _zz_when_Fp16Ops_l224_45;
  wire                _zz_when_Fp16Ops_l224_46;
  wire       [4:0]    _zz_when_Fp16Ops_l213_45;
  wire       [4:0]    _zz_when_Fp16Ops_l213_46;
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
  wire       [7:0]    _zz_when_Fp16Ops_l304_10;
  reg        [9:0]    _zz_accum_fp_4_1;
  wire                when_Fp16Ops_l304_11;
  wire                when_Fp16Ops_l306_11;
  wire                when_Fp16Ops_l172_11;
  wire                when_Fp16Ops_l182_11;
  wire                when_MacArrayV1_l318_5;
  wire       [15:0]   _zz_when_Fp16Ops_l184_11;
  wire       [15:0]   _zz_when_Fp16Ops_l186_11;
  reg        [15:0]   _zz_accum_fp_5;
  wire                _zz_when_Fp16Ops_l173_24;
  wire                _zz_when_Fp16Ops_l173_25;
  wire       [4:0]    _zz_when_Fp16Ops_l213_47;
  wire       [4:0]    _zz_when_Fp16Ops_l213_48;
  wire                when_Fp16Ops_l184_12;
  wire                when_Fp16Ops_l186_12;
  wire                when_Fp16Ops_l178_12;
  wire                when_Fp16Ops_l180_12;
  wire                when_Fp16Ops_l170_12;
  wire                when_Fp16Ops_l173_12;
  wire       [10:0]   _zz_when_Fp16Ops_l224_47;
  wire       [10:0]   _zz_when_Fp16Ops_l224_48;
  wire                _zz_when_Fp16Ops_l224_49;
  wire                _zz_when_Fp16Ops_l224_50;
  wire       [4:0]    _zz_when_Fp16Ops_l213_49;
  wire       [4:0]    _zz_when_Fp16Ops_l213_50;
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
  wire       [7:0]    _zz_when_Fp16Ops_l304_11;
  reg        [9:0]    _zz_accum_fp_5_1;
  wire                when_Fp16Ops_l304_12;
  wire                when_Fp16Ops_l306_12;
  wire                when_Fp16Ops_l172_12;
  wire                when_Fp16Ops_l182_12;
  wire                when_MacArrayV1_l318_6;
  wire       [15:0]   _zz_when_Fp16Ops_l184_12;
  wire       [15:0]   _zz_when_Fp16Ops_l186_12;
  reg        [15:0]   _zz_accum_fp_6;
  wire                _zz_when_Fp16Ops_l173_26;
  wire                _zz_when_Fp16Ops_l173_27;
  wire       [4:0]    _zz_when_Fp16Ops_l213_51;
  wire       [4:0]    _zz_when_Fp16Ops_l213_52;
  wire                when_Fp16Ops_l184_13;
  wire                when_Fp16Ops_l186_13;
  wire                when_Fp16Ops_l178_13;
  wire                when_Fp16Ops_l180_13;
  wire                when_Fp16Ops_l170_13;
  wire                when_Fp16Ops_l173_13;
  wire       [10:0]   _zz_when_Fp16Ops_l224_51;
  wire       [10:0]   _zz_when_Fp16Ops_l224_52;
  wire                _zz_when_Fp16Ops_l224_53;
  wire                _zz_when_Fp16Ops_l224_54;
  wire       [4:0]    _zz_when_Fp16Ops_l213_53;
  wire       [4:0]    _zz_when_Fp16Ops_l213_54;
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
  wire       [7:0]    _zz_when_Fp16Ops_l304_12;
  reg        [9:0]    _zz_accum_fp_6_1;
  wire                when_Fp16Ops_l304_13;
  wire                when_Fp16Ops_l306_13;
  wire                when_Fp16Ops_l172_13;
  wire                when_Fp16Ops_l182_13;
  wire                when_MacArrayV1_l318_7;
  wire       [15:0]   _zz_when_Fp16Ops_l184_13;
  wire       [15:0]   _zz_when_Fp16Ops_l186_13;
  reg        [15:0]   _zz_accum_fp_7;
  wire                _zz_when_Fp16Ops_l173_28;
  wire                _zz_when_Fp16Ops_l173_29;
  wire       [4:0]    _zz_when_Fp16Ops_l213_55;
  wire       [4:0]    _zz_when_Fp16Ops_l213_56;
  wire                when_Fp16Ops_l184_14;
  wire                when_Fp16Ops_l186_14;
  wire                when_Fp16Ops_l178_14;
  wire                when_Fp16Ops_l180_14;
  wire                when_Fp16Ops_l170_14;
  wire                when_Fp16Ops_l173_14;
  wire       [10:0]   _zz_when_Fp16Ops_l224_55;
  wire       [10:0]   _zz_when_Fp16Ops_l224_56;
  wire                _zz_when_Fp16Ops_l224_57;
  wire                _zz_when_Fp16Ops_l224_58;
  wire       [4:0]    _zz_when_Fp16Ops_l213_57;
  wire       [4:0]    _zz_when_Fp16Ops_l213_58;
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
  wire       [7:0]    _zz_when_Fp16Ops_l304_13;
  reg        [9:0]    _zz_accum_fp_7_1;
  wire                when_Fp16Ops_l304_14;
  wire                when_Fp16Ops_l306_14;
  wire                when_Fp16Ops_l172_14;
  wire                when_Fp16Ops_l182_14;
  wire                when_MacArrayV1_l348;
  wire                when_MacArrayV1_l348_1;
  wire                when_MacArrayV1_l348_2;
  wire                when_MacArrayV1_l348_3;
  wire                when_MacArrayV1_l348_4;
  wire                when_MacArrayV1_l348_5;
  wire                when_MacArrayV1_l348_6;
  wire                when_MacArrayV1_l348_7;
  wire                when_MacArrayV1_l355;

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
  assign _zz__zz_when_Fp16Ops_l121_2 = {1'd0, _zz_when_Fp16Ops_l121};
  assign _zz__zz_when_Fp16Ops_l121_2_2 = _zz_when_Fp16Ops_l121_1;
  assign _zz__zz_when_Fp16Ops_l121_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_2_2};
  assign _zz__zz_when_Fp16Ops_l128 = ($signed(_zz__zz_when_Fp16Ops_l128_1) + $signed(_zz__zz_when_Fp16Ops_l128_9));
  assign _zz__zz_when_Fp16Ops_l128_1 = ($signed(_zz__zz_when_Fp16Ops_l128_2) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_2 = ($signed(_zz__zz_when_Fp16Ops_l128_3) + $signed(_zz__zz_when_Fp16Ops_l128_6));
  assign _zz__zz_when_Fp16Ops_l128_3 = _zz__zz_when_Fp16Ops_l128_4;
  assign _zz__zz_when_Fp16Ops_l128_5 = _zz_when_Fp16Ops_l76_2[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_4 = {3'd0, _zz__zz_when_Fp16Ops_l128_5};
  assign _zz__zz_when_Fp16Ops_l128_6 = _zz__zz_when_Fp16Ops_l128_7;
  assign _zz__zz_when_Fp16Ops_l128_8 = _zz_when_Fp16Ops_l76_3[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_7 = {3'd0, _zz__zz_when_Fp16Ops_l128_8};
  assign _zz__zz_when_Fp16Ops_l128_9 = _zz__zz_when_Fp16Ops_l128_10;
  assign _zz__zz_when_Fp16Ops_l128_11 = when_Fp16Ops_l108;
  assign _zz__zz_when_Fp16Ops_l128_10 = {7'd0, _zz__zz_when_Fp16Ops_l128_11};
  assign _zz__zz_when_Fp16Ops_l128_12 = _zz__zz_when_Fp16Ops_l128_13;
  assign _zz__zz_when_Fp16Ops_l128_14 = when_Fp16Ops_l121;
  assign _zz__zz_when_Fp16Ops_l128_13 = {7'd0, _zz__zz_when_Fp16Ops_l128_14};
  assign _zz__zz_fp_products_0 = _zz_when_Fp16Ops_l128[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_5 = {1'd0, _zz_when_Fp16Ops_l121_3};
  assign _zz__zz_when_Fp16Ops_l121_5_2 = _zz_when_Fp16Ops_l121_4;
  assign _zz__zz_when_Fp16Ops_l121_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_5_2};
  assign _zz__zz_when_Fp16Ops_l128_1_1 = ($signed(_zz__zz_when_Fp16Ops_l128_1_2) + $signed(_zz__zz_when_Fp16Ops_l128_1_10));
  assign _zz__zz_when_Fp16Ops_l128_1_2 = ($signed(_zz__zz_when_Fp16Ops_l128_1_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_1_3 = ($signed(_zz__zz_when_Fp16Ops_l128_1_4) + $signed(_zz__zz_when_Fp16Ops_l128_1_7));
  assign _zz__zz_when_Fp16Ops_l128_1_4 = _zz__zz_when_Fp16Ops_l128_1_5;
  assign _zz__zz_when_Fp16Ops_l128_1_6 = _zz_when_Fp16Ops_l76_6[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_1_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_1_6};
  assign _zz__zz_when_Fp16Ops_l128_1_7 = _zz__zz_when_Fp16Ops_l128_1_8;
  assign _zz__zz_when_Fp16Ops_l128_1_9 = _zz_when_Fp16Ops_l76_7[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_1_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_1_9};
  assign _zz__zz_when_Fp16Ops_l128_1_10 = _zz__zz_when_Fp16Ops_l128_1_11;
  assign _zz__zz_when_Fp16Ops_l128_1_12 = when_Fp16Ops_l108_1;
  assign _zz__zz_when_Fp16Ops_l128_1_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_1_12};
  assign _zz__zz_when_Fp16Ops_l128_1_13 = _zz__zz_when_Fp16Ops_l128_1_14;
  assign _zz__zz_when_Fp16Ops_l128_1_15 = when_Fp16Ops_l121_1;
  assign _zz__zz_when_Fp16Ops_l128_1_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_1_15};
  assign _zz__zz_fp_products_1 = _zz_when_Fp16Ops_l128_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_8 = {1'd0, _zz_when_Fp16Ops_l121_6};
  assign _zz__zz_when_Fp16Ops_l121_8_2 = _zz_when_Fp16Ops_l121_7;
  assign _zz__zz_when_Fp16Ops_l121_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_8_2};
  assign _zz__zz_when_Fp16Ops_l128_2_1 = ($signed(_zz__zz_when_Fp16Ops_l128_2_2) + $signed(_zz__zz_when_Fp16Ops_l128_2_10));
  assign _zz__zz_when_Fp16Ops_l128_2_2 = ($signed(_zz__zz_when_Fp16Ops_l128_2_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_2_3 = ($signed(_zz__zz_when_Fp16Ops_l128_2_4) + $signed(_zz__zz_when_Fp16Ops_l128_2_7));
  assign _zz__zz_when_Fp16Ops_l128_2_4 = _zz__zz_when_Fp16Ops_l128_2_5;
  assign _zz__zz_when_Fp16Ops_l128_2_6 = _zz_when_Fp16Ops_l76_10[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_2_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_2_6};
  assign _zz__zz_when_Fp16Ops_l128_2_7 = _zz__zz_when_Fp16Ops_l128_2_8;
  assign _zz__zz_when_Fp16Ops_l128_2_9 = _zz_when_Fp16Ops_l76_11[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_2_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_2_9};
  assign _zz__zz_when_Fp16Ops_l128_2_10 = _zz__zz_when_Fp16Ops_l128_2_11;
  assign _zz__zz_when_Fp16Ops_l128_2_12 = when_Fp16Ops_l108_2;
  assign _zz__zz_when_Fp16Ops_l128_2_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_2_12};
  assign _zz__zz_when_Fp16Ops_l128_2_13 = _zz__zz_when_Fp16Ops_l128_2_14;
  assign _zz__zz_when_Fp16Ops_l128_2_15 = when_Fp16Ops_l121_2;
  assign _zz__zz_when_Fp16Ops_l128_2_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_2_15};
  assign _zz__zz_fp_products_2 = _zz_when_Fp16Ops_l128_2[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_11 = {1'd0, _zz_when_Fp16Ops_l121_9};
  assign _zz__zz_when_Fp16Ops_l121_11_2 = _zz_when_Fp16Ops_l121_10;
  assign _zz__zz_when_Fp16Ops_l121_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_11_2};
  assign _zz__zz_when_Fp16Ops_l128_3_1 = ($signed(_zz__zz_when_Fp16Ops_l128_3_2) + $signed(_zz__zz_when_Fp16Ops_l128_3_10));
  assign _zz__zz_when_Fp16Ops_l128_3_2 = ($signed(_zz__zz_when_Fp16Ops_l128_3_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_3_3 = ($signed(_zz__zz_when_Fp16Ops_l128_3_4) + $signed(_zz__zz_when_Fp16Ops_l128_3_7));
  assign _zz__zz_when_Fp16Ops_l128_3_4 = _zz__zz_when_Fp16Ops_l128_3_5;
  assign _zz__zz_when_Fp16Ops_l128_3_6 = _zz_when_Fp16Ops_l76_14[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_3_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_3_6};
  assign _zz__zz_when_Fp16Ops_l128_3_7 = _zz__zz_when_Fp16Ops_l128_3_8;
  assign _zz__zz_when_Fp16Ops_l128_3_9 = _zz_when_Fp16Ops_l76_15[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_3_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_3_9};
  assign _zz__zz_when_Fp16Ops_l128_3_10 = _zz__zz_when_Fp16Ops_l128_3_11;
  assign _zz__zz_when_Fp16Ops_l128_3_12 = when_Fp16Ops_l108_3;
  assign _zz__zz_when_Fp16Ops_l128_3_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_3_12};
  assign _zz__zz_when_Fp16Ops_l128_3_13 = _zz__zz_when_Fp16Ops_l128_3_14;
  assign _zz__zz_when_Fp16Ops_l128_3_15 = when_Fp16Ops_l121_3;
  assign _zz__zz_when_Fp16Ops_l128_3_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_3_15};
  assign _zz__zz_fp_products_3 = _zz_when_Fp16Ops_l128_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_14 = {1'd0, _zz_when_Fp16Ops_l121_12};
  assign _zz__zz_when_Fp16Ops_l121_14_2 = _zz_when_Fp16Ops_l121_13;
  assign _zz__zz_when_Fp16Ops_l121_14_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_14_2};
  assign _zz__zz_when_Fp16Ops_l128_4_1 = ($signed(_zz__zz_when_Fp16Ops_l128_4_2) + $signed(_zz__zz_when_Fp16Ops_l128_4_10));
  assign _zz__zz_when_Fp16Ops_l128_4_2 = ($signed(_zz__zz_when_Fp16Ops_l128_4_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_4_3 = ($signed(_zz__zz_when_Fp16Ops_l128_4_4) + $signed(_zz__zz_when_Fp16Ops_l128_4_7));
  assign _zz__zz_when_Fp16Ops_l128_4_4 = _zz__zz_when_Fp16Ops_l128_4_5;
  assign _zz__zz_when_Fp16Ops_l128_4_6 = _zz_when_Fp16Ops_l76_18[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_4_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_4_6};
  assign _zz__zz_when_Fp16Ops_l128_4_7 = _zz__zz_when_Fp16Ops_l128_4_8;
  assign _zz__zz_when_Fp16Ops_l128_4_9 = _zz_when_Fp16Ops_l76_19[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_4_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_4_9};
  assign _zz__zz_when_Fp16Ops_l128_4_10 = _zz__zz_when_Fp16Ops_l128_4_11;
  assign _zz__zz_when_Fp16Ops_l128_4_12 = when_Fp16Ops_l108_4;
  assign _zz__zz_when_Fp16Ops_l128_4_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_4_12};
  assign _zz__zz_when_Fp16Ops_l128_4_13 = _zz__zz_when_Fp16Ops_l128_4_14;
  assign _zz__zz_when_Fp16Ops_l128_4_15 = when_Fp16Ops_l121_4;
  assign _zz__zz_when_Fp16Ops_l128_4_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_4_15};
  assign _zz__zz_fp_products_4 = _zz_when_Fp16Ops_l128_4[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_17 = {1'd0, _zz_when_Fp16Ops_l121_15};
  assign _zz__zz_when_Fp16Ops_l121_17_2 = _zz_when_Fp16Ops_l121_16;
  assign _zz__zz_when_Fp16Ops_l121_17_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_17_2};
  assign _zz__zz_when_Fp16Ops_l128_5_1 = ($signed(_zz__zz_when_Fp16Ops_l128_5_2) + $signed(_zz__zz_when_Fp16Ops_l128_5_10));
  assign _zz__zz_when_Fp16Ops_l128_5_2 = ($signed(_zz__zz_when_Fp16Ops_l128_5_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_5_3 = ($signed(_zz__zz_when_Fp16Ops_l128_5_4) + $signed(_zz__zz_when_Fp16Ops_l128_5_7));
  assign _zz__zz_when_Fp16Ops_l128_5_4 = _zz__zz_when_Fp16Ops_l128_5_5;
  assign _zz__zz_when_Fp16Ops_l128_5_6 = _zz_when_Fp16Ops_l76_22[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_5_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_5_6};
  assign _zz__zz_when_Fp16Ops_l128_5_7 = _zz__zz_when_Fp16Ops_l128_5_8;
  assign _zz__zz_when_Fp16Ops_l128_5_9 = _zz_when_Fp16Ops_l76_23[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_5_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_5_9};
  assign _zz__zz_when_Fp16Ops_l128_5_10 = _zz__zz_when_Fp16Ops_l128_5_11;
  assign _zz__zz_when_Fp16Ops_l128_5_12 = when_Fp16Ops_l108_5;
  assign _zz__zz_when_Fp16Ops_l128_5_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_5_12};
  assign _zz__zz_when_Fp16Ops_l128_5_13 = _zz__zz_when_Fp16Ops_l128_5_14;
  assign _zz__zz_when_Fp16Ops_l128_5_15 = when_Fp16Ops_l121_5;
  assign _zz__zz_when_Fp16Ops_l128_5_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_5_15};
  assign _zz__zz_fp_products_5 = _zz_when_Fp16Ops_l128_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_20 = {1'd0, _zz_when_Fp16Ops_l121_18};
  assign _zz__zz_when_Fp16Ops_l121_20_2 = _zz_when_Fp16Ops_l121_19;
  assign _zz__zz_when_Fp16Ops_l121_20_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_20_2};
  assign _zz__zz_when_Fp16Ops_l128_6_1 = ($signed(_zz__zz_when_Fp16Ops_l128_6_2) + $signed(_zz__zz_when_Fp16Ops_l128_6_10));
  assign _zz__zz_when_Fp16Ops_l128_6_2 = ($signed(_zz__zz_when_Fp16Ops_l128_6_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_6_3 = ($signed(_zz__zz_when_Fp16Ops_l128_6_4) + $signed(_zz__zz_when_Fp16Ops_l128_6_7));
  assign _zz__zz_when_Fp16Ops_l128_6_4 = _zz__zz_when_Fp16Ops_l128_6_5;
  assign _zz__zz_when_Fp16Ops_l128_6_6 = _zz_when_Fp16Ops_l76_26[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_6_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_6_6};
  assign _zz__zz_when_Fp16Ops_l128_6_7 = _zz__zz_when_Fp16Ops_l128_6_8;
  assign _zz__zz_when_Fp16Ops_l128_6_9 = _zz_when_Fp16Ops_l76_27[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_6_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_6_9};
  assign _zz__zz_when_Fp16Ops_l128_6_10 = _zz__zz_when_Fp16Ops_l128_6_11;
  assign _zz__zz_when_Fp16Ops_l128_6_12 = when_Fp16Ops_l108_6;
  assign _zz__zz_when_Fp16Ops_l128_6_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_6_12};
  assign _zz__zz_when_Fp16Ops_l128_6_13 = _zz__zz_when_Fp16Ops_l128_6_14;
  assign _zz__zz_when_Fp16Ops_l128_6_15 = when_Fp16Ops_l121_6;
  assign _zz__zz_when_Fp16Ops_l128_6_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_6_15};
  assign _zz__zz_fp_products_6 = _zz_when_Fp16Ops_l128_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l121_23 = {1'd0, _zz_when_Fp16Ops_l121_21};
  assign _zz__zz_when_Fp16Ops_l121_23_2 = _zz_when_Fp16Ops_l121_22;
  assign _zz__zz_when_Fp16Ops_l121_23_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_23_2};
  assign _zz__zz_when_Fp16Ops_l128_7_1 = ($signed(_zz__zz_when_Fp16Ops_l128_7_2) + $signed(_zz__zz_when_Fp16Ops_l128_7_10));
  assign _zz__zz_when_Fp16Ops_l128_7_2 = ($signed(_zz__zz_when_Fp16Ops_l128_7_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_7_3 = ($signed(_zz__zz_when_Fp16Ops_l128_7_4) + $signed(_zz__zz_when_Fp16Ops_l128_7_7));
  assign _zz__zz_when_Fp16Ops_l128_7_4 = _zz__zz_when_Fp16Ops_l128_7_5;
  assign _zz__zz_when_Fp16Ops_l128_7_6 = _zz_when_Fp16Ops_l76_30[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_7_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_7_6};
  assign _zz__zz_when_Fp16Ops_l128_7_7 = _zz__zz_when_Fp16Ops_l128_7_8;
  assign _zz__zz_when_Fp16Ops_l128_7_9 = _zz_when_Fp16Ops_l76_31[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_7_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_7_9};
  assign _zz__zz_when_Fp16Ops_l128_7_10 = _zz__zz_when_Fp16Ops_l128_7_11;
  assign _zz__zz_when_Fp16Ops_l128_7_12 = when_Fp16Ops_l108_7;
  assign _zz__zz_when_Fp16Ops_l128_7_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_7_12};
  assign _zz__zz_when_Fp16Ops_l128_7_13 = _zz__zz_when_Fp16Ops_l128_7_14;
  assign _zz__zz_when_Fp16Ops_l128_7_15 = when_Fp16Ops_l121_7;
  assign _zz__zz_when_Fp16Ops_l128_7_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_7_15};
  assign _zz__zz_fp_products_7 = _zz_when_Fp16Ops_l128_7[4 : 0];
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
  assign _zz__zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l304[4 : 0];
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
  assign _zz__zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l304_1[4 : 0];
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
  assign _zz__zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l304_2[4 : 0];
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
  assign _zz__zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l304_3[4 : 0];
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
  assign _zz__zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l304_4[4 : 0];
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
  assign _zz__zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l304_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_20 = {1'd0, _zz_when_Fp16Ops_l232_18};
  assign _zz__zz_when_Fp16Ops_l232_20_1 = {1'd0, _zz_when_Fp16Ops_l232_19};
  assign _zz__zz_when_Fp16Ops_l232_20_2 = {1'd0, _zz_when_Fp16Ops_l232_18};
  assign _zz__zz_when_Fp16Ops_l232_20_3 = {1'd0, _zz_when_Fp16Ops_l232_19};
  assign _zz__zz_when_Fp16Ops_l298_13_1 = _zz_when_Fp16Ops_l298_12[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_13 = {1'd0, _zz__zz_when_Fp16Ops_l298_13_1};
  assign _zz__zz_when_Fp16Ops_l298_13_3 = _zz_when_Fp16Ops_l298_12[1];
  assign _zz__zz_when_Fp16Ops_l298_13_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_13_3};
  assign _zz__zz_fp_dot_result_4 = ($signed(_zz__zz_fp_dot_result_4_1) - $signed(8'h0c));
  assign _zz__zz_fp_dot_result_4_1 = ($signed(_zz__zz_fp_dot_result_4_2) + $signed(_zz__zz_fp_dot_result_4_4));
  assign _zz__zz_fp_dot_result_4_2 = _zz__zz_fp_dot_result_4_3;
  assign _zz__zz_fp_dot_result_4_3 = {3'd0, _zz_fp_dot_result_3};
  assign _zz__zz_fp_dot_result_4_4 = _zz__zz_fp_dot_result_4_5;
  assign _zz__zz_fp_dot_result_4_5 = {4'd0, switch_Fp16Ops_l272_6};
  assign _zz__zz_fp_dot_result_4_6 = _zz__zz_fp_dot_result_4_7;
  assign _zz__zz_fp_dot_result_4_8 = when_Fp16Ops_l298_6;
  assign _zz__zz_fp_dot_result_4_7 = {7'd0, _zz__zz_fp_dot_result_4_8};
  assign _zz_fp_dot_result_6 = _zz_fp_dot_result_4[4 : 0];
  assign _zz__zz_when_MacArrayV1_l201_1 = (- accum_int_0);
  assign _zz__zz_when_MacArrayV1_l251_2 = {1'd0, _zz_when_MacArrayV1_l251};
  assign _zz__zz_when_MacArrayV1_l251_2_2 = _zz_when_MacArrayV1_l251_1;
  assign _zz__zz_when_MacArrayV1_l251_2_1 = {10'd0, _zz__zz_when_MacArrayV1_l251_2_2};
  assign _zz__zz_when_MacArrayV1_l257 = (_zz__zz_when_MacArrayV1_l257_1 + 7'h0f);
  assign _zz__zz_when_MacArrayV1_l257_1 = {2'd0, _zz_when_MacArrayV1_l213};
  assign _zz__zz_when_MacArrayV1_l257_3 = when_MacArrayV1_l251;
  assign _zz__zz_when_MacArrayV1_l257_2 = {6'd0, _zz__zz_when_MacArrayV1_l257_3};
  assign _zz__zz_when_Fp16Ops_l121_26 = {1'd0, _zz_when_Fp16Ops_l121_24};
  assign _zz__zz_when_Fp16Ops_l121_26_2 = _zz_when_Fp16Ops_l121_25;
  assign _zz__zz_when_Fp16Ops_l121_26_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_26_2};
  assign _zz__zz_when_Fp16Ops_l128_8_1 = ($signed(_zz__zz_when_Fp16Ops_l128_8_2) + $signed(_zz__zz_when_Fp16Ops_l128_8_10));
  assign _zz__zz_when_Fp16Ops_l128_8_2 = ($signed(_zz__zz_when_Fp16Ops_l128_8_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_8_3 = ($signed(_zz__zz_when_Fp16Ops_l128_8_4) + $signed(_zz__zz_when_Fp16Ops_l128_8_7));
  assign _zz__zz_when_Fp16Ops_l128_8_4 = _zz__zz_when_Fp16Ops_l128_8_5;
  assign _zz__zz_when_Fp16Ops_l128_8_6 = _zz_when_Fp16Ops_l76_34[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_8_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_8_6};
  assign _zz__zz_when_Fp16Ops_l128_8_7 = _zz__zz_when_Fp16Ops_l128_8_8;
  assign _zz__zz_when_Fp16Ops_l128_8_9 = _zz_when_Fp16Ops_l76_35[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_8_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_8_9};
  assign _zz__zz_when_Fp16Ops_l128_8_10 = _zz__zz_when_Fp16Ops_l128_8_11;
  assign _zz__zz_when_Fp16Ops_l128_8_12 = when_Fp16Ops_l108_8;
  assign _zz__zz_when_Fp16Ops_l128_8_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_8_12};
  assign _zz__zz_when_Fp16Ops_l128_8_13 = _zz__zz_when_Fp16Ops_l128_8_14;
  assign _zz__zz_when_Fp16Ops_l128_8_15 = when_Fp16Ops_l121_8;
  assign _zz__zz_when_Fp16Ops_l128_8_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_8_15};
  assign _zz__zz_dequant_fp16_0 = _zz_when_Fp16Ops_l128_8[4 : 0];
  assign _zz__zz_when_MacArrayV1_l201_3 = (- accum_int_1);
  assign _zz__zz_when_MacArrayV1_l251_5 = {1'd0, _zz_when_MacArrayV1_l251_3};
  assign _zz__zz_when_MacArrayV1_l251_5_2 = _zz_when_MacArrayV1_l251_4;
  assign _zz__zz_when_MacArrayV1_l251_5_1 = {10'd0, _zz__zz_when_MacArrayV1_l251_5_2};
  assign _zz__zz_when_MacArrayV1_l257_1_1 = (_zz__zz_when_MacArrayV1_l257_1_2 + 7'h0f);
  assign _zz__zz_when_MacArrayV1_l257_1_2 = {2'd0, _zz_when_MacArrayV1_l213_1};
  assign _zz__zz_when_MacArrayV1_l257_1_4 = when_MacArrayV1_l251_1;
  assign _zz__zz_when_MacArrayV1_l257_1_3 = {6'd0, _zz__zz_when_MacArrayV1_l257_1_4};
  assign _zz__zz_when_Fp16Ops_l121_29 = {1'd0, _zz_when_Fp16Ops_l121_27};
  assign _zz__zz_when_Fp16Ops_l121_29_2 = _zz_when_Fp16Ops_l121_28;
  assign _zz__zz_when_Fp16Ops_l121_29_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_29_2};
  assign _zz__zz_when_Fp16Ops_l128_9_1 = ($signed(_zz__zz_when_Fp16Ops_l128_9_2) + $signed(_zz__zz_when_Fp16Ops_l128_9_10));
  assign _zz__zz_when_Fp16Ops_l128_9_2 = ($signed(_zz__zz_when_Fp16Ops_l128_9_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_9_3 = ($signed(_zz__zz_when_Fp16Ops_l128_9_4) + $signed(_zz__zz_when_Fp16Ops_l128_9_7));
  assign _zz__zz_when_Fp16Ops_l128_9_4 = _zz__zz_when_Fp16Ops_l128_9_5;
  assign _zz__zz_when_Fp16Ops_l128_9_6 = _zz_when_Fp16Ops_l76_38[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_9_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_9_6};
  assign _zz__zz_when_Fp16Ops_l128_9_7 = _zz__zz_when_Fp16Ops_l128_9_8;
  assign _zz__zz_when_Fp16Ops_l128_9_9 = _zz_when_Fp16Ops_l76_39[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_9_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_9_9};
  assign _zz__zz_when_Fp16Ops_l128_9_10 = _zz__zz_when_Fp16Ops_l128_9_11;
  assign _zz__zz_when_Fp16Ops_l128_9_12 = when_Fp16Ops_l108_9;
  assign _zz__zz_when_Fp16Ops_l128_9_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_9_12};
  assign _zz__zz_when_Fp16Ops_l128_9_13 = _zz__zz_when_Fp16Ops_l128_9_14;
  assign _zz__zz_when_Fp16Ops_l128_9_15 = when_Fp16Ops_l121_9;
  assign _zz__zz_when_Fp16Ops_l128_9_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_9_15};
  assign _zz__zz_dequant_fp16_1 = _zz_when_Fp16Ops_l128_9[4 : 0];
  assign _zz__zz_when_MacArrayV1_l201_5 = (- accum_int_2);
  assign _zz__zz_when_MacArrayV1_l251_8 = {1'd0, _zz_when_MacArrayV1_l251_6};
  assign _zz__zz_when_MacArrayV1_l251_8_2 = _zz_when_MacArrayV1_l251_7;
  assign _zz__zz_when_MacArrayV1_l251_8_1 = {10'd0, _zz__zz_when_MacArrayV1_l251_8_2};
  assign _zz__zz_when_MacArrayV1_l257_2_1 = (_zz__zz_when_MacArrayV1_l257_2_2 + 7'h0f);
  assign _zz__zz_when_MacArrayV1_l257_2_2 = {2'd0, _zz_when_MacArrayV1_l213_2};
  assign _zz__zz_when_MacArrayV1_l257_2_4 = when_MacArrayV1_l251_2;
  assign _zz__zz_when_MacArrayV1_l257_2_3 = {6'd0, _zz__zz_when_MacArrayV1_l257_2_4};
  assign _zz__zz_when_Fp16Ops_l121_32 = {1'd0, _zz_when_Fp16Ops_l121_30};
  assign _zz__zz_when_Fp16Ops_l121_32_2 = _zz_when_Fp16Ops_l121_31;
  assign _zz__zz_when_Fp16Ops_l121_32_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_32_2};
  assign _zz__zz_when_Fp16Ops_l128_10_1 = ($signed(_zz__zz_when_Fp16Ops_l128_10_2) + $signed(_zz__zz_when_Fp16Ops_l128_10_10));
  assign _zz__zz_when_Fp16Ops_l128_10_2 = ($signed(_zz__zz_when_Fp16Ops_l128_10_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_10_3 = ($signed(_zz__zz_when_Fp16Ops_l128_10_4) + $signed(_zz__zz_when_Fp16Ops_l128_10_7));
  assign _zz__zz_when_Fp16Ops_l128_10_4 = _zz__zz_when_Fp16Ops_l128_10_5;
  assign _zz__zz_when_Fp16Ops_l128_10_6 = _zz_when_Fp16Ops_l76_42[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_10_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_10_6};
  assign _zz__zz_when_Fp16Ops_l128_10_7 = _zz__zz_when_Fp16Ops_l128_10_8;
  assign _zz__zz_when_Fp16Ops_l128_10_9 = _zz_when_Fp16Ops_l76_43[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_10_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_10_9};
  assign _zz__zz_when_Fp16Ops_l128_10_10 = _zz__zz_when_Fp16Ops_l128_10_11;
  assign _zz__zz_when_Fp16Ops_l128_10_12 = when_Fp16Ops_l108_10;
  assign _zz__zz_when_Fp16Ops_l128_10_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_10_12};
  assign _zz__zz_when_Fp16Ops_l128_10_13 = _zz__zz_when_Fp16Ops_l128_10_14;
  assign _zz__zz_when_Fp16Ops_l128_10_15 = when_Fp16Ops_l121_10;
  assign _zz__zz_when_Fp16Ops_l128_10_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_10_15};
  assign _zz__zz_dequant_fp16_2 = _zz_when_Fp16Ops_l128_10[4 : 0];
  assign _zz__zz_when_MacArrayV1_l201_7 = (- accum_int_3);
  assign _zz__zz_when_MacArrayV1_l251_11 = {1'd0, _zz_when_MacArrayV1_l251_9};
  assign _zz__zz_when_MacArrayV1_l251_11_2 = _zz_when_MacArrayV1_l251_10;
  assign _zz__zz_when_MacArrayV1_l251_11_1 = {10'd0, _zz__zz_when_MacArrayV1_l251_11_2};
  assign _zz__zz_when_MacArrayV1_l257_3_1 = (_zz__zz_when_MacArrayV1_l257_3_2 + 7'h0f);
  assign _zz__zz_when_MacArrayV1_l257_3_2 = {2'd0, _zz_when_MacArrayV1_l213_3};
  assign _zz__zz_when_MacArrayV1_l257_3_4 = when_MacArrayV1_l251_3;
  assign _zz__zz_when_MacArrayV1_l257_3_3 = {6'd0, _zz__zz_when_MacArrayV1_l257_3_4};
  assign _zz__zz_when_Fp16Ops_l121_35 = {1'd0, _zz_when_Fp16Ops_l121_33};
  assign _zz__zz_when_Fp16Ops_l121_35_2 = _zz_when_Fp16Ops_l121_34;
  assign _zz__zz_when_Fp16Ops_l121_35_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_35_2};
  assign _zz__zz_when_Fp16Ops_l128_11_1 = ($signed(_zz__zz_when_Fp16Ops_l128_11_2) + $signed(_zz__zz_when_Fp16Ops_l128_11_10));
  assign _zz__zz_when_Fp16Ops_l128_11_2 = ($signed(_zz__zz_when_Fp16Ops_l128_11_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_11_3 = ($signed(_zz__zz_when_Fp16Ops_l128_11_4) + $signed(_zz__zz_when_Fp16Ops_l128_11_7));
  assign _zz__zz_when_Fp16Ops_l128_11_4 = _zz__zz_when_Fp16Ops_l128_11_5;
  assign _zz__zz_when_Fp16Ops_l128_11_6 = _zz_when_Fp16Ops_l76_46[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_11_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_11_6};
  assign _zz__zz_when_Fp16Ops_l128_11_7 = _zz__zz_when_Fp16Ops_l128_11_8;
  assign _zz__zz_when_Fp16Ops_l128_11_9 = _zz_when_Fp16Ops_l76_47[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_11_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_11_9};
  assign _zz__zz_when_Fp16Ops_l128_11_10 = _zz__zz_when_Fp16Ops_l128_11_11;
  assign _zz__zz_when_Fp16Ops_l128_11_12 = when_Fp16Ops_l108_11;
  assign _zz__zz_when_Fp16Ops_l128_11_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_11_12};
  assign _zz__zz_when_Fp16Ops_l128_11_13 = _zz__zz_when_Fp16Ops_l128_11_14;
  assign _zz__zz_when_Fp16Ops_l128_11_15 = when_Fp16Ops_l121_11;
  assign _zz__zz_when_Fp16Ops_l128_11_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_11_15};
  assign _zz__zz_dequant_fp16_3 = _zz_when_Fp16Ops_l128_11[4 : 0];
  assign _zz__zz_when_MacArrayV1_l201_9 = (- accum_int_4);
  assign _zz__zz_when_MacArrayV1_l251_14 = {1'd0, _zz_when_MacArrayV1_l251_12};
  assign _zz__zz_when_MacArrayV1_l251_14_2 = _zz_when_MacArrayV1_l251_13;
  assign _zz__zz_when_MacArrayV1_l251_14_1 = {10'd0, _zz__zz_when_MacArrayV1_l251_14_2};
  assign _zz__zz_when_MacArrayV1_l257_4 = (_zz__zz_when_MacArrayV1_l257_4_1 + 7'h0f);
  assign _zz__zz_when_MacArrayV1_l257_4_1 = {2'd0, _zz_when_MacArrayV1_l213_4};
  assign _zz__zz_when_MacArrayV1_l257_4_3 = when_MacArrayV1_l251_4;
  assign _zz__zz_when_MacArrayV1_l257_4_2 = {6'd0, _zz__zz_when_MacArrayV1_l257_4_3};
  assign _zz__zz_when_Fp16Ops_l121_38 = {1'd0, _zz_when_Fp16Ops_l121_36};
  assign _zz__zz_when_Fp16Ops_l121_38_2 = _zz_when_Fp16Ops_l121_37;
  assign _zz__zz_when_Fp16Ops_l121_38_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_38_2};
  assign _zz__zz_when_Fp16Ops_l128_12_1 = ($signed(_zz__zz_when_Fp16Ops_l128_12_2) + $signed(_zz__zz_when_Fp16Ops_l128_12_10));
  assign _zz__zz_when_Fp16Ops_l128_12_2 = ($signed(_zz__zz_when_Fp16Ops_l128_12_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_12_3 = ($signed(_zz__zz_when_Fp16Ops_l128_12_4) + $signed(_zz__zz_when_Fp16Ops_l128_12_7));
  assign _zz__zz_when_Fp16Ops_l128_12_4 = _zz__zz_when_Fp16Ops_l128_12_5;
  assign _zz__zz_when_Fp16Ops_l128_12_6 = _zz_when_Fp16Ops_l76_50[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_12_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_12_6};
  assign _zz__zz_when_Fp16Ops_l128_12_7 = _zz__zz_when_Fp16Ops_l128_12_8;
  assign _zz__zz_when_Fp16Ops_l128_12_9 = _zz_when_Fp16Ops_l76_51[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_12_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_12_9};
  assign _zz__zz_when_Fp16Ops_l128_12_10 = _zz__zz_when_Fp16Ops_l128_12_11;
  assign _zz__zz_when_Fp16Ops_l128_12_12 = when_Fp16Ops_l108_12;
  assign _zz__zz_when_Fp16Ops_l128_12_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_12_12};
  assign _zz__zz_when_Fp16Ops_l128_12_13 = _zz__zz_when_Fp16Ops_l128_12_14;
  assign _zz__zz_when_Fp16Ops_l128_12_15 = when_Fp16Ops_l121_12;
  assign _zz__zz_when_Fp16Ops_l128_12_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_12_15};
  assign _zz__zz_dequant_fp16_4 = _zz_when_Fp16Ops_l128_12[4 : 0];
  assign _zz__zz_when_MacArrayV1_l201_11 = (- accum_int_5);
  assign _zz__zz_when_MacArrayV1_l251_17 = {1'd0, _zz_when_MacArrayV1_l251_15};
  assign _zz__zz_when_MacArrayV1_l251_17_2 = _zz_when_MacArrayV1_l251_16;
  assign _zz__zz_when_MacArrayV1_l251_17_1 = {10'd0, _zz__zz_when_MacArrayV1_l251_17_2};
  assign _zz__zz_when_MacArrayV1_l257_5 = (_zz__zz_when_MacArrayV1_l257_5_1 + 7'h0f);
  assign _zz__zz_when_MacArrayV1_l257_5_1 = {2'd0, _zz_when_MacArrayV1_l213_5};
  assign _zz__zz_when_MacArrayV1_l257_5_3 = when_MacArrayV1_l251_5;
  assign _zz__zz_when_MacArrayV1_l257_5_2 = {6'd0, _zz__zz_when_MacArrayV1_l257_5_3};
  assign _zz__zz_when_Fp16Ops_l121_41 = {1'd0, _zz_when_Fp16Ops_l121_39};
  assign _zz__zz_when_Fp16Ops_l121_41_2 = _zz_when_Fp16Ops_l121_40;
  assign _zz__zz_when_Fp16Ops_l121_41_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_41_2};
  assign _zz__zz_when_Fp16Ops_l128_13_1 = ($signed(_zz__zz_when_Fp16Ops_l128_13_2) + $signed(_zz__zz_when_Fp16Ops_l128_13_10));
  assign _zz__zz_when_Fp16Ops_l128_13_2 = ($signed(_zz__zz_when_Fp16Ops_l128_13_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_13_3 = ($signed(_zz__zz_when_Fp16Ops_l128_13_4) + $signed(_zz__zz_when_Fp16Ops_l128_13_7));
  assign _zz__zz_when_Fp16Ops_l128_13_4 = _zz__zz_when_Fp16Ops_l128_13_5;
  assign _zz__zz_when_Fp16Ops_l128_13_6 = _zz_when_Fp16Ops_l76_54[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_13_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_13_6};
  assign _zz__zz_when_Fp16Ops_l128_13_7 = _zz__zz_when_Fp16Ops_l128_13_8;
  assign _zz__zz_when_Fp16Ops_l128_13_9 = _zz_when_Fp16Ops_l76_55[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_13_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_13_9};
  assign _zz__zz_when_Fp16Ops_l128_13_10 = _zz__zz_when_Fp16Ops_l128_13_11;
  assign _zz__zz_when_Fp16Ops_l128_13_12 = when_Fp16Ops_l108_13;
  assign _zz__zz_when_Fp16Ops_l128_13_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_13_12};
  assign _zz__zz_when_Fp16Ops_l128_13_13 = _zz__zz_when_Fp16Ops_l128_13_14;
  assign _zz__zz_when_Fp16Ops_l128_13_15 = when_Fp16Ops_l121_13;
  assign _zz__zz_when_Fp16Ops_l128_13_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_13_15};
  assign _zz__zz_dequant_fp16_5 = _zz_when_Fp16Ops_l128_13[4 : 0];
  assign _zz__zz_when_MacArrayV1_l201_13 = (- accum_int_6);
  assign _zz__zz_when_MacArrayV1_l251_20 = {1'd0, _zz_when_MacArrayV1_l251_18};
  assign _zz__zz_when_MacArrayV1_l251_20_2 = _zz_when_MacArrayV1_l251_19;
  assign _zz__zz_when_MacArrayV1_l251_20_1 = {10'd0, _zz__zz_when_MacArrayV1_l251_20_2};
  assign _zz__zz_when_MacArrayV1_l257_6 = (_zz__zz_when_MacArrayV1_l257_6_1 + 7'h0f);
  assign _zz__zz_when_MacArrayV1_l257_6_1 = {2'd0, _zz_when_MacArrayV1_l213_6};
  assign _zz__zz_when_MacArrayV1_l257_6_3 = when_MacArrayV1_l251_6;
  assign _zz__zz_when_MacArrayV1_l257_6_2 = {6'd0, _zz__zz_when_MacArrayV1_l257_6_3};
  assign _zz__zz_when_Fp16Ops_l121_44 = {1'd0, _zz_when_Fp16Ops_l121_42};
  assign _zz__zz_when_Fp16Ops_l121_44_2 = _zz_when_Fp16Ops_l121_43;
  assign _zz__zz_when_Fp16Ops_l121_44_1 = {10'd0, _zz__zz_when_Fp16Ops_l121_44_2};
  assign _zz__zz_when_Fp16Ops_l128_14_1 = ($signed(_zz__zz_when_Fp16Ops_l128_14_2) + $signed(_zz__zz_when_Fp16Ops_l128_14_10));
  assign _zz__zz_when_Fp16Ops_l128_14_2 = ($signed(_zz__zz_when_Fp16Ops_l128_14_3) - $signed(8'h0f));
  assign _zz__zz_when_Fp16Ops_l128_14_3 = ($signed(_zz__zz_when_Fp16Ops_l128_14_4) + $signed(_zz__zz_when_Fp16Ops_l128_14_7));
  assign _zz__zz_when_Fp16Ops_l128_14_4 = _zz__zz_when_Fp16Ops_l128_14_5;
  assign _zz__zz_when_Fp16Ops_l128_14_6 = _zz_when_Fp16Ops_l76_58[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_14_5 = {3'd0, _zz__zz_when_Fp16Ops_l128_14_6};
  assign _zz__zz_when_Fp16Ops_l128_14_7 = _zz__zz_when_Fp16Ops_l128_14_8;
  assign _zz__zz_when_Fp16Ops_l128_14_9 = _zz_when_Fp16Ops_l76_59[14 : 10];
  assign _zz__zz_when_Fp16Ops_l128_14_8 = {3'd0, _zz__zz_when_Fp16Ops_l128_14_9};
  assign _zz__zz_when_Fp16Ops_l128_14_10 = _zz__zz_when_Fp16Ops_l128_14_11;
  assign _zz__zz_when_Fp16Ops_l128_14_12 = when_Fp16Ops_l108_14;
  assign _zz__zz_when_Fp16Ops_l128_14_11 = {7'd0, _zz__zz_when_Fp16Ops_l128_14_12};
  assign _zz__zz_when_Fp16Ops_l128_14_13 = _zz__zz_when_Fp16Ops_l128_14_14;
  assign _zz__zz_when_Fp16Ops_l128_14_15 = when_Fp16Ops_l121_14;
  assign _zz__zz_when_Fp16Ops_l128_14_14 = {7'd0, _zz__zz_when_Fp16Ops_l128_14_15};
  assign _zz__zz_dequant_fp16_6 = _zz_when_Fp16Ops_l128_14[4 : 0];
  assign _zz__zz_when_MacArrayV1_l201_15 = (- accum_int_7);
  assign _zz__zz_when_MacArrayV1_l251_23 = {1'd0, _zz_when_MacArrayV1_l251_21};
  assign _zz__zz_when_MacArrayV1_l251_23_2 = _zz_when_MacArrayV1_l251_22;
  assign _zz__zz_when_MacArrayV1_l251_23_1 = {10'd0, _zz__zz_when_MacArrayV1_l251_23_2};
  assign _zz__zz_when_MacArrayV1_l257_7 = (_zz__zz_when_MacArrayV1_l257_7_1 + 7'h0f);
  assign _zz__zz_when_MacArrayV1_l257_7_1 = {2'd0, _zz_when_MacArrayV1_l213_7};
  assign _zz__zz_when_MacArrayV1_l257_7_3 = when_MacArrayV1_l251_7;
  assign _zz__zz_when_MacArrayV1_l257_7_2 = {6'd0, _zz__zz_when_MacArrayV1_l257_7_3};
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
  assign _zz__zz_dequant_fp16_7 = _zz_when_Fp16Ops_l128_15[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_23 = {1'd0, _zz_when_Fp16Ops_l232_21};
  assign _zz__zz_when_Fp16Ops_l232_23_1 = {1'd0, _zz_when_Fp16Ops_l232_22};
  assign _zz__zz_when_Fp16Ops_l232_23_2 = {1'd0, _zz_when_Fp16Ops_l232_21};
  assign _zz__zz_when_Fp16Ops_l232_23_3 = {1'd0, _zz_when_Fp16Ops_l232_22};
  assign _zz__zz_when_Fp16Ops_l298_15_1 = _zz_when_Fp16Ops_l298_14[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_15 = {1'd0, _zz__zz_when_Fp16Ops_l298_15_1};
  assign _zz__zz_when_Fp16Ops_l298_15_3 = _zz_when_Fp16Ops_l298_14[1];
  assign _zz__zz_when_Fp16Ops_l298_15_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_15_3};
  assign _zz__zz_when_Fp16Ops_l304_6_1 = ($signed(_zz__zz_when_Fp16Ops_l304_6_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_6_2 = ($signed(_zz__zz_when_Fp16Ops_l304_6_3) + $signed(_zz__zz_when_Fp16Ops_l304_6_5));
  assign _zz__zz_when_Fp16Ops_l304_6_3 = _zz__zz_when_Fp16Ops_l304_6_4;
  assign _zz__zz_when_Fp16Ops_l304_6_4 = {3'd0, _zz_when_Fp16Ops_l213_29};
  assign _zz__zz_when_Fp16Ops_l304_6_5 = _zz__zz_when_Fp16Ops_l304_6_6;
  assign _zz__zz_when_Fp16Ops_l304_6_6 = {4'd0, switch_Fp16Ops_l272_7};
  assign _zz__zz_when_Fp16Ops_l304_6_7 = _zz__zz_when_Fp16Ops_l304_6_8;
  assign _zz__zz_when_Fp16Ops_l304_6_9 = when_Fp16Ops_l298_7;
  assign _zz__zz_when_Fp16Ops_l304_6_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_6_9};
  assign _zz__zz_accum_fp_0 = _zz_when_Fp16Ops_l304_6[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_26 = {1'd0, _zz_when_Fp16Ops_l232_24};
  assign _zz__zz_when_Fp16Ops_l232_26_1 = {1'd0, _zz_when_Fp16Ops_l232_25};
  assign _zz__zz_when_Fp16Ops_l232_26_2 = {1'd0, _zz_when_Fp16Ops_l232_24};
  assign _zz__zz_when_Fp16Ops_l232_26_3 = {1'd0, _zz_when_Fp16Ops_l232_25};
  assign _zz__zz_when_Fp16Ops_l298_17_1 = _zz_when_Fp16Ops_l298_16[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_17 = {1'd0, _zz__zz_when_Fp16Ops_l298_17_1};
  assign _zz__zz_when_Fp16Ops_l298_17_3 = _zz_when_Fp16Ops_l298_16[1];
  assign _zz__zz_when_Fp16Ops_l298_17_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_17_3};
  assign _zz__zz_when_Fp16Ops_l304_7_1 = ($signed(_zz__zz_when_Fp16Ops_l304_7_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_7_2 = ($signed(_zz__zz_when_Fp16Ops_l304_7_3) + $signed(_zz__zz_when_Fp16Ops_l304_7_5));
  assign _zz__zz_when_Fp16Ops_l304_7_3 = _zz__zz_when_Fp16Ops_l304_7_4;
  assign _zz__zz_when_Fp16Ops_l304_7_4 = {3'd0, _zz_when_Fp16Ops_l213_33};
  assign _zz__zz_when_Fp16Ops_l304_7_5 = _zz__zz_when_Fp16Ops_l304_7_6;
  assign _zz__zz_when_Fp16Ops_l304_7_6 = {4'd0, switch_Fp16Ops_l272_8};
  assign _zz__zz_when_Fp16Ops_l304_7_7 = _zz__zz_when_Fp16Ops_l304_7_8;
  assign _zz__zz_when_Fp16Ops_l304_7_9 = when_Fp16Ops_l298_8;
  assign _zz__zz_when_Fp16Ops_l304_7_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_7_9};
  assign _zz__zz_accum_fp_1 = _zz_when_Fp16Ops_l304_7[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_29 = {1'd0, _zz_when_Fp16Ops_l232_27};
  assign _zz__zz_when_Fp16Ops_l232_29_1 = {1'd0, _zz_when_Fp16Ops_l232_28};
  assign _zz__zz_when_Fp16Ops_l232_29_2 = {1'd0, _zz_when_Fp16Ops_l232_27};
  assign _zz__zz_when_Fp16Ops_l232_29_3 = {1'd0, _zz_when_Fp16Ops_l232_28};
  assign _zz__zz_when_Fp16Ops_l298_19_1 = _zz_when_Fp16Ops_l298_18[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_19 = {1'd0, _zz__zz_when_Fp16Ops_l298_19_1};
  assign _zz__zz_when_Fp16Ops_l298_19_3 = _zz_when_Fp16Ops_l298_18[1];
  assign _zz__zz_when_Fp16Ops_l298_19_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_19_3};
  assign _zz__zz_when_Fp16Ops_l304_8_1 = ($signed(_zz__zz_when_Fp16Ops_l304_8_2) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_8_2 = ($signed(_zz__zz_when_Fp16Ops_l304_8_3) + $signed(_zz__zz_when_Fp16Ops_l304_8_5));
  assign _zz__zz_when_Fp16Ops_l304_8_3 = _zz__zz_when_Fp16Ops_l304_8_4;
  assign _zz__zz_when_Fp16Ops_l304_8_4 = {3'd0, _zz_when_Fp16Ops_l213_37};
  assign _zz__zz_when_Fp16Ops_l304_8_5 = _zz__zz_when_Fp16Ops_l304_8_6;
  assign _zz__zz_when_Fp16Ops_l304_8_6 = {4'd0, switch_Fp16Ops_l272_9};
  assign _zz__zz_when_Fp16Ops_l304_8_7 = _zz__zz_when_Fp16Ops_l304_8_8;
  assign _zz__zz_when_Fp16Ops_l304_8_9 = when_Fp16Ops_l298_9;
  assign _zz__zz_when_Fp16Ops_l304_8_8 = {7'd0, _zz__zz_when_Fp16Ops_l304_8_9};
  assign _zz__zz_accum_fp_2 = _zz_when_Fp16Ops_l304_8[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_32 = {1'd0, _zz_when_Fp16Ops_l232_30};
  assign _zz__zz_when_Fp16Ops_l232_32_1 = {1'd0, _zz_when_Fp16Ops_l232_31};
  assign _zz__zz_when_Fp16Ops_l232_32_2 = {1'd0, _zz_when_Fp16Ops_l232_30};
  assign _zz__zz_when_Fp16Ops_l232_32_3 = {1'd0, _zz_when_Fp16Ops_l232_31};
  assign _zz__zz_when_Fp16Ops_l298_21_1 = _zz_when_Fp16Ops_l298_20[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_21 = {1'd0, _zz__zz_when_Fp16Ops_l298_21_1};
  assign _zz__zz_when_Fp16Ops_l298_21_3 = _zz_when_Fp16Ops_l298_20[1];
  assign _zz__zz_when_Fp16Ops_l298_21_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_21_3};
  assign _zz__zz_when_Fp16Ops_l304_9 = ($signed(_zz__zz_when_Fp16Ops_l304_9_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_9_1 = ($signed(_zz__zz_when_Fp16Ops_l304_9_2) + $signed(_zz__zz_when_Fp16Ops_l304_9_4));
  assign _zz__zz_when_Fp16Ops_l304_9_2 = _zz__zz_when_Fp16Ops_l304_9_3;
  assign _zz__zz_when_Fp16Ops_l304_9_3 = {3'd0, _zz_when_Fp16Ops_l213_41};
  assign _zz__zz_when_Fp16Ops_l304_9_4 = _zz__zz_when_Fp16Ops_l304_9_5;
  assign _zz__zz_when_Fp16Ops_l304_9_5 = {4'd0, switch_Fp16Ops_l272_10};
  assign _zz__zz_when_Fp16Ops_l304_9_6 = _zz__zz_when_Fp16Ops_l304_9_7;
  assign _zz__zz_when_Fp16Ops_l304_9_8 = when_Fp16Ops_l298_10;
  assign _zz__zz_when_Fp16Ops_l304_9_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_9_8};
  assign _zz__zz_accum_fp_3 = _zz_when_Fp16Ops_l304_9[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_35 = {1'd0, _zz_when_Fp16Ops_l232_33};
  assign _zz__zz_when_Fp16Ops_l232_35_1 = {1'd0, _zz_when_Fp16Ops_l232_34};
  assign _zz__zz_when_Fp16Ops_l232_35_2 = {1'd0, _zz_when_Fp16Ops_l232_33};
  assign _zz__zz_when_Fp16Ops_l232_35_3 = {1'd0, _zz_when_Fp16Ops_l232_34};
  assign _zz__zz_when_Fp16Ops_l298_23_1 = _zz_when_Fp16Ops_l298_22[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_23 = {1'd0, _zz__zz_when_Fp16Ops_l298_23_1};
  assign _zz__zz_when_Fp16Ops_l298_23_3 = _zz_when_Fp16Ops_l298_22[1];
  assign _zz__zz_when_Fp16Ops_l298_23_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_23_3};
  assign _zz__zz_when_Fp16Ops_l304_10 = ($signed(_zz__zz_when_Fp16Ops_l304_10_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_10_1 = ($signed(_zz__zz_when_Fp16Ops_l304_10_2) + $signed(_zz__zz_when_Fp16Ops_l304_10_4));
  assign _zz__zz_when_Fp16Ops_l304_10_2 = _zz__zz_when_Fp16Ops_l304_10_3;
  assign _zz__zz_when_Fp16Ops_l304_10_3 = {3'd0, _zz_when_Fp16Ops_l213_45};
  assign _zz__zz_when_Fp16Ops_l304_10_4 = _zz__zz_when_Fp16Ops_l304_10_5;
  assign _zz__zz_when_Fp16Ops_l304_10_5 = {4'd0, switch_Fp16Ops_l272_11};
  assign _zz__zz_when_Fp16Ops_l304_10_6 = _zz__zz_when_Fp16Ops_l304_10_7;
  assign _zz__zz_when_Fp16Ops_l304_10_8 = when_Fp16Ops_l298_11;
  assign _zz__zz_when_Fp16Ops_l304_10_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_10_8};
  assign _zz__zz_accum_fp_4 = _zz_when_Fp16Ops_l304_10[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_38 = {1'd0, _zz_when_Fp16Ops_l232_36};
  assign _zz__zz_when_Fp16Ops_l232_38_1 = {1'd0, _zz_when_Fp16Ops_l232_37};
  assign _zz__zz_when_Fp16Ops_l232_38_2 = {1'd0, _zz_when_Fp16Ops_l232_36};
  assign _zz__zz_when_Fp16Ops_l232_38_3 = {1'd0, _zz_when_Fp16Ops_l232_37};
  assign _zz__zz_when_Fp16Ops_l298_25_1 = _zz_when_Fp16Ops_l298_24[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_25 = {1'd0, _zz__zz_when_Fp16Ops_l298_25_1};
  assign _zz__zz_when_Fp16Ops_l298_25_3 = _zz_when_Fp16Ops_l298_24[1];
  assign _zz__zz_when_Fp16Ops_l298_25_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_25_3};
  assign _zz__zz_when_Fp16Ops_l304_11 = ($signed(_zz__zz_when_Fp16Ops_l304_11_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_11_1 = ($signed(_zz__zz_when_Fp16Ops_l304_11_2) + $signed(_zz__zz_when_Fp16Ops_l304_11_4));
  assign _zz__zz_when_Fp16Ops_l304_11_2 = _zz__zz_when_Fp16Ops_l304_11_3;
  assign _zz__zz_when_Fp16Ops_l304_11_3 = {3'd0, _zz_when_Fp16Ops_l213_49};
  assign _zz__zz_when_Fp16Ops_l304_11_4 = _zz__zz_when_Fp16Ops_l304_11_5;
  assign _zz__zz_when_Fp16Ops_l304_11_5 = {4'd0, switch_Fp16Ops_l272_12};
  assign _zz__zz_when_Fp16Ops_l304_11_6 = _zz__zz_when_Fp16Ops_l304_11_7;
  assign _zz__zz_when_Fp16Ops_l304_11_8 = when_Fp16Ops_l298_12;
  assign _zz__zz_when_Fp16Ops_l304_11_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_11_8};
  assign _zz__zz_accum_fp_5 = _zz_when_Fp16Ops_l304_11[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_41 = {1'd0, _zz_when_Fp16Ops_l232_39};
  assign _zz__zz_when_Fp16Ops_l232_41_1 = {1'd0, _zz_when_Fp16Ops_l232_40};
  assign _zz__zz_when_Fp16Ops_l232_41_2 = {1'd0, _zz_when_Fp16Ops_l232_39};
  assign _zz__zz_when_Fp16Ops_l232_41_3 = {1'd0, _zz_when_Fp16Ops_l232_40};
  assign _zz__zz_when_Fp16Ops_l298_27_1 = _zz_when_Fp16Ops_l298_26[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_27 = {1'd0, _zz__zz_when_Fp16Ops_l298_27_1};
  assign _zz__zz_when_Fp16Ops_l298_27_3 = _zz_when_Fp16Ops_l298_26[1];
  assign _zz__zz_when_Fp16Ops_l298_27_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_27_3};
  assign _zz__zz_when_Fp16Ops_l304_12 = ($signed(_zz__zz_when_Fp16Ops_l304_12_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_12_1 = ($signed(_zz__zz_when_Fp16Ops_l304_12_2) + $signed(_zz__zz_when_Fp16Ops_l304_12_4));
  assign _zz__zz_when_Fp16Ops_l304_12_2 = _zz__zz_when_Fp16Ops_l304_12_3;
  assign _zz__zz_when_Fp16Ops_l304_12_3 = {3'd0, _zz_when_Fp16Ops_l213_53};
  assign _zz__zz_when_Fp16Ops_l304_12_4 = _zz__zz_when_Fp16Ops_l304_12_5;
  assign _zz__zz_when_Fp16Ops_l304_12_5 = {4'd0, switch_Fp16Ops_l272_13};
  assign _zz__zz_when_Fp16Ops_l304_12_6 = _zz__zz_when_Fp16Ops_l304_12_7;
  assign _zz__zz_when_Fp16Ops_l304_12_8 = when_Fp16Ops_l298_13;
  assign _zz__zz_when_Fp16Ops_l304_12_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_12_8};
  assign _zz__zz_accum_fp_6 = _zz_when_Fp16Ops_l304_12[4 : 0];
  assign _zz__zz_when_Fp16Ops_l232_44 = {1'd0, _zz_when_Fp16Ops_l232_42};
  assign _zz__zz_when_Fp16Ops_l232_44_1 = {1'd0, _zz_when_Fp16Ops_l232_43};
  assign _zz__zz_when_Fp16Ops_l232_44_2 = {1'd0, _zz_when_Fp16Ops_l232_42};
  assign _zz__zz_when_Fp16Ops_l232_44_3 = {1'd0, _zz_when_Fp16Ops_l232_43};
  assign _zz__zz_when_Fp16Ops_l298_29_1 = _zz_when_Fp16Ops_l298_28[11 : 2];
  assign _zz__zz_when_Fp16Ops_l298_29 = {1'd0, _zz__zz_when_Fp16Ops_l298_29_1};
  assign _zz__zz_when_Fp16Ops_l298_29_3 = _zz_when_Fp16Ops_l298_28[1];
  assign _zz__zz_when_Fp16Ops_l298_29_2 = {10'd0, _zz__zz_when_Fp16Ops_l298_29_3};
  assign _zz__zz_when_Fp16Ops_l304_13 = ($signed(_zz__zz_when_Fp16Ops_l304_13_1) - $signed(8'h0c));
  assign _zz__zz_when_Fp16Ops_l304_13_1 = ($signed(_zz__zz_when_Fp16Ops_l304_13_2) + $signed(_zz__zz_when_Fp16Ops_l304_13_4));
  assign _zz__zz_when_Fp16Ops_l304_13_2 = _zz__zz_when_Fp16Ops_l304_13_3;
  assign _zz__zz_when_Fp16Ops_l304_13_3 = {3'd0, _zz_when_Fp16Ops_l213_57};
  assign _zz__zz_when_Fp16Ops_l304_13_4 = _zz__zz_when_Fp16Ops_l304_13_5;
  assign _zz__zz_when_Fp16Ops_l304_13_5 = {4'd0, switch_Fp16Ops_l272_14};
  assign _zz__zz_when_Fp16Ops_l304_13_6 = _zz__zz_when_Fp16Ops_l304_13_7;
  assign _zz__zz_when_Fp16Ops_l304_13_8 = when_Fp16Ops_l298_14;
  assign _zz__zz_when_Fp16Ops_l304_13_7 = {7'd0, _zz__zz_when_Fp16Ops_l304_13_8};
  assign _zz__zz_accum_fp_7 = _zz_when_Fp16Ops_l304_13[4 : 0];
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
  assign _zz_when_Fp16Ops_l76 = lat_weights[15 : 0];
  assign _zz_when_Fp16Ops_l76_1 = lat_acts[15 : 0];
  assign _zz_when_Fp16Ops_l76_2 = (((_zz_when_Fp16Ops_l76[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76[15],15'h0} : _zz_when_Fp16Ops_l76);
  assign _zz_when_Fp16Ops_l76_3 = (((_zz_when_Fp16Ops_l76_1[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_1[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_1[15],15'h0} : _zz_when_Fp16Ops_l76_1);
  assign _zz_fp_products_0_1 = (_zz_when_Fp16Ops_l76_2[15] ^ _zz_when_Fp16Ops_l76_3[15]);
  assign _zz_when_Fp16Ops_l78 = (_zz_when_Fp16Ops_l76_2[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_1 = (_zz_when_Fp16Ops_l76_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_2 = ((_zz_when_Fp16Ops_l76_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_2[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_3 = ((_zz_when_Fp16Ops_l76_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76 = (((_zz_when_Fp16Ops_l76_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76) begin
      _zz_fp_products_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78) begin
        _zz_fp_products_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80) begin
          _zz_fp_products_0 = {{_zz_fp_products_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82) begin
            _zz_fp_products_0 = {_zz_fp_products_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128) begin
              _zz_fp_products_0 = {{_zz_fp_products_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130) begin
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

  assign _zz_when_Fp16Ops_l108 = ({1'b1,_zz_when_Fp16Ops_l76_2[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_3[9 : 0]});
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
      _zz_fp_products_0_2 = 10'h0;
    end else begin
      _zz_fp_products_0_2 = _zz_when_Fp16Ops_l121_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l128 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128));
  assign when_Fp16Ops_l130 = ($signed(_zz_when_Fp16Ops_l128) <= $signed(8'h0));
  assign when_Fp16Ops_l78 = ((_zz_when_Fp16Ops_l78_2 && _zz_when_Fp16Ops_l78_1) || (_zz_when_Fp16Ops_l78 && _zz_when_Fp16Ops_l78_3));
  assign when_Fp16Ops_l80 = (_zz_when_Fp16Ops_l78_2 || _zz_when_Fp16Ops_l78_3);
  assign when_Fp16Ops_l82 = (_zz_when_Fp16Ops_l78 || _zz_when_Fp16Ops_l78_1);
  assign fp_products_0 = _zz_fp_products_0;
  assign _zz_when_Fp16Ops_l76_4 = lat_weights[31 : 16];
  assign _zz_when_Fp16Ops_l76_5 = lat_acts[31 : 16];
  assign _zz_when_Fp16Ops_l76_6 = (((_zz_when_Fp16Ops_l76_4[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_4[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_4[15],15'h0} : _zz_when_Fp16Ops_l76_4);
  assign _zz_when_Fp16Ops_l76_7 = (((_zz_when_Fp16Ops_l76_5[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_5[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_5[15],15'h0} : _zz_when_Fp16Ops_l76_5);
  assign _zz_fp_products_1_1 = (_zz_when_Fp16Ops_l76_6[15] ^ _zz_when_Fp16Ops_l76_7[15]);
  assign _zz_when_Fp16Ops_l78_4 = (_zz_when_Fp16Ops_l76_6[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_5 = (_zz_when_Fp16Ops_l76_7[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_6 = ((_zz_when_Fp16Ops_l76_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_6[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_7 = ((_zz_when_Fp16Ops_l76_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_1 = (((_zz_when_Fp16Ops_l76_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_1) begin
      _zz_fp_products_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_1) begin
        _zz_fp_products_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_1) begin
          _zz_fp_products_1 = {{_zz_fp_products_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_1) begin
            _zz_fp_products_1 = {_zz_fp_products_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_1) begin
              _zz_fp_products_1 = {{_zz_fp_products_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_1) begin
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

  assign _zz_when_Fp16Ops_l108_1 = ({1'b1,_zz_when_Fp16Ops_l76_6[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_7[9 : 0]});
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
      _zz_fp_products_1_2 = 10'h0;
    end else begin
      _zz_fp_products_1_2 = _zz_when_Fp16Ops_l121_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_1));
  assign when_Fp16Ops_l130_1 = ($signed(_zz_when_Fp16Ops_l128_1) <= $signed(8'h0));
  assign when_Fp16Ops_l78_1 = ((_zz_when_Fp16Ops_l78_6 && _zz_when_Fp16Ops_l78_5) || (_zz_when_Fp16Ops_l78_4 && _zz_when_Fp16Ops_l78_7));
  assign when_Fp16Ops_l80_1 = (_zz_when_Fp16Ops_l78_6 || _zz_when_Fp16Ops_l78_7);
  assign when_Fp16Ops_l82_1 = (_zz_when_Fp16Ops_l78_4 || _zz_when_Fp16Ops_l78_5);
  assign fp_products_1 = _zz_fp_products_1;
  assign _zz_when_Fp16Ops_l76_8 = lat_weights[47 : 32];
  assign _zz_when_Fp16Ops_l76_9 = lat_acts[47 : 32];
  assign _zz_when_Fp16Ops_l76_10 = (((_zz_when_Fp16Ops_l76_8[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_8[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_8[15],15'h0} : _zz_when_Fp16Ops_l76_8);
  assign _zz_when_Fp16Ops_l76_11 = (((_zz_when_Fp16Ops_l76_9[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_9[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_9[15],15'h0} : _zz_when_Fp16Ops_l76_9);
  assign _zz_fp_products_2_1 = (_zz_when_Fp16Ops_l76_10[15] ^ _zz_when_Fp16Ops_l76_11[15]);
  assign _zz_when_Fp16Ops_l78_8 = (_zz_when_Fp16Ops_l76_10[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_9 = (_zz_when_Fp16Ops_l76_11[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_10 = ((_zz_when_Fp16Ops_l76_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_10[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_11 = ((_zz_when_Fp16Ops_l76_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_2 = (((_zz_when_Fp16Ops_l76_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_10[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_2) begin
      _zz_fp_products_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_2) begin
        _zz_fp_products_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_2) begin
          _zz_fp_products_2 = {{_zz_fp_products_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_2) begin
            _zz_fp_products_2 = {_zz_fp_products_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_2) begin
              _zz_fp_products_2 = {{_zz_fp_products_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_2) begin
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

  assign _zz_when_Fp16Ops_l108_2 = ({1'b1,_zz_when_Fp16Ops_l76_10[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_11[9 : 0]});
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
      _zz_fp_products_2_2 = 10'h0;
    end else begin
      _zz_fp_products_2_2 = _zz_when_Fp16Ops_l121_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_2));
  assign when_Fp16Ops_l130_2 = ($signed(_zz_when_Fp16Ops_l128_2) <= $signed(8'h0));
  assign when_Fp16Ops_l78_2 = ((_zz_when_Fp16Ops_l78_10 && _zz_when_Fp16Ops_l78_9) || (_zz_when_Fp16Ops_l78_8 && _zz_when_Fp16Ops_l78_11));
  assign when_Fp16Ops_l80_2 = (_zz_when_Fp16Ops_l78_10 || _zz_when_Fp16Ops_l78_11);
  assign when_Fp16Ops_l82_2 = (_zz_when_Fp16Ops_l78_8 || _zz_when_Fp16Ops_l78_9);
  assign fp_products_2 = _zz_fp_products_2;
  assign _zz_when_Fp16Ops_l76_12 = lat_weights[63 : 48];
  assign _zz_when_Fp16Ops_l76_13 = lat_acts[63 : 48];
  assign _zz_when_Fp16Ops_l76_14 = (((_zz_when_Fp16Ops_l76_12[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_12[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_12[15],15'h0} : _zz_when_Fp16Ops_l76_12);
  assign _zz_when_Fp16Ops_l76_15 = (((_zz_when_Fp16Ops_l76_13[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_13[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_13[15],15'h0} : _zz_when_Fp16Ops_l76_13);
  assign _zz_fp_products_3_1 = (_zz_when_Fp16Ops_l76_14[15] ^ _zz_when_Fp16Ops_l76_15[15]);
  assign _zz_when_Fp16Ops_l78_12 = (_zz_when_Fp16Ops_l76_14[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_13 = (_zz_when_Fp16Ops_l76_15[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_14 = ((_zz_when_Fp16Ops_l76_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_14[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_15 = ((_zz_when_Fp16Ops_l76_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_15[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_3 = (((_zz_when_Fp16Ops_l76_14[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_14[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_15[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_15[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_3) begin
      _zz_fp_products_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_3) begin
        _zz_fp_products_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_3) begin
          _zz_fp_products_3 = {{_zz_fp_products_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_3) begin
            _zz_fp_products_3 = {_zz_fp_products_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_3) begin
              _zz_fp_products_3 = {{_zz_fp_products_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_3) begin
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

  assign _zz_when_Fp16Ops_l108_3 = ({1'b1,_zz_when_Fp16Ops_l76_14[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_15[9 : 0]});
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
      _zz_fp_products_3_2 = 10'h0;
    end else begin
      _zz_fp_products_3_2 = _zz_when_Fp16Ops_l121_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_3));
  assign when_Fp16Ops_l130_3 = ($signed(_zz_when_Fp16Ops_l128_3) <= $signed(8'h0));
  assign when_Fp16Ops_l78_3 = ((_zz_when_Fp16Ops_l78_14 && _zz_when_Fp16Ops_l78_13) || (_zz_when_Fp16Ops_l78_12 && _zz_when_Fp16Ops_l78_15));
  assign when_Fp16Ops_l80_3 = (_zz_when_Fp16Ops_l78_14 || _zz_when_Fp16Ops_l78_15);
  assign when_Fp16Ops_l82_3 = (_zz_when_Fp16Ops_l78_12 || _zz_when_Fp16Ops_l78_13);
  assign fp_products_3 = _zz_fp_products_3;
  assign _zz_when_Fp16Ops_l76_16 = lat_weights[79 : 64];
  assign _zz_when_Fp16Ops_l76_17 = lat_acts[79 : 64];
  assign _zz_when_Fp16Ops_l76_18 = (((_zz_when_Fp16Ops_l76_16[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_16[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_16[15],15'h0} : _zz_when_Fp16Ops_l76_16);
  assign _zz_when_Fp16Ops_l76_19 = (((_zz_when_Fp16Ops_l76_17[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_17[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_17[15],15'h0} : _zz_when_Fp16Ops_l76_17);
  assign _zz_fp_products_4_1 = (_zz_when_Fp16Ops_l76_18[15] ^ _zz_when_Fp16Ops_l76_19[15]);
  assign _zz_when_Fp16Ops_l78_16 = (_zz_when_Fp16Ops_l76_18[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_17 = (_zz_when_Fp16Ops_l76_19[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_18 = ((_zz_when_Fp16Ops_l76_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_18[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_19 = ((_zz_when_Fp16Ops_l76_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_19[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_4 = (((_zz_when_Fp16Ops_l76_18[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_18[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_19[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_19[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_4) begin
      _zz_fp_products_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_4) begin
        _zz_fp_products_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_4) begin
          _zz_fp_products_4 = {{_zz_fp_products_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_4) begin
            _zz_fp_products_4 = {_zz_fp_products_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_4) begin
              _zz_fp_products_4 = {{_zz_fp_products_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_4) begin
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

  assign _zz_when_Fp16Ops_l108_4 = ({1'b1,_zz_when_Fp16Ops_l76_18[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_19[9 : 0]});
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
      _zz_fp_products_4_2 = 10'h0;
    end else begin
      _zz_fp_products_4_2 = _zz_when_Fp16Ops_l121_14[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_4));
  assign when_Fp16Ops_l130_4 = ($signed(_zz_when_Fp16Ops_l128_4) <= $signed(8'h0));
  assign when_Fp16Ops_l78_4 = ((_zz_when_Fp16Ops_l78_18 && _zz_when_Fp16Ops_l78_17) || (_zz_when_Fp16Ops_l78_16 && _zz_when_Fp16Ops_l78_19));
  assign when_Fp16Ops_l80_4 = (_zz_when_Fp16Ops_l78_18 || _zz_when_Fp16Ops_l78_19);
  assign when_Fp16Ops_l82_4 = (_zz_when_Fp16Ops_l78_16 || _zz_when_Fp16Ops_l78_17);
  assign fp_products_4 = _zz_fp_products_4;
  assign _zz_when_Fp16Ops_l76_20 = lat_weights[95 : 80];
  assign _zz_when_Fp16Ops_l76_21 = lat_acts[95 : 80];
  assign _zz_when_Fp16Ops_l76_22 = (((_zz_when_Fp16Ops_l76_20[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_20[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_20[15],15'h0} : _zz_when_Fp16Ops_l76_20);
  assign _zz_when_Fp16Ops_l76_23 = (((_zz_when_Fp16Ops_l76_21[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_21[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_21[15],15'h0} : _zz_when_Fp16Ops_l76_21);
  assign _zz_fp_products_5_1 = (_zz_when_Fp16Ops_l76_22[15] ^ _zz_when_Fp16Ops_l76_23[15]);
  assign _zz_when_Fp16Ops_l78_20 = (_zz_when_Fp16Ops_l76_22[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_21 = (_zz_when_Fp16Ops_l76_23[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_22 = ((_zz_when_Fp16Ops_l76_22[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_22[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_23 = ((_zz_when_Fp16Ops_l76_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_23[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_5 = (((_zz_when_Fp16Ops_l76_22[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_22[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_23[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_23[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_5) begin
      _zz_fp_products_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_5) begin
        _zz_fp_products_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_5) begin
          _zz_fp_products_5 = {{_zz_fp_products_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_5) begin
            _zz_fp_products_5 = {_zz_fp_products_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_5) begin
              _zz_fp_products_5 = {{_zz_fp_products_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_5) begin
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

  assign _zz_when_Fp16Ops_l108_5 = ({1'b1,_zz_when_Fp16Ops_l76_22[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_23[9 : 0]});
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
      _zz_fp_products_5_2 = 10'h0;
    end else begin
      _zz_fp_products_5_2 = _zz_when_Fp16Ops_l121_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_5));
  assign when_Fp16Ops_l130_5 = ($signed(_zz_when_Fp16Ops_l128_5) <= $signed(8'h0));
  assign when_Fp16Ops_l78_5 = ((_zz_when_Fp16Ops_l78_22 && _zz_when_Fp16Ops_l78_21) || (_zz_when_Fp16Ops_l78_20 && _zz_when_Fp16Ops_l78_23));
  assign when_Fp16Ops_l80_5 = (_zz_when_Fp16Ops_l78_22 || _zz_when_Fp16Ops_l78_23);
  assign when_Fp16Ops_l82_5 = (_zz_when_Fp16Ops_l78_20 || _zz_when_Fp16Ops_l78_21);
  assign fp_products_5 = _zz_fp_products_5;
  assign _zz_when_Fp16Ops_l76_24 = lat_weights[111 : 96];
  assign _zz_when_Fp16Ops_l76_25 = lat_acts[111 : 96];
  assign _zz_when_Fp16Ops_l76_26 = (((_zz_when_Fp16Ops_l76_24[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_24[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_24[15],15'h0} : _zz_when_Fp16Ops_l76_24);
  assign _zz_when_Fp16Ops_l76_27 = (((_zz_when_Fp16Ops_l76_25[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_25[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_25[15],15'h0} : _zz_when_Fp16Ops_l76_25);
  assign _zz_fp_products_6_1 = (_zz_when_Fp16Ops_l76_26[15] ^ _zz_when_Fp16Ops_l76_27[15]);
  assign _zz_when_Fp16Ops_l78_24 = (_zz_when_Fp16Ops_l76_26[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_25 = (_zz_when_Fp16Ops_l76_27[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_26 = ((_zz_when_Fp16Ops_l76_26[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_26[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_27 = ((_zz_when_Fp16Ops_l76_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_27[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_6 = (((_zz_when_Fp16Ops_l76_26[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_26[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_27[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_27[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_6) begin
      _zz_fp_products_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_6) begin
        _zz_fp_products_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_6) begin
          _zz_fp_products_6 = {{_zz_fp_products_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_6) begin
            _zz_fp_products_6 = {_zz_fp_products_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_6) begin
              _zz_fp_products_6 = {{_zz_fp_products_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_6) begin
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

  assign _zz_when_Fp16Ops_l108_6 = ({1'b1,_zz_when_Fp16Ops_l76_26[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_27[9 : 0]});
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
      _zz_fp_products_6_2 = 10'h0;
    end else begin
      _zz_fp_products_6_2 = _zz_when_Fp16Ops_l121_20[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_6 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_6));
  assign when_Fp16Ops_l130_6 = ($signed(_zz_when_Fp16Ops_l128_6) <= $signed(8'h0));
  assign when_Fp16Ops_l78_6 = ((_zz_when_Fp16Ops_l78_26 && _zz_when_Fp16Ops_l78_25) || (_zz_when_Fp16Ops_l78_24 && _zz_when_Fp16Ops_l78_27));
  assign when_Fp16Ops_l80_6 = (_zz_when_Fp16Ops_l78_26 || _zz_when_Fp16Ops_l78_27);
  assign when_Fp16Ops_l82_6 = (_zz_when_Fp16Ops_l78_24 || _zz_when_Fp16Ops_l78_25);
  assign fp_products_6 = _zz_fp_products_6;
  assign _zz_when_Fp16Ops_l76_28 = lat_weights[127 : 112];
  assign _zz_when_Fp16Ops_l76_29 = lat_acts[127 : 112];
  assign _zz_when_Fp16Ops_l76_30 = (((_zz_when_Fp16Ops_l76_28[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_28[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_28[15],15'h0} : _zz_when_Fp16Ops_l76_28);
  assign _zz_when_Fp16Ops_l76_31 = (((_zz_when_Fp16Ops_l76_29[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_29[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_29[15],15'h0} : _zz_when_Fp16Ops_l76_29);
  assign _zz_fp_products_7_1 = (_zz_when_Fp16Ops_l76_30[15] ^ _zz_when_Fp16Ops_l76_31[15]);
  assign _zz_when_Fp16Ops_l78_28 = (_zz_when_Fp16Ops_l76_30[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_29 = (_zz_when_Fp16Ops_l76_31[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_30 = ((_zz_when_Fp16Ops_l76_30[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_30[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_31 = ((_zz_when_Fp16Ops_l76_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_31[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_7 = (((_zz_when_Fp16Ops_l76_30[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_30[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_31[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_31[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_7) begin
      _zz_fp_products_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_7) begin
        _zz_fp_products_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_7) begin
          _zz_fp_products_7 = {{_zz_fp_products_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_7) begin
            _zz_fp_products_7 = {_zz_fp_products_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_7) begin
              _zz_fp_products_7 = {{_zz_fp_products_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_7) begin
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

  assign _zz_when_Fp16Ops_l108_7 = ({1'b1,_zz_when_Fp16Ops_l76_30[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_31[9 : 0]});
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
      _zz_fp_products_7_2 = 10'h0;
    end else begin
      _zz_fp_products_7_2 = _zz_when_Fp16Ops_l121_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_7));
  assign when_Fp16Ops_l130_7 = ($signed(_zz_when_Fp16Ops_l128_7) <= $signed(8'h0));
  assign when_Fp16Ops_l78_7 = ((_zz_when_Fp16Ops_l78_30 && _zz_when_Fp16Ops_l78_29) || (_zz_when_Fp16Ops_l78_28 && _zz_when_Fp16Ops_l78_31));
  assign when_Fp16Ops_l80_7 = (_zz_when_Fp16Ops_l78_30 || _zz_when_Fp16Ops_l78_31);
  assign when_Fp16Ops_l82_7 = (_zz_when_Fp16Ops_l78_28 || _zz_when_Fp16Ops_l78_29);
  assign fp_products_7 = _zz_fp_products_7;
  assign _zz_when_Fp16Ops_l184 = (((fp_products_0[14 : 10] == 5'h0) && (fp_products_0[9 : 0] != 10'h0)) ? {fp_products_0[15],15'h0} : fp_products_0);
  assign _zz_when_Fp16Ops_l186 = (((fp_products_1[14 : 10] == 5'h0) && (fp_products_1[9 : 0] != 10'h0)) ? {fp_products_1[15],15'h0} : fp_products_1);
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
      _zz_fp_sum_l0_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172) begin
        if(when_Fp16Ops_l173) begin
          _zz_fp_sum_l0_0 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l184;
        end
      end else begin
        if(when_Fp16Ops_l178) begin
          _zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l184;
        end else begin
          if(when_Fp16Ops_l180) begin
            _zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l186;
          end else begin
            if(when_Fp16Ops_l182) begin
              _zz_fp_sum_l0_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184) begin
                _zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l186;
              end else begin
                if(when_Fp16Ops_l186) begin
                  _zz_fp_sum_l0_0 = _zz_when_Fp16Ops_l184;
                end else begin
                  if(when_Fp16Ops_l232) begin
                    _zz_fp_sum_l0_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304) begin
                      _zz_fp_sum_l0_0 = {{_zz_when_Fp16Ops_l224_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306) begin
                        _zz_fp_sum_l0_0 = {_zz_when_Fp16Ops_l224_3,15'h0};
                      end else begin
                        _zz_fp_sum_l0_0 = {{_zz_when_Fp16Ops_l224_3,_zz__zz_fp_sum_l0_0},_zz_fp_sum_l0_0_1};
                      end
                    end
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
      _zz_fp_sum_l0_0_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_0_1 = _zz_when_Fp16Ops_l298_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l304 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304));
  assign when_Fp16Ops_l306 = ($signed(_zz_when_Fp16Ops_l304) <= $signed(8'h0));
  assign when_Fp16Ops_l172 = (when_Fp16Ops_l178 && when_Fp16Ops_l180);
  assign when_Fp16Ops_l182 = (when_Fp16Ops_l184 && when_Fp16Ops_l186);
  assign fp_sum_l0_0 = _zz_fp_sum_l0_0;
  assign _zz_when_Fp16Ops_l184_1 = (((fp_products_2[14 : 10] == 5'h0) && (fp_products_2[9 : 0] != 10'h0)) ? {fp_products_2[15],15'h0} : fp_products_2);
  assign _zz_when_Fp16Ops_l186_1 = (((fp_products_3[14 : 10] == 5'h0) && (fp_products_3[9 : 0] != 10'h0)) ? {fp_products_3[15],15'h0} : fp_products_3);
  assign _zz_when_Fp16Ops_l173_2 = _zz_when_Fp16Ops_l184_1[15];
  assign _zz_when_Fp16Ops_l173_3 = _zz_when_Fp16Ops_l186_1[15];
  assign _zz_when_Fp16Ops_l213_4 = _zz_when_Fp16Ops_l184_1[14 : 10];
  assign _zz_when_Fp16Ops_l213_5 = _zz_when_Fp16Ops_l186_1[14 : 10];
  assign when_Fp16Ops_l184_1 = (_zz_when_Fp16Ops_l184_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_1 = (_zz_when_Fp16Ops_l186_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_1 = ((_zz_when_Fp16Ops_l184_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_1 = ((_zz_when_Fp16Ops_l186_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_1 = (((_zz_when_Fp16Ops_l184_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_1[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_1) begin
      _zz_fp_sum_l0_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_1) begin
        if(when_Fp16Ops_l173_1) begin
          _zz_fp_sum_l0_1 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l184_1;
        end
      end else begin
        if(when_Fp16Ops_l178_1) begin
          _zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l184_1;
        end else begin
          if(when_Fp16Ops_l180_1) begin
            _zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l186_1;
          end else begin
            if(when_Fp16Ops_l182_1) begin
              _zz_fp_sum_l0_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_1) begin
                _zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l186_1;
              end else begin
                if(when_Fp16Ops_l186_1) begin
                  _zz_fp_sum_l0_1 = _zz_when_Fp16Ops_l184_1;
                end else begin
                  if(when_Fp16Ops_l232_1) begin
                    _zz_fp_sum_l0_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_1) begin
                      _zz_fp_sum_l0_1 = {{_zz_when_Fp16Ops_l224_7,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_1) begin
                        _zz_fp_sum_l0_1 = {_zz_when_Fp16Ops_l224_7,15'h0};
                      end else begin
                        _zz_fp_sum_l0_1 = {{_zz_when_Fp16Ops_l224_7,_zz__zz_fp_sum_l0_1},_zz_fp_sum_l0_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_5 = {1'b1,_zz_when_Fp16Ops_l186_1[9 : 0]};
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
      _zz_fp_sum_l0_1_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_1_1 = _zz_when_Fp16Ops_l298_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_1 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_1));
  assign when_Fp16Ops_l306_1 = ($signed(_zz_when_Fp16Ops_l304_1) <= $signed(8'h0));
  assign when_Fp16Ops_l172_1 = (when_Fp16Ops_l178_1 && when_Fp16Ops_l180_1);
  assign when_Fp16Ops_l182_1 = (when_Fp16Ops_l184_1 && when_Fp16Ops_l186_1);
  assign fp_sum_l0_1 = _zz_fp_sum_l0_1;
  assign _zz_when_Fp16Ops_l184_2 = (((fp_products_4[14 : 10] == 5'h0) && (fp_products_4[9 : 0] != 10'h0)) ? {fp_products_4[15],15'h0} : fp_products_4);
  assign _zz_when_Fp16Ops_l186_2 = (((fp_products_5[14 : 10] == 5'h0) && (fp_products_5[9 : 0] != 10'h0)) ? {fp_products_5[15],15'h0} : fp_products_5);
  assign _zz_when_Fp16Ops_l173_4 = _zz_when_Fp16Ops_l184_2[15];
  assign _zz_when_Fp16Ops_l173_5 = _zz_when_Fp16Ops_l186_2[15];
  assign _zz_when_Fp16Ops_l213_8 = _zz_when_Fp16Ops_l184_2[14 : 10];
  assign _zz_when_Fp16Ops_l213_9 = _zz_when_Fp16Ops_l186_2[14 : 10];
  assign when_Fp16Ops_l184_2 = (_zz_when_Fp16Ops_l184_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_2 = (_zz_when_Fp16Ops_l186_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_2 = ((_zz_when_Fp16Ops_l184_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_2 = ((_zz_when_Fp16Ops_l186_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_2 = (((_zz_when_Fp16Ops_l184_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_2) begin
      _zz_fp_sum_l0_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_2) begin
        if(when_Fp16Ops_l173_2) begin
          _zz_fp_sum_l0_2 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l184_2;
        end
      end else begin
        if(when_Fp16Ops_l178_2) begin
          _zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l184_2;
        end else begin
          if(when_Fp16Ops_l180_2) begin
            _zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l186_2;
          end else begin
            if(when_Fp16Ops_l182_2) begin
              _zz_fp_sum_l0_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_2) begin
                _zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l186_2;
              end else begin
                if(when_Fp16Ops_l186_2) begin
                  _zz_fp_sum_l0_2 = _zz_when_Fp16Ops_l184_2;
                end else begin
                  if(when_Fp16Ops_l232_2) begin
                    _zz_fp_sum_l0_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_2) begin
                      _zz_fp_sum_l0_2 = {{_zz_when_Fp16Ops_l224_11,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_2) begin
                        _zz_fp_sum_l0_2 = {_zz_when_Fp16Ops_l224_11,15'h0};
                      end else begin
                        _zz_fp_sum_l0_2 = {{_zz_when_Fp16Ops_l224_11,_zz__zz_fp_sum_l0_2},_zz_fp_sum_l0_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_9 = {1'b1,_zz_when_Fp16Ops_l186_2[9 : 0]};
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
      _zz_fp_sum_l0_2_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_2_1 = _zz_when_Fp16Ops_l298_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_2 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_2));
  assign when_Fp16Ops_l306_2 = ($signed(_zz_when_Fp16Ops_l304_2) <= $signed(8'h0));
  assign when_Fp16Ops_l172_2 = (when_Fp16Ops_l178_2 && when_Fp16Ops_l180_2);
  assign when_Fp16Ops_l182_2 = (when_Fp16Ops_l184_2 && when_Fp16Ops_l186_2);
  assign fp_sum_l0_2 = _zz_fp_sum_l0_2;
  assign _zz_when_Fp16Ops_l184_3 = (((fp_products_6[14 : 10] == 5'h0) && (fp_products_6[9 : 0] != 10'h0)) ? {fp_products_6[15],15'h0} : fp_products_6);
  assign _zz_when_Fp16Ops_l186_3 = (((fp_products_7[14 : 10] == 5'h0) && (fp_products_7[9 : 0] != 10'h0)) ? {fp_products_7[15],15'h0} : fp_products_7);
  assign _zz_when_Fp16Ops_l173_6 = _zz_when_Fp16Ops_l184_3[15];
  assign _zz_when_Fp16Ops_l173_7 = _zz_when_Fp16Ops_l186_3[15];
  assign _zz_when_Fp16Ops_l213_12 = _zz_when_Fp16Ops_l184_3[14 : 10];
  assign _zz_when_Fp16Ops_l213_13 = _zz_when_Fp16Ops_l186_3[14 : 10];
  assign when_Fp16Ops_l184_3 = (_zz_when_Fp16Ops_l184_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_3 = (_zz_when_Fp16Ops_l186_3[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_3 = ((_zz_when_Fp16Ops_l184_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_3 = ((_zz_when_Fp16Ops_l186_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_3 = (((_zz_when_Fp16Ops_l184_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_3[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_3) begin
      _zz_fp_sum_l0_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_3) begin
        if(when_Fp16Ops_l173_3) begin
          _zz_fp_sum_l0_3 = 16'h7e00;
        end else begin
          _zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l184_3;
        end
      end else begin
        if(when_Fp16Ops_l178_3) begin
          _zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l184_3;
        end else begin
          if(when_Fp16Ops_l180_3) begin
            _zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l186_3;
          end else begin
            if(when_Fp16Ops_l182_3) begin
              _zz_fp_sum_l0_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_3) begin
                _zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l186_3;
              end else begin
                if(when_Fp16Ops_l186_3) begin
                  _zz_fp_sum_l0_3 = _zz_when_Fp16Ops_l184_3;
                end else begin
                  if(when_Fp16Ops_l232_3) begin
                    _zz_fp_sum_l0_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_3) begin
                      _zz_fp_sum_l0_3 = {{_zz_when_Fp16Ops_l224_15,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_3) begin
                        _zz_fp_sum_l0_3 = {_zz_when_Fp16Ops_l224_15,15'h0};
                      end else begin
                        _zz_fp_sum_l0_3 = {{_zz_when_Fp16Ops_l224_15,_zz__zz_fp_sum_l0_3},_zz_fp_sum_l0_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_13 = {1'b1,_zz_when_Fp16Ops_l186_3[9 : 0]};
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
      _zz_fp_sum_l0_3_1 = 10'h0;
    end else begin
      _zz_fp_sum_l0_3_1 = _zz_when_Fp16Ops_l298_7[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_3 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_3));
  assign when_Fp16Ops_l306_3 = ($signed(_zz_when_Fp16Ops_l304_3) <= $signed(8'h0));
  assign when_Fp16Ops_l172_3 = (when_Fp16Ops_l178_3 && when_Fp16Ops_l180_3);
  assign when_Fp16Ops_l182_3 = (when_Fp16Ops_l184_3 && when_Fp16Ops_l186_3);
  assign fp_sum_l0_3 = _zz_fp_sum_l0_3;
  assign _zz_when_Fp16Ops_l184_4 = (((fp_sum_l0_0[14 : 10] == 5'h0) && (fp_sum_l0_0[9 : 0] != 10'h0)) ? {fp_sum_l0_0[15],15'h0} : fp_sum_l0_0);
  assign _zz_when_Fp16Ops_l186_4 = (((fp_sum_l0_1[14 : 10] == 5'h0) && (fp_sum_l0_1[9 : 0] != 10'h0)) ? {fp_sum_l0_1[15],15'h0} : fp_sum_l0_1);
  assign _zz_when_Fp16Ops_l173_8 = _zz_when_Fp16Ops_l184_4[15];
  assign _zz_when_Fp16Ops_l173_9 = _zz_when_Fp16Ops_l186_4[15];
  assign _zz_when_Fp16Ops_l213_16 = _zz_when_Fp16Ops_l184_4[14 : 10];
  assign _zz_when_Fp16Ops_l213_17 = _zz_when_Fp16Ops_l186_4[14 : 10];
  assign when_Fp16Ops_l184_4 = (_zz_when_Fp16Ops_l184_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_4 = (_zz_when_Fp16Ops_l186_4[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_4 = ((_zz_when_Fp16Ops_l184_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_4 = ((_zz_when_Fp16Ops_l186_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_4[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_4 = (((_zz_when_Fp16Ops_l184_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_4[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_4) begin
      _zz_fp_sum_l1_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_4) begin
        if(when_Fp16Ops_l173_4) begin
          _zz_fp_sum_l1_0 = 16'h7e00;
        end else begin
          _zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l184_4;
        end
      end else begin
        if(when_Fp16Ops_l178_4) begin
          _zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l184_4;
        end else begin
          if(when_Fp16Ops_l180_4) begin
            _zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l186_4;
          end else begin
            if(when_Fp16Ops_l182_4) begin
              _zz_fp_sum_l1_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_4) begin
                _zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l186_4;
              end else begin
                if(when_Fp16Ops_l186_4) begin
                  _zz_fp_sum_l1_0 = _zz_when_Fp16Ops_l184_4;
                end else begin
                  if(when_Fp16Ops_l232_4) begin
                    _zz_fp_sum_l1_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_4) begin
                      _zz_fp_sum_l1_0 = {{_zz_when_Fp16Ops_l224_19,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_4) begin
                        _zz_fp_sum_l1_0 = {_zz_when_Fp16Ops_l224_19,15'h0};
                      end else begin
                        _zz_fp_sum_l1_0 = {{_zz_when_Fp16Ops_l224_19,_zz__zz_fp_sum_l1_0},_zz_fp_sum_l1_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_17 = {1'b1,_zz_when_Fp16Ops_l186_4[9 : 0]};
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
      _zz_fp_sum_l1_0_1 = 10'h0;
    end else begin
      _zz_fp_sum_l1_0_1 = _zz_when_Fp16Ops_l298_9[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_4 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_4));
  assign when_Fp16Ops_l306_4 = ($signed(_zz_when_Fp16Ops_l304_4) <= $signed(8'h0));
  assign when_Fp16Ops_l172_4 = (when_Fp16Ops_l178_4 && when_Fp16Ops_l180_4);
  assign when_Fp16Ops_l182_4 = (when_Fp16Ops_l184_4 && when_Fp16Ops_l186_4);
  assign fp_sum_l1_0 = _zz_fp_sum_l1_0;
  assign _zz_when_Fp16Ops_l184_5 = (((fp_sum_l0_2[14 : 10] == 5'h0) && (fp_sum_l0_2[9 : 0] != 10'h0)) ? {fp_sum_l0_2[15],15'h0} : fp_sum_l0_2);
  assign _zz_when_Fp16Ops_l186_5 = (((fp_sum_l0_3[14 : 10] == 5'h0) && (fp_sum_l0_3[9 : 0] != 10'h0)) ? {fp_sum_l0_3[15],15'h0} : fp_sum_l0_3);
  assign _zz_when_Fp16Ops_l173_10 = _zz_when_Fp16Ops_l184_5[15];
  assign _zz_when_Fp16Ops_l173_11 = _zz_when_Fp16Ops_l186_5[15];
  assign _zz_when_Fp16Ops_l213_20 = _zz_when_Fp16Ops_l184_5[14 : 10];
  assign _zz_when_Fp16Ops_l213_21 = _zz_when_Fp16Ops_l186_5[14 : 10];
  assign when_Fp16Ops_l184_5 = (_zz_when_Fp16Ops_l184_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_5 = (_zz_when_Fp16Ops_l186_5[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_5 = ((_zz_when_Fp16Ops_l184_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_5 = ((_zz_when_Fp16Ops_l186_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_5 = (((_zz_when_Fp16Ops_l184_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_5[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_5) begin
      _zz_fp_sum_l1_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_5) begin
        if(when_Fp16Ops_l173_5) begin
          _zz_fp_sum_l1_1 = 16'h7e00;
        end else begin
          _zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l184_5;
        end
      end else begin
        if(when_Fp16Ops_l178_5) begin
          _zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l184_5;
        end else begin
          if(when_Fp16Ops_l180_5) begin
            _zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l186_5;
          end else begin
            if(when_Fp16Ops_l182_5) begin
              _zz_fp_sum_l1_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_5) begin
                _zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l186_5;
              end else begin
                if(when_Fp16Ops_l186_5) begin
                  _zz_fp_sum_l1_1 = _zz_when_Fp16Ops_l184_5;
                end else begin
                  if(when_Fp16Ops_l232_5) begin
                    _zz_fp_sum_l1_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_5) begin
                      _zz_fp_sum_l1_1 = {{_zz_when_Fp16Ops_l224_23,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_5) begin
                        _zz_fp_sum_l1_1 = {_zz_when_Fp16Ops_l224_23,15'h0};
                      end else begin
                        _zz_fp_sum_l1_1 = {{_zz_when_Fp16Ops_l224_23,_zz__zz_fp_sum_l1_1},_zz_fp_sum_l1_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_21 = {1'b1,_zz_when_Fp16Ops_l186_5[9 : 0]};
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
      _zz_fp_sum_l1_1_1 = 10'h0;
    end else begin
      _zz_fp_sum_l1_1_1 = _zz_when_Fp16Ops_l298_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_5 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_5));
  assign when_Fp16Ops_l306_5 = ($signed(_zz_when_Fp16Ops_l304_5) <= $signed(8'h0));
  assign when_Fp16Ops_l172_5 = (when_Fp16Ops_l178_5 && when_Fp16Ops_l180_5);
  assign when_Fp16Ops_l182_5 = (when_Fp16Ops_l184_5 && when_Fp16Ops_l186_5);
  assign fp_sum_l1_1 = _zz_fp_sum_l1_1;
  assign _zz_fp_dot_result = (((fp_sum_l1_0[14 : 10] == 5'h0) && (fp_sum_l1_0[9 : 0] != 10'h0)) ? {fp_sum_l1_0[15],15'h0} : fp_sum_l1_0);
  assign _zz_fp_dot_result_1 = (((fp_sum_l1_1[14 : 10] == 5'h0) && (fp_sum_l1_1[9 : 0] != 10'h0)) ? {fp_sum_l1_1[15],15'h0} : fp_sum_l1_1);
  assign _zz_when_Fp16Ops_l173_12 = _zz_fp_dot_result[15];
  assign _zz_when_Fp16Ops_l173_13 = _zz_fp_dot_result_1[15];
  assign _zz_when_Fp16Ops_l213_24 = _zz_fp_dot_result[14 : 10];
  assign _zz_when_Fp16Ops_l213_25 = _zz_fp_dot_result_1[14 : 10];
  assign when_Fp16Ops_l184_6 = (_zz_fp_dot_result[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_6 = (_zz_fp_dot_result_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_6 = ((_zz_fp_dot_result[14 : 10] == 5'h1f) && (_zz_fp_dot_result[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_6 = ((_zz_fp_dot_result_1[14 : 10] == 5'h1f) && (_zz_fp_dot_result_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_6 = (((_zz_fp_dot_result[14 : 10] == 5'h1f) && (_zz_fp_dot_result[9 : 0] != 10'h0)) || ((_zz_fp_dot_result_1[14 : 10] == 5'h1f) && (_zz_fp_dot_result_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_6) begin
      fp_dot_result = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_6) begin
        if(when_Fp16Ops_l173_6) begin
          fp_dot_result = 16'h7e00;
        end else begin
          fp_dot_result = _zz_fp_dot_result;
        end
      end else begin
        if(when_Fp16Ops_l178_6) begin
          fp_dot_result = _zz_fp_dot_result;
        end else begin
          if(when_Fp16Ops_l180_6) begin
            fp_dot_result = _zz_fp_dot_result_1;
          end else begin
            if(when_Fp16Ops_l182_6) begin
              fp_dot_result = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_6) begin
                fp_dot_result = _zz_fp_dot_result_1;
              end else begin
                if(when_Fp16Ops_l186_6) begin
                  fp_dot_result = _zz_fp_dot_result;
                end else begin
                  if(when_Fp16Ops_l232_6) begin
                    fp_dot_result = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_6) begin
                      fp_dot_result = {{_zz_fp_dot_result_2,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_6) begin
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

  assign when_Fp16Ops_l173_6 = (_zz_when_Fp16Ops_l173_12 != _zz_when_Fp16Ops_l173_13);
  assign _zz_when_Fp16Ops_l224_24 = {1'b1,_zz_fp_dot_result[9 : 0]};
  assign _zz_when_Fp16Ops_l224_25 = {1'b1,_zz_fp_dot_result_1[9 : 0]};
  assign _zz_when_Fp16Ops_l224_26 = ((_zz_when_Fp16Ops_l213_24 < _zz_when_Fp16Ops_l213_25) || ((_zz_when_Fp16Ops_l213_25 == _zz_when_Fp16Ops_l213_24) && (_zz_when_Fp16Ops_l224_24 < _zz_when_Fp16Ops_l224_25)));
  assign _zz_fp_dot_result_2 = (_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l173_13 : _zz_when_Fp16Ops_l173_12);
  assign _zz_fp_dot_result_3 = (_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l213_25 : _zz_when_Fp16Ops_l213_24);
  assign _zz_when_Fp16Ops_l213_26 = (_zz_fp_dot_result_3 - (_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l213_24 : _zz_when_Fp16Ops_l213_25));
  assign _zz_when_Fp16Ops_l232_18 = {(_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l224_25 : _zz_when_Fp16Ops_l224_24),2'b00};
  assign when_Fp16Ops_l213_6 = (5'h0d <= _zz_when_Fp16Ops_l213_26);
  always @(*) begin
    if(when_Fp16Ops_l213_6) begin
      _zz_when_Fp16Ops_l232_19 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_19 = ({(_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l224_24 : _zz_when_Fp16Ops_l224_25),2'b00} >>> _zz_when_Fp16Ops_l213_26);
    end
  end

  assign when_Fp16Ops_l224_6 = (_zz_fp_dot_result_2 != (_zz_when_Fp16Ops_l224_26 ? _zz_when_Fp16Ops_l173_12 : _zz_when_Fp16Ops_l173_13));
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
  assign _zz_fp_dot_result_4 = ($signed(_zz__zz_fp_dot_result_4) + $signed(_zz__zz_fp_dot_result_4_6));
  always @(*) begin
    if(when_Fp16Ops_l298_6) begin
      _zz_fp_dot_result_5 = 10'h0;
    end else begin
      _zz_fp_dot_result_5 = _zz_when_Fp16Ops_l298_13[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_6 = ($signed(8'h1f) <= $signed(_zz_fp_dot_result_4));
  assign when_Fp16Ops_l306_6 = ($signed(_zz_fp_dot_result_4) <= $signed(8'h0));
  assign when_Fp16Ops_l172_6 = (when_Fp16Ops_l178_6 && when_Fp16Ops_l180_6);
  assign when_Fp16Ops_l182_6 = (when_Fp16Ops_l184_6 && when_Fp16Ops_l186_6);
  assign fp_row_idx = lat_weights[130 : 128];
  assign _zz_when_MacArrayV1_l201 = accum_int_0[31];
  assign _zz_when_MacArrayV1_l201_1 = (_zz_when_MacArrayV1_l201 ? _zz__zz_when_MacArrayV1_l201_1 : accum_int_0);
  assign when_MacArrayV1_l194 = ($signed(accum_int_0) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV1_l194) begin
      _zz_when_Fp16Ops_l76_32 = 16'h0;
    end else begin
      if(when_MacArrayV1_l257) begin
        _zz_when_Fp16Ops_l76_32 = {{_zz_when_MacArrayV1_l201,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV1_l259) begin
          _zz_when_Fp16Ops_l76_32 = {_zz_when_MacArrayV1_l201,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_32 = {{_zz_when_MacArrayV1_l201,_zz_when_MacArrayV1_l257[4 : 0]},_zz_when_Fp16Ops_l76_33};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArrayV1_l213 = 5'h0;
    if(when_MacArrayV1_l201) begin
      _zz_when_MacArrayV1_l213 = 5'h01;
    end
    if(when_MacArrayV1_l201_1) begin
      _zz_when_MacArrayV1_l213 = 5'h02;
    end
    if(when_MacArrayV1_l201_2) begin
      _zz_when_MacArrayV1_l213 = 5'h03;
    end
    if(when_MacArrayV1_l201_3) begin
      _zz_when_MacArrayV1_l213 = 5'h04;
    end
    if(when_MacArrayV1_l201_4) begin
      _zz_when_MacArrayV1_l213 = 5'h05;
    end
    if(when_MacArrayV1_l201_5) begin
      _zz_when_MacArrayV1_l213 = 5'h06;
    end
    if(when_MacArrayV1_l201_6) begin
      _zz_when_MacArrayV1_l213 = 5'h07;
    end
    if(when_MacArrayV1_l201_7) begin
      _zz_when_MacArrayV1_l213 = 5'h08;
    end
    if(when_MacArrayV1_l201_8) begin
      _zz_when_MacArrayV1_l213 = 5'h09;
    end
    if(when_MacArrayV1_l201_9) begin
      _zz_when_MacArrayV1_l213 = 5'h0a;
    end
    if(when_MacArrayV1_l201_10) begin
      _zz_when_MacArrayV1_l213 = 5'h0b;
    end
    if(when_MacArrayV1_l201_11) begin
      _zz_when_MacArrayV1_l213 = 5'h0c;
    end
    if(when_MacArrayV1_l201_12) begin
      _zz_when_MacArrayV1_l213 = 5'h0d;
    end
    if(when_MacArrayV1_l201_13) begin
      _zz_when_MacArrayV1_l213 = 5'h0e;
    end
    if(when_MacArrayV1_l201_14) begin
      _zz_when_MacArrayV1_l213 = 5'h0f;
    end
    if(when_MacArrayV1_l201_15) begin
      _zz_when_MacArrayV1_l213 = 5'h10;
    end
    if(when_MacArrayV1_l201_16) begin
      _zz_when_MacArrayV1_l213 = 5'h11;
    end
    if(when_MacArrayV1_l201_17) begin
      _zz_when_MacArrayV1_l213 = 5'h12;
    end
    if(when_MacArrayV1_l201_18) begin
      _zz_when_MacArrayV1_l213 = 5'h13;
    end
    if(when_MacArrayV1_l201_19) begin
      _zz_when_MacArrayV1_l213 = 5'h14;
    end
    if(when_MacArrayV1_l201_20) begin
      _zz_when_MacArrayV1_l213 = 5'h15;
    end
    if(when_MacArrayV1_l201_21) begin
      _zz_when_MacArrayV1_l213 = 5'h16;
    end
    if(when_MacArrayV1_l201_22) begin
      _zz_when_MacArrayV1_l213 = 5'h17;
    end
    if(when_MacArrayV1_l201_23) begin
      _zz_when_MacArrayV1_l213 = 5'h18;
    end
    if(when_MacArrayV1_l201_24) begin
      _zz_when_MacArrayV1_l213 = 5'h19;
    end
    if(when_MacArrayV1_l201_25) begin
      _zz_when_MacArrayV1_l213 = 5'h1a;
    end
    if(when_MacArrayV1_l201_26) begin
      _zz_when_MacArrayV1_l213 = 5'h1b;
    end
    if(when_MacArrayV1_l201_27) begin
      _zz_when_MacArrayV1_l213 = 5'h1c;
    end
    if(when_MacArrayV1_l201_28) begin
      _zz_when_MacArrayV1_l213 = 5'h1d;
    end
    if(when_MacArrayV1_l201_29) begin
      _zz_when_MacArrayV1_l213 = 5'h1e;
    end
    if(when_MacArrayV1_l201_30) begin
      _zz_when_MacArrayV1_l213 = 5'h1f;
    end
  end

  assign when_MacArrayV1_l201 = _zz_when_MacArrayV1_l201_1[1];
  assign when_MacArrayV1_l201_1 = _zz_when_MacArrayV1_l201_1[2];
  assign when_MacArrayV1_l201_2 = _zz_when_MacArrayV1_l201_1[3];
  assign when_MacArrayV1_l201_3 = _zz_when_MacArrayV1_l201_1[4];
  assign when_MacArrayV1_l201_4 = _zz_when_MacArrayV1_l201_1[5];
  assign when_MacArrayV1_l201_5 = _zz_when_MacArrayV1_l201_1[6];
  assign when_MacArrayV1_l201_6 = _zz_when_MacArrayV1_l201_1[7];
  assign when_MacArrayV1_l201_7 = _zz_when_MacArrayV1_l201_1[8];
  assign when_MacArrayV1_l201_8 = _zz_when_MacArrayV1_l201_1[9];
  assign when_MacArrayV1_l201_9 = _zz_when_MacArrayV1_l201_1[10];
  assign when_MacArrayV1_l201_10 = _zz_when_MacArrayV1_l201_1[11];
  assign when_MacArrayV1_l201_11 = _zz_when_MacArrayV1_l201_1[12];
  assign when_MacArrayV1_l201_12 = _zz_when_MacArrayV1_l201_1[13];
  assign when_MacArrayV1_l201_13 = _zz_when_MacArrayV1_l201_1[14];
  assign when_MacArrayV1_l201_14 = _zz_when_MacArrayV1_l201_1[15];
  assign when_MacArrayV1_l201_15 = _zz_when_MacArrayV1_l201_1[16];
  assign when_MacArrayV1_l201_16 = _zz_when_MacArrayV1_l201_1[17];
  assign when_MacArrayV1_l201_17 = _zz_when_MacArrayV1_l201_1[18];
  assign when_MacArrayV1_l201_18 = _zz_when_MacArrayV1_l201_1[19];
  assign when_MacArrayV1_l201_19 = _zz_when_MacArrayV1_l201_1[20];
  assign when_MacArrayV1_l201_20 = _zz_when_MacArrayV1_l201_1[21];
  assign when_MacArrayV1_l201_21 = _zz_when_MacArrayV1_l201_1[22];
  assign when_MacArrayV1_l201_22 = _zz_when_MacArrayV1_l201_1[23];
  assign when_MacArrayV1_l201_23 = _zz_when_MacArrayV1_l201_1[24];
  assign when_MacArrayV1_l201_24 = _zz_when_MacArrayV1_l201_1[25];
  assign when_MacArrayV1_l201_25 = _zz_when_MacArrayV1_l201_1[26];
  assign when_MacArrayV1_l201_26 = _zz_when_MacArrayV1_l201_1[27];
  assign when_MacArrayV1_l201_27 = _zz_when_MacArrayV1_l201_1[28];
  assign when_MacArrayV1_l201_28 = _zz_when_MacArrayV1_l201_1[29];
  assign when_MacArrayV1_l201_29 = _zz_when_MacArrayV1_l201_1[30];
  assign when_MacArrayV1_l201_30 = _zz_when_MacArrayV1_l201_1[31];
  always @(*) begin
    _zz_when_MacArrayV1_l251 = 10'h0;
    if(when_MacArrayV1_l213) begin
      _zz_when_MacArrayV1_l251 = 10'h0;
    end else begin
      if(when_MacArrayV1_l214) begin
        _zz_when_MacArrayV1_l251 = {_zz_when_MacArrayV1_l201_1[0],9'h0};
      end else begin
        if(when_MacArrayV1_l215) begin
          _zz_when_MacArrayV1_l251 = {_zz_when_MacArrayV1_l201_1[1 : 0],8'h0};
        end else begin
          if(when_MacArrayV1_l216) begin
            _zz_when_MacArrayV1_l251 = {_zz_when_MacArrayV1_l201_1[2 : 0],7'h0};
          end else begin
            if(when_MacArrayV1_l217) begin
              _zz_when_MacArrayV1_l251 = {_zz_when_MacArrayV1_l201_1[3 : 0],6'h0};
            end else begin
              if(when_MacArrayV1_l218) begin
                _zz_when_MacArrayV1_l251 = {_zz_when_MacArrayV1_l201_1[4 : 0],5'h0};
              end else begin
                if(when_MacArrayV1_l219) begin
                  _zz_when_MacArrayV1_l251 = {_zz_when_MacArrayV1_l201_1[5 : 0],4'b0000};
                end else begin
                  if(when_MacArrayV1_l220) begin
                    _zz_when_MacArrayV1_l251 = {_zz_when_MacArrayV1_l201_1[6 : 0],3'b000};
                  end else begin
                    if(when_MacArrayV1_l221) begin
                      _zz_when_MacArrayV1_l251 = {_zz_when_MacArrayV1_l201_1[7 : 0],2'b00};
                    end else begin
                      if(when_MacArrayV1_l222) begin
                        _zz_when_MacArrayV1_l251 = {_zz_when_MacArrayV1_l201_1[8 : 0],1'b0};
                      end else begin
                        if(when_MacArrayV1_l223) begin
                          _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[9 : 0];
                        end else begin
                          if(when_MacArrayV1_l224) begin
                            _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[10 : 1];
                          end else begin
                            if(when_MacArrayV1_l225) begin
                              _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[11 : 2];
                            end else begin
                              if(when_MacArrayV1_l226) begin
                                _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[12 : 3];
                              end else begin
                                if(when_MacArrayV1_l227) begin
                                  _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[13 : 4];
                                end else begin
                                  if(when_MacArrayV1_l228) begin
                                    _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[14 : 5];
                                  end else begin
                                    if(when_MacArrayV1_l229) begin
                                      _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[15 : 6];
                                    end else begin
                                      if(when_MacArrayV1_l230) begin
                                        _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[16 : 7];
                                      end else begin
                                        if(when_MacArrayV1_l231) begin
                                          _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[17 : 8];
                                        end else begin
                                          if(when_MacArrayV1_l232) begin
                                            _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[18 : 9];
                                          end else begin
                                            if(when_MacArrayV1_l233) begin
                                              _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[19 : 10];
                                            end else begin
                                              if(when_MacArrayV1_l234) begin
                                                _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[20 : 11];
                                              end else begin
                                                if(when_MacArrayV1_l235) begin
                                                  _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[21 : 12];
                                                end else begin
                                                  if(when_MacArrayV1_l236) begin
                                                    _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[22 : 13];
                                                  end else begin
                                                    if(when_MacArrayV1_l237) begin
                                                      _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[23 : 14];
                                                    end else begin
                                                      if(when_MacArrayV1_l238) begin
                                                        _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[24 : 15];
                                                      end else begin
                                                        if(when_MacArrayV1_l239) begin
                                                          _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[25 : 16];
                                                        end else begin
                                                          if(when_MacArrayV1_l240) begin
                                                            _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[26 : 17];
                                                          end else begin
                                                            if(when_MacArrayV1_l241) begin
                                                              _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[27 : 18];
                                                            end else begin
                                                              if(when_MacArrayV1_l242) begin
                                                                _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[28 : 19];
                                                              end else begin
                                                                if(when_MacArrayV1_l243) begin
                                                                  _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251 = _zz_when_MacArrayV1_l201_1[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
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
    _zz_when_MacArrayV1_l251_1 = 1'b0;
    if(when_MacArrayV1_l213) begin
      _zz_when_MacArrayV1_l251_1 = 1'b0;
    end else begin
      if(when_MacArrayV1_l214) begin
        _zz_when_MacArrayV1_l251_1 = 1'b0;
      end else begin
        if(when_MacArrayV1_l215) begin
          _zz_when_MacArrayV1_l251_1 = 1'b0;
        end else begin
          if(when_MacArrayV1_l216) begin
            _zz_when_MacArrayV1_l251_1 = 1'b0;
          end else begin
            if(when_MacArrayV1_l217) begin
              _zz_when_MacArrayV1_l251_1 = 1'b0;
            end else begin
              if(when_MacArrayV1_l218) begin
                _zz_when_MacArrayV1_l251_1 = 1'b0;
              end else begin
                if(when_MacArrayV1_l219) begin
                  _zz_when_MacArrayV1_l251_1 = 1'b0;
                end else begin
                  if(when_MacArrayV1_l220) begin
                    _zz_when_MacArrayV1_l251_1 = 1'b0;
                  end else begin
                    if(when_MacArrayV1_l221) begin
                      _zz_when_MacArrayV1_l251_1 = 1'b0;
                    end else begin
                      if(when_MacArrayV1_l222) begin
                        _zz_when_MacArrayV1_l251_1 = 1'b0;
                      end else begin
                        if(when_MacArrayV1_l223) begin
                          _zz_when_MacArrayV1_l251_1 = 1'b0;
                        end else begin
                          if(when_MacArrayV1_l224) begin
                            _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[0];
                          end else begin
                            if(when_MacArrayV1_l225) begin
                              _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[1];
                            end else begin
                              if(when_MacArrayV1_l226) begin
                                _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[2];
                              end else begin
                                if(when_MacArrayV1_l227) begin
                                  _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[3];
                                end else begin
                                  if(when_MacArrayV1_l228) begin
                                    _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[4];
                                  end else begin
                                    if(when_MacArrayV1_l229) begin
                                      _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[5];
                                    end else begin
                                      if(when_MacArrayV1_l230) begin
                                        _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[6];
                                      end else begin
                                        if(when_MacArrayV1_l231) begin
                                          _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[7];
                                        end else begin
                                          if(when_MacArrayV1_l232) begin
                                            _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[8];
                                          end else begin
                                            if(when_MacArrayV1_l233) begin
                                              _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[9];
                                            end else begin
                                              if(when_MacArrayV1_l234) begin
                                                _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[10];
                                              end else begin
                                                if(when_MacArrayV1_l235) begin
                                                  _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[11];
                                                end else begin
                                                  if(when_MacArrayV1_l236) begin
                                                    _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[12];
                                                  end else begin
                                                    if(when_MacArrayV1_l237) begin
                                                      _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[13];
                                                    end else begin
                                                      if(when_MacArrayV1_l238) begin
                                                        _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[14];
                                                      end else begin
                                                        if(when_MacArrayV1_l239) begin
                                                          _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[15];
                                                        end else begin
                                                          if(when_MacArrayV1_l240) begin
                                                            _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[16];
                                                          end else begin
                                                            if(when_MacArrayV1_l241) begin
                                                              _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[17];
                                                            end else begin
                                                              if(when_MacArrayV1_l242) begin
                                                                _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[18];
                                                              end else begin
                                                                if(when_MacArrayV1_l243) begin
                                                                  _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[19];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l201_1[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArrayV1_l213 = (_zz_when_MacArrayV1_l213 == 5'h0);
  assign when_MacArrayV1_l214 = (_zz_when_MacArrayV1_l213 == 5'h01);
  assign when_MacArrayV1_l215 = (_zz_when_MacArrayV1_l213 == 5'h02);
  assign when_MacArrayV1_l216 = (_zz_when_MacArrayV1_l213 == 5'h03);
  assign when_MacArrayV1_l217 = (_zz_when_MacArrayV1_l213 == 5'h04);
  assign when_MacArrayV1_l218 = (_zz_when_MacArrayV1_l213 == 5'h05);
  assign when_MacArrayV1_l219 = (_zz_when_MacArrayV1_l213 == 5'h06);
  assign when_MacArrayV1_l220 = (_zz_when_MacArrayV1_l213 == 5'h07);
  assign when_MacArrayV1_l221 = (_zz_when_MacArrayV1_l213 == 5'h08);
  assign when_MacArrayV1_l222 = (_zz_when_MacArrayV1_l213 == 5'h09);
  assign when_MacArrayV1_l223 = (_zz_when_MacArrayV1_l213 == 5'h0a);
  assign when_MacArrayV1_l224 = (_zz_when_MacArrayV1_l213 == 5'h0b);
  assign when_MacArrayV1_l225 = (_zz_when_MacArrayV1_l213 == 5'h0c);
  assign when_MacArrayV1_l226 = (_zz_when_MacArrayV1_l213 == 5'h0d);
  assign when_MacArrayV1_l227 = (_zz_when_MacArrayV1_l213 == 5'h0e);
  assign when_MacArrayV1_l228 = (_zz_when_MacArrayV1_l213 == 5'h0f);
  assign when_MacArrayV1_l229 = (_zz_when_MacArrayV1_l213 == 5'h10);
  assign when_MacArrayV1_l230 = (_zz_when_MacArrayV1_l213 == 5'h11);
  assign when_MacArrayV1_l231 = (_zz_when_MacArrayV1_l213 == 5'h12);
  assign when_MacArrayV1_l232 = (_zz_when_MacArrayV1_l213 == 5'h13);
  assign when_MacArrayV1_l233 = (_zz_when_MacArrayV1_l213 == 5'h14);
  assign when_MacArrayV1_l234 = (_zz_when_MacArrayV1_l213 == 5'h15);
  assign when_MacArrayV1_l235 = (_zz_when_MacArrayV1_l213 == 5'h16);
  assign when_MacArrayV1_l236 = (_zz_when_MacArrayV1_l213 == 5'h17);
  assign when_MacArrayV1_l237 = (_zz_when_MacArrayV1_l213 == 5'h18);
  assign when_MacArrayV1_l238 = (_zz_when_MacArrayV1_l213 == 5'h19);
  assign when_MacArrayV1_l239 = (_zz_when_MacArrayV1_l213 == 5'h1a);
  assign when_MacArrayV1_l240 = (_zz_when_MacArrayV1_l213 == 5'h1b);
  assign when_MacArrayV1_l241 = (_zz_when_MacArrayV1_l213 == 5'h1c);
  assign when_MacArrayV1_l242 = (_zz_when_MacArrayV1_l213 == 5'h1d);
  assign when_MacArrayV1_l243 = (_zz_when_MacArrayV1_l213 == 5'h1e);
  assign _zz_when_MacArrayV1_l251_2 = (_zz__zz_when_MacArrayV1_l251_2 + _zz__zz_when_MacArrayV1_l251_2_1);
  assign when_MacArrayV1_l251 = _zz_when_MacArrayV1_l251_2[10];
  assign _zz_when_MacArrayV1_l257 = (_zz__zz_when_MacArrayV1_l257 + _zz__zz_when_MacArrayV1_l257_2);
  always @(*) begin
    if(when_MacArrayV1_l251) begin
      _zz_when_Fp16Ops_l76_33 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_33 = _zz_when_MacArrayV1_l251_2[9 : 0];
    end
  end

  assign when_MacArrayV1_l257 = (7'h1f <= _zz_when_MacArrayV1_l257);
  assign when_MacArrayV1_l259 = (_zz_when_MacArrayV1_l257 == 7'h0);
  assign _zz_when_Fp16Ops_l76_34 = (((_zz_when_Fp16Ops_l76_32[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_32[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_32[15],15'h0} : _zz_when_Fp16Ops_l76_32);
  assign _zz_when_Fp16Ops_l76_35 = (((scale_regs_0[14 : 10] == 5'h0) && (scale_regs_0[9 : 0] != 10'h0)) ? {scale_regs_0[15],15'h0} : scale_regs_0);
  assign _zz_dequant_fp16_0_1 = (_zz_when_Fp16Ops_l76_34[15] ^ _zz_when_Fp16Ops_l76_35[15]);
  assign _zz_when_Fp16Ops_l78_32 = (_zz_when_Fp16Ops_l76_34[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_33 = (_zz_when_Fp16Ops_l76_35[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_34 = ((_zz_when_Fp16Ops_l76_34[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_34[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_35 = ((_zz_when_Fp16Ops_l76_35[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_35[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_8 = (((_zz_when_Fp16Ops_l76_34[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_34[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_35[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_35[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_8) begin
      _zz_dequant_fp16_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_8) begin
        _zz_dequant_fp16_0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_8) begin
          _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_8) begin
            _zz_dequant_fp16_0 = {_zz_dequant_fp16_0_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_8) begin
              _zz_dequant_fp16_0 = {{_zz_dequant_fp16_0_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_8) begin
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

  assign _zz_when_Fp16Ops_l108_8 = ({1'b1,_zz_when_Fp16Ops_l76_34[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_35[9 : 0]});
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
      _zz_dequant_fp16_0_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_0_2 = _zz_when_Fp16Ops_l121_26[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_8));
  assign when_Fp16Ops_l130_8 = ($signed(_zz_when_Fp16Ops_l128_8) <= $signed(8'h0));
  assign when_Fp16Ops_l78_8 = ((_zz_when_Fp16Ops_l78_34 && _zz_when_Fp16Ops_l78_33) || (_zz_when_Fp16Ops_l78_32 && _zz_when_Fp16Ops_l78_35));
  assign when_Fp16Ops_l80_8 = (_zz_when_Fp16Ops_l78_34 || _zz_when_Fp16Ops_l78_35);
  assign when_Fp16Ops_l82_8 = (_zz_when_Fp16Ops_l78_32 || _zz_when_Fp16Ops_l78_33);
  assign dequant_fp16_0 = _zz_dequant_fp16_0;
  assign _zz_when_MacArrayV1_l201_2 = accum_int_1[31];
  assign _zz_when_MacArrayV1_l201_3 = (_zz_when_MacArrayV1_l201_2 ? _zz__zz_when_MacArrayV1_l201_3 : accum_int_1);
  assign when_MacArrayV1_l194_1 = ($signed(accum_int_1) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV1_l194_1) begin
      _zz_when_Fp16Ops_l76_36 = 16'h0;
    end else begin
      if(when_MacArrayV1_l257_1) begin
        _zz_when_Fp16Ops_l76_36 = {{_zz_when_MacArrayV1_l201_2,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV1_l259_1) begin
          _zz_when_Fp16Ops_l76_36 = {_zz_when_MacArrayV1_l201_2,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_36 = {{_zz_when_MacArrayV1_l201_2,_zz_when_MacArrayV1_l257_1[4 : 0]},_zz_when_Fp16Ops_l76_37};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArrayV1_l213_1 = 5'h0;
    if(when_MacArrayV1_l201_31) begin
      _zz_when_MacArrayV1_l213_1 = 5'h01;
    end
    if(when_MacArrayV1_l201_32) begin
      _zz_when_MacArrayV1_l213_1 = 5'h02;
    end
    if(when_MacArrayV1_l201_33) begin
      _zz_when_MacArrayV1_l213_1 = 5'h03;
    end
    if(when_MacArrayV1_l201_34) begin
      _zz_when_MacArrayV1_l213_1 = 5'h04;
    end
    if(when_MacArrayV1_l201_35) begin
      _zz_when_MacArrayV1_l213_1 = 5'h05;
    end
    if(when_MacArrayV1_l201_36) begin
      _zz_when_MacArrayV1_l213_1 = 5'h06;
    end
    if(when_MacArrayV1_l201_37) begin
      _zz_when_MacArrayV1_l213_1 = 5'h07;
    end
    if(when_MacArrayV1_l201_38) begin
      _zz_when_MacArrayV1_l213_1 = 5'h08;
    end
    if(when_MacArrayV1_l201_39) begin
      _zz_when_MacArrayV1_l213_1 = 5'h09;
    end
    if(when_MacArrayV1_l201_40) begin
      _zz_when_MacArrayV1_l213_1 = 5'h0a;
    end
    if(when_MacArrayV1_l201_41) begin
      _zz_when_MacArrayV1_l213_1 = 5'h0b;
    end
    if(when_MacArrayV1_l201_42) begin
      _zz_when_MacArrayV1_l213_1 = 5'h0c;
    end
    if(when_MacArrayV1_l201_43) begin
      _zz_when_MacArrayV1_l213_1 = 5'h0d;
    end
    if(when_MacArrayV1_l201_44) begin
      _zz_when_MacArrayV1_l213_1 = 5'h0e;
    end
    if(when_MacArrayV1_l201_45) begin
      _zz_when_MacArrayV1_l213_1 = 5'h0f;
    end
    if(when_MacArrayV1_l201_46) begin
      _zz_when_MacArrayV1_l213_1 = 5'h10;
    end
    if(when_MacArrayV1_l201_47) begin
      _zz_when_MacArrayV1_l213_1 = 5'h11;
    end
    if(when_MacArrayV1_l201_48) begin
      _zz_when_MacArrayV1_l213_1 = 5'h12;
    end
    if(when_MacArrayV1_l201_49) begin
      _zz_when_MacArrayV1_l213_1 = 5'h13;
    end
    if(when_MacArrayV1_l201_50) begin
      _zz_when_MacArrayV1_l213_1 = 5'h14;
    end
    if(when_MacArrayV1_l201_51) begin
      _zz_when_MacArrayV1_l213_1 = 5'h15;
    end
    if(when_MacArrayV1_l201_52) begin
      _zz_when_MacArrayV1_l213_1 = 5'h16;
    end
    if(when_MacArrayV1_l201_53) begin
      _zz_when_MacArrayV1_l213_1 = 5'h17;
    end
    if(when_MacArrayV1_l201_54) begin
      _zz_when_MacArrayV1_l213_1 = 5'h18;
    end
    if(when_MacArrayV1_l201_55) begin
      _zz_when_MacArrayV1_l213_1 = 5'h19;
    end
    if(when_MacArrayV1_l201_56) begin
      _zz_when_MacArrayV1_l213_1 = 5'h1a;
    end
    if(when_MacArrayV1_l201_57) begin
      _zz_when_MacArrayV1_l213_1 = 5'h1b;
    end
    if(when_MacArrayV1_l201_58) begin
      _zz_when_MacArrayV1_l213_1 = 5'h1c;
    end
    if(when_MacArrayV1_l201_59) begin
      _zz_when_MacArrayV1_l213_1 = 5'h1d;
    end
    if(when_MacArrayV1_l201_60) begin
      _zz_when_MacArrayV1_l213_1 = 5'h1e;
    end
    if(when_MacArrayV1_l201_61) begin
      _zz_when_MacArrayV1_l213_1 = 5'h1f;
    end
  end

  assign when_MacArrayV1_l201_31 = _zz_when_MacArrayV1_l201_3[1];
  assign when_MacArrayV1_l201_32 = _zz_when_MacArrayV1_l201_3[2];
  assign when_MacArrayV1_l201_33 = _zz_when_MacArrayV1_l201_3[3];
  assign when_MacArrayV1_l201_34 = _zz_when_MacArrayV1_l201_3[4];
  assign when_MacArrayV1_l201_35 = _zz_when_MacArrayV1_l201_3[5];
  assign when_MacArrayV1_l201_36 = _zz_when_MacArrayV1_l201_3[6];
  assign when_MacArrayV1_l201_37 = _zz_when_MacArrayV1_l201_3[7];
  assign when_MacArrayV1_l201_38 = _zz_when_MacArrayV1_l201_3[8];
  assign when_MacArrayV1_l201_39 = _zz_when_MacArrayV1_l201_3[9];
  assign when_MacArrayV1_l201_40 = _zz_when_MacArrayV1_l201_3[10];
  assign when_MacArrayV1_l201_41 = _zz_when_MacArrayV1_l201_3[11];
  assign when_MacArrayV1_l201_42 = _zz_when_MacArrayV1_l201_3[12];
  assign when_MacArrayV1_l201_43 = _zz_when_MacArrayV1_l201_3[13];
  assign when_MacArrayV1_l201_44 = _zz_when_MacArrayV1_l201_3[14];
  assign when_MacArrayV1_l201_45 = _zz_when_MacArrayV1_l201_3[15];
  assign when_MacArrayV1_l201_46 = _zz_when_MacArrayV1_l201_3[16];
  assign when_MacArrayV1_l201_47 = _zz_when_MacArrayV1_l201_3[17];
  assign when_MacArrayV1_l201_48 = _zz_when_MacArrayV1_l201_3[18];
  assign when_MacArrayV1_l201_49 = _zz_when_MacArrayV1_l201_3[19];
  assign when_MacArrayV1_l201_50 = _zz_when_MacArrayV1_l201_3[20];
  assign when_MacArrayV1_l201_51 = _zz_when_MacArrayV1_l201_3[21];
  assign when_MacArrayV1_l201_52 = _zz_when_MacArrayV1_l201_3[22];
  assign when_MacArrayV1_l201_53 = _zz_when_MacArrayV1_l201_3[23];
  assign when_MacArrayV1_l201_54 = _zz_when_MacArrayV1_l201_3[24];
  assign when_MacArrayV1_l201_55 = _zz_when_MacArrayV1_l201_3[25];
  assign when_MacArrayV1_l201_56 = _zz_when_MacArrayV1_l201_3[26];
  assign when_MacArrayV1_l201_57 = _zz_when_MacArrayV1_l201_3[27];
  assign when_MacArrayV1_l201_58 = _zz_when_MacArrayV1_l201_3[28];
  assign when_MacArrayV1_l201_59 = _zz_when_MacArrayV1_l201_3[29];
  assign when_MacArrayV1_l201_60 = _zz_when_MacArrayV1_l201_3[30];
  assign when_MacArrayV1_l201_61 = _zz_when_MacArrayV1_l201_3[31];
  always @(*) begin
    _zz_when_MacArrayV1_l251_3 = 10'h0;
    if(when_MacArrayV1_l213_1) begin
      _zz_when_MacArrayV1_l251_3 = 10'h0;
    end else begin
      if(when_MacArrayV1_l214_1) begin
        _zz_when_MacArrayV1_l251_3 = {_zz_when_MacArrayV1_l201_3[0],9'h0};
      end else begin
        if(when_MacArrayV1_l215_1) begin
          _zz_when_MacArrayV1_l251_3 = {_zz_when_MacArrayV1_l201_3[1 : 0],8'h0};
        end else begin
          if(when_MacArrayV1_l216_1) begin
            _zz_when_MacArrayV1_l251_3 = {_zz_when_MacArrayV1_l201_3[2 : 0],7'h0};
          end else begin
            if(when_MacArrayV1_l217_1) begin
              _zz_when_MacArrayV1_l251_3 = {_zz_when_MacArrayV1_l201_3[3 : 0],6'h0};
            end else begin
              if(when_MacArrayV1_l218_1) begin
                _zz_when_MacArrayV1_l251_3 = {_zz_when_MacArrayV1_l201_3[4 : 0],5'h0};
              end else begin
                if(when_MacArrayV1_l219_1) begin
                  _zz_when_MacArrayV1_l251_3 = {_zz_when_MacArrayV1_l201_3[5 : 0],4'b0000};
                end else begin
                  if(when_MacArrayV1_l220_1) begin
                    _zz_when_MacArrayV1_l251_3 = {_zz_when_MacArrayV1_l201_3[6 : 0],3'b000};
                  end else begin
                    if(when_MacArrayV1_l221_1) begin
                      _zz_when_MacArrayV1_l251_3 = {_zz_when_MacArrayV1_l201_3[7 : 0],2'b00};
                    end else begin
                      if(when_MacArrayV1_l222_1) begin
                        _zz_when_MacArrayV1_l251_3 = {_zz_when_MacArrayV1_l201_3[8 : 0],1'b0};
                      end else begin
                        if(when_MacArrayV1_l223_1) begin
                          _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[9 : 0];
                        end else begin
                          if(when_MacArrayV1_l224_1) begin
                            _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[10 : 1];
                          end else begin
                            if(when_MacArrayV1_l225_1) begin
                              _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[11 : 2];
                            end else begin
                              if(when_MacArrayV1_l226_1) begin
                                _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[12 : 3];
                              end else begin
                                if(when_MacArrayV1_l227_1) begin
                                  _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[13 : 4];
                                end else begin
                                  if(when_MacArrayV1_l228_1) begin
                                    _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[14 : 5];
                                  end else begin
                                    if(when_MacArrayV1_l229_1) begin
                                      _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[15 : 6];
                                    end else begin
                                      if(when_MacArrayV1_l230_1) begin
                                        _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[16 : 7];
                                      end else begin
                                        if(when_MacArrayV1_l231_1) begin
                                          _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[17 : 8];
                                        end else begin
                                          if(when_MacArrayV1_l232_1) begin
                                            _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[18 : 9];
                                          end else begin
                                            if(when_MacArrayV1_l233_1) begin
                                              _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[19 : 10];
                                            end else begin
                                              if(when_MacArrayV1_l234_1) begin
                                                _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[20 : 11];
                                              end else begin
                                                if(when_MacArrayV1_l235_1) begin
                                                  _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[21 : 12];
                                                end else begin
                                                  if(when_MacArrayV1_l236_1) begin
                                                    _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[22 : 13];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_1) begin
                                                      _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[23 : 14];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_1) begin
                                                        _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[24 : 15];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_1) begin
                                                          _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[25 : 16];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_1) begin
                                                            _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[26 : 17];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_1) begin
                                                              _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[27 : 18];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_1) begin
                                                                _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[28 : 19];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_1) begin
                                                                  _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l201_3[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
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
    _zz_when_MacArrayV1_l251_4 = 1'b0;
    if(when_MacArrayV1_l213_1) begin
      _zz_when_MacArrayV1_l251_4 = 1'b0;
    end else begin
      if(when_MacArrayV1_l214_1) begin
        _zz_when_MacArrayV1_l251_4 = 1'b0;
      end else begin
        if(when_MacArrayV1_l215_1) begin
          _zz_when_MacArrayV1_l251_4 = 1'b0;
        end else begin
          if(when_MacArrayV1_l216_1) begin
            _zz_when_MacArrayV1_l251_4 = 1'b0;
          end else begin
            if(when_MacArrayV1_l217_1) begin
              _zz_when_MacArrayV1_l251_4 = 1'b0;
            end else begin
              if(when_MacArrayV1_l218_1) begin
                _zz_when_MacArrayV1_l251_4 = 1'b0;
              end else begin
                if(when_MacArrayV1_l219_1) begin
                  _zz_when_MacArrayV1_l251_4 = 1'b0;
                end else begin
                  if(when_MacArrayV1_l220_1) begin
                    _zz_when_MacArrayV1_l251_4 = 1'b0;
                  end else begin
                    if(when_MacArrayV1_l221_1) begin
                      _zz_when_MacArrayV1_l251_4 = 1'b0;
                    end else begin
                      if(when_MacArrayV1_l222_1) begin
                        _zz_when_MacArrayV1_l251_4 = 1'b0;
                      end else begin
                        if(when_MacArrayV1_l223_1) begin
                          _zz_when_MacArrayV1_l251_4 = 1'b0;
                        end else begin
                          if(when_MacArrayV1_l224_1) begin
                            _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[0];
                          end else begin
                            if(when_MacArrayV1_l225_1) begin
                              _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[1];
                            end else begin
                              if(when_MacArrayV1_l226_1) begin
                                _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[2];
                              end else begin
                                if(when_MacArrayV1_l227_1) begin
                                  _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[3];
                                end else begin
                                  if(when_MacArrayV1_l228_1) begin
                                    _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[4];
                                  end else begin
                                    if(when_MacArrayV1_l229_1) begin
                                      _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[5];
                                    end else begin
                                      if(when_MacArrayV1_l230_1) begin
                                        _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[6];
                                      end else begin
                                        if(when_MacArrayV1_l231_1) begin
                                          _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[7];
                                        end else begin
                                          if(when_MacArrayV1_l232_1) begin
                                            _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[8];
                                          end else begin
                                            if(when_MacArrayV1_l233_1) begin
                                              _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[9];
                                            end else begin
                                              if(when_MacArrayV1_l234_1) begin
                                                _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[10];
                                              end else begin
                                                if(when_MacArrayV1_l235_1) begin
                                                  _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[11];
                                                end else begin
                                                  if(when_MacArrayV1_l236_1) begin
                                                    _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[12];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_1) begin
                                                      _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[13];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_1) begin
                                                        _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[14];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_1) begin
                                                          _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[15];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_1) begin
                                                            _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[16];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_1) begin
                                                              _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[17];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_1) begin
                                                                _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[18];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_1) begin
                                                                  _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[19];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l201_3[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArrayV1_l213_1 = (_zz_when_MacArrayV1_l213_1 == 5'h0);
  assign when_MacArrayV1_l214_1 = (_zz_when_MacArrayV1_l213_1 == 5'h01);
  assign when_MacArrayV1_l215_1 = (_zz_when_MacArrayV1_l213_1 == 5'h02);
  assign when_MacArrayV1_l216_1 = (_zz_when_MacArrayV1_l213_1 == 5'h03);
  assign when_MacArrayV1_l217_1 = (_zz_when_MacArrayV1_l213_1 == 5'h04);
  assign when_MacArrayV1_l218_1 = (_zz_when_MacArrayV1_l213_1 == 5'h05);
  assign when_MacArrayV1_l219_1 = (_zz_when_MacArrayV1_l213_1 == 5'h06);
  assign when_MacArrayV1_l220_1 = (_zz_when_MacArrayV1_l213_1 == 5'h07);
  assign when_MacArrayV1_l221_1 = (_zz_when_MacArrayV1_l213_1 == 5'h08);
  assign when_MacArrayV1_l222_1 = (_zz_when_MacArrayV1_l213_1 == 5'h09);
  assign when_MacArrayV1_l223_1 = (_zz_when_MacArrayV1_l213_1 == 5'h0a);
  assign when_MacArrayV1_l224_1 = (_zz_when_MacArrayV1_l213_1 == 5'h0b);
  assign when_MacArrayV1_l225_1 = (_zz_when_MacArrayV1_l213_1 == 5'h0c);
  assign when_MacArrayV1_l226_1 = (_zz_when_MacArrayV1_l213_1 == 5'h0d);
  assign when_MacArrayV1_l227_1 = (_zz_when_MacArrayV1_l213_1 == 5'h0e);
  assign when_MacArrayV1_l228_1 = (_zz_when_MacArrayV1_l213_1 == 5'h0f);
  assign when_MacArrayV1_l229_1 = (_zz_when_MacArrayV1_l213_1 == 5'h10);
  assign when_MacArrayV1_l230_1 = (_zz_when_MacArrayV1_l213_1 == 5'h11);
  assign when_MacArrayV1_l231_1 = (_zz_when_MacArrayV1_l213_1 == 5'h12);
  assign when_MacArrayV1_l232_1 = (_zz_when_MacArrayV1_l213_1 == 5'h13);
  assign when_MacArrayV1_l233_1 = (_zz_when_MacArrayV1_l213_1 == 5'h14);
  assign when_MacArrayV1_l234_1 = (_zz_when_MacArrayV1_l213_1 == 5'h15);
  assign when_MacArrayV1_l235_1 = (_zz_when_MacArrayV1_l213_1 == 5'h16);
  assign when_MacArrayV1_l236_1 = (_zz_when_MacArrayV1_l213_1 == 5'h17);
  assign when_MacArrayV1_l237_1 = (_zz_when_MacArrayV1_l213_1 == 5'h18);
  assign when_MacArrayV1_l238_1 = (_zz_when_MacArrayV1_l213_1 == 5'h19);
  assign when_MacArrayV1_l239_1 = (_zz_when_MacArrayV1_l213_1 == 5'h1a);
  assign when_MacArrayV1_l240_1 = (_zz_when_MacArrayV1_l213_1 == 5'h1b);
  assign when_MacArrayV1_l241_1 = (_zz_when_MacArrayV1_l213_1 == 5'h1c);
  assign when_MacArrayV1_l242_1 = (_zz_when_MacArrayV1_l213_1 == 5'h1d);
  assign when_MacArrayV1_l243_1 = (_zz_when_MacArrayV1_l213_1 == 5'h1e);
  assign _zz_when_MacArrayV1_l251_5 = (_zz__zz_when_MacArrayV1_l251_5 + _zz__zz_when_MacArrayV1_l251_5_1);
  assign when_MacArrayV1_l251_1 = _zz_when_MacArrayV1_l251_5[10];
  assign _zz_when_MacArrayV1_l257_1 = (_zz__zz_when_MacArrayV1_l257_1_1 + _zz__zz_when_MacArrayV1_l257_1_3);
  always @(*) begin
    if(when_MacArrayV1_l251_1) begin
      _zz_when_Fp16Ops_l76_37 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_37 = _zz_when_MacArrayV1_l251_5[9 : 0];
    end
  end

  assign when_MacArrayV1_l257_1 = (7'h1f <= _zz_when_MacArrayV1_l257_1);
  assign when_MacArrayV1_l259_1 = (_zz_when_MacArrayV1_l257_1 == 7'h0);
  assign _zz_when_Fp16Ops_l76_38 = (((_zz_when_Fp16Ops_l76_36[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_36[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_36[15],15'h0} : _zz_when_Fp16Ops_l76_36);
  assign _zz_when_Fp16Ops_l76_39 = (((scale_regs_1[14 : 10] == 5'h0) && (scale_regs_1[9 : 0] != 10'h0)) ? {scale_regs_1[15],15'h0} : scale_regs_1);
  assign _zz_dequant_fp16_1_1 = (_zz_when_Fp16Ops_l76_38[15] ^ _zz_when_Fp16Ops_l76_39[15]);
  assign _zz_when_Fp16Ops_l78_36 = (_zz_when_Fp16Ops_l76_38[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_37 = (_zz_when_Fp16Ops_l76_39[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_38 = ((_zz_when_Fp16Ops_l76_38[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_38[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_39 = ((_zz_when_Fp16Ops_l76_39[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_39[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_9 = (((_zz_when_Fp16Ops_l76_38[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_38[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_39[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_39[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_9) begin
      _zz_dequant_fp16_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_9) begin
        _zz_dequant_fp16_1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_9) begin
          _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_9) begin
            _zz_dequant_fp16_1 = {_zz_dequant_fp16_1_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_9) begin
              _zz_dequant_fp16_1 = {{_zz_dequant_fp16_1_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_9) begin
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

  assign _zz_when_Fp16Ops_l108_9 = ({1'b1,_zz_when_Fp16Ops_l76_38[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_39[9 : 0]});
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
      _zz_dequant_fp16_1_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_1_2 = _zz_when_Fp16Ops_l121_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_9));
  assign when_Fp16Ops_l130_9 = ($signed(_zz_when_Fp16Ops_l128_9) <= $signed(8'h0));
  assign when_Fp16Ops_l78_9 = ((_zz_when_Fp16Ops_l78_38 && _zz_when_Fp16Ops_l78_37) || (_zz_when_Fp16Ops_l78_36 && _zz_when_Fp16Ops_l78_39));
  assign when_Fp16Ops_l80_9 = (_zz_when_Fp16Ops_l78_38 || _zz_when_Fp16Ops_l78_39);
  assign when_Fp16Ops_l82_9 = (_zz_when_Fp16Ops_l78_36 || _zz_when_Fp16Ops_l78_37);
  assign dequant_fp16_1 = _zz_dequant_fp16_1;
  assign _zz_when_MacArrayV1_l201_4 = accum_int_2[31];
  assign _zz_when_MacArrayV1_l201_5 = (_zz_when_MacArrayV1_l201_4 ? _zz__zz_when_MacArrayV1_l201_5 : accum_int_2);
  assign when_MacArrayV1_l194_2 = ($signed(accum_int_2) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV1_l194_2) begin
      _zz_when_Fp16Ops_l76_40 = 16'h0;
    end else begin
      if(when_MacArrayV1_l257_2) begin
        _zz_when_Fp16Ops_l76_40 = {{_zz_when_MacArrayV1_l201_4,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV1_l259_2) begin
          _zz_when_Fp16Ops_l76_40 = {_zz_when_MacArrayV1_l201_4,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_40 = {{_zz_when_MacArrayV1_l201_4,_zz_when_MacArrayV1_l257_2[4 : 0]},_zz_when_Fp16Ops_l76_41};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArrayV1_l213_2 = 5'h0;
    if(when_MacArrayV1_l201_62) begin
      _zz_when_MacArrayV1_l213_2 = 5'h01;
    end
    if(when_MacArrayV1_l201_63) begin
      _zz_when_MacArrayV1_l213_2 = 5'h02;
    end
    if(when_MacArrayV1_l201_64) begin
      _zz_when_MacArrayV1_l213_2 = 5'h03;
    end
    if(when_MacArrayV1_l201_65) begin
      _zz_when_MacArrayV1_l213_2 = 5'h04;
    end
    if(when_MacArrayV1_l201_66) begin
      _zz_when_MacArrayV1_l213_2 = 5'h05;
    end
    if(when_MacArrayV1_l201_67) begin
      _zz_when_MacArrayV1_l213_2 = 5'h06;
    end
    if(when_MacArrayV1_l201_68) begin
      _zz_when_MacArrayV1_l213_2 = 5'h07;
    end
    if(when_MacArrayV1_l201_69) begin
      _zz_when_MacArrayV1_l213_2 = 5'h08;
    end
    if(when_MacArrayV1_l201_70) begin
      _zz_when_MacArrayV1_l213_2 = 5'h09;
    end
    if(when_MacArrayV1_l201_71) begin
      _zz_when_MacArrayV1_l213_2 = 5'h0a;
    end
    if(when_MacArrayV1_l201_72) begin
      _zz_when_MacArrayV1_l213_2 = 5'h0b;
    end
    if(when_MacArrayV1_l201_73) begin
      _zz_when_MacArrayV1_l213_2 = 5'h0c;
    end
    if(when_MacArrayV1_l201_74) begin
      _zz_when_MacArrayV1_l213_2 = 5'h0d;
    end
    if(when_MacArrayV1_l201_75) begin
      _zz_when_MacArrayV1_l213_2 = 5'h0e;
    end
    if(when_MacArrayV1_l201_76) begin
      _zz_when_MacArrayV1_l213_2 = 5'h0f;
    end
    if(when_MacArrayV1_l201_77) begin
      _zz_when_MacArrayV1_l213_2 = 5'h10;
    end
    if(when_MacArrayV1_l201_78) begin
      _zz_when_MacArrayV1_l213_2 = 5'h11;
    end
    if(when_MacArrayV1_l201_79) begin
      _zz_when_MacArrayV1_l213_2 = 5'h12;
    end
    if(when_MacArrayV1_l201_80) begin
      _zz_when_MacArrayV1_l213_2 = 5'h13;
    end
    if(when_MacArrayV1_l201_81) begin
      _zz_when_MacArrayV1_l213_2 = 5'h14;
    end
    if(when_MacArrayV1_l201_82) begin
      _zz_when_MacArrayV1_l213_2 = 5'h15;
    end
    if(when_MacArrayV1_l201_83) begin
      _zz_when_MacArrayV1_l213_2 = 5'h16;
    end
    if(when_MacArrayV1_l201_84) begin
      _zz_when_MacArrayV1_l213_2 = 5'h17;
    end
    if(when_MacArrayV1_l201_85) begin
      _zz_when_MacArrayV1_l213_2 = 5'h18;
    end
    if(when_MacArrayV1_l201_86) begin
      _zz_when_MacArrayV1_l213_2 = 5'h19;
    end
    if(when_MacArrayV1_l201_87) begin
      _zz_when_MacArrayV1_l213_2 = 5'h1a;
    end
    if(when_MacArrayV1_l201_88) begin
      _zz_when_MacArrayV1_l213_2 = 5'h1b;
    end
    if(when_MacArrayV1_l201_89) begin
      _zz_when_MacArrayV1_l213_2 = 5'h1c;
    end
    if(when_MacArrayV1_l201_90) begin
      _zz_when_MacArrayV1_l213_2 = 5'h1d;
    end
    if(when_MacArrayV1_l201_91) begin
      _zz_when_MacArrayV1_l213_2 = 5'h1e;
    end
    if(when_MacArrayV1_l201_92) begin
      _zz_when_MacArrayV1_l213_2 = 5'h1f;
    end
  end

  assign when_MacArrayV1_l201_62 = _zz_when_MacArrayV1_l201_5[1];
  assign when_MacArrayV1_l201_63 = _zz_when_MacArrayV1_l201_5[2];
  assign when_MacArrayV1_l201_64 = _zz_when_MacArrayV1_l201_5[3];
  assign when_MacArrayV1_l201_65 = _zz_when_MacArrayV1_l201_5[4];
  assign when_MacArrayV1_l201_66 = _zz_when_MacArrayV1_l201_5[5];
  assign when_MacArrayV1_l201_67 = _zz_when_MacArrayV1_l201_5[6];
  assign when_MacArrayV1_l201_68 = _zz_when_MacArrayV1_l201_5[7];
  assign when_MacArrayV1_l201_69 = _zz_when_MacArrayV1_l201_5[8];
  assign when_MacArrayV1_l201_70 = _zz_when_MacArrayV1_l201_5[9];
  assign when_MacArrayV1_l201_71 = _zz_when_MacArrayV1_l201_5[10];
  assign when_MacArrayV1_l201_72 = _zz_when_MacArrayV1_l201_5[11];
  assign when_MacArrayV1_l201_73 = _zz_when_MacArrayV1_l201_5[12];
  assign when_MacArrayV1_l201_74 = _zz_when_MacArrayV1_l201_5[13];
  assign when_MacArrayV1_l201_75 = _zz_when_MacArrayV1_l201_5[14];
  assign when_MacArrayV1_l201_76 = _zz_when_MacArrayV1_l201_5[15];
  assign when_MacArrayV1_l201_77 = _zz_when_MacArrayV1_l201_5[16];
  assign when_MacArrayV1_l201_78 = _zz_when_MacArrayV1_l201_5[17];
  assign when_MacArrayV1_l201_79 = _zz_when_MacArrayV1_l201_5[18];
  assign when_MacArrayV1_l201_80 = _zz_when_MacArrayV1_l201_5[19];
  assign when_MacArrayV1_l201_81 = _zz_when_MacArrayV1_l201_5[20];
  assign when_MacArrayV1_l201_82 = _zz_when_MacArrayV1_l201_5[21];
  assign when_MacArrayV1_l201_83 = _zz_when_MacArrayV1_l201_5[22];
  assign when_MacArrayV1_l201_84 = _zz_when_MacArrayV1_l201_5[23];
  assign when_MacArrayV1_l201_85 = _zz_when_MacArrayV1_l201_5[24];
  assign when_MacArrayV1_l201_86 = _zz_when_MacArrayV1_l201_5[25];
  assign when_MacArrayV1_l201_87 = _zz_when_MacArrayV1_l201_5[26];
  assign when_MacArrayV1_l201_88 = _zz_when_MacArrayV1_l201_5[27];
  assign when_MacArrayV1_l201_89 = _zz_when_MacArrayV1_l201_5[28];
  assign when_MacArrayV1_l201_90 = _zz_when_MacArrayV1_l201_5[29];
  assign when_MacArrayV1_l201_91 = _zz_when_MacArrayV1_l201_5[30];
  assign when_MacArrayV1_l201_92 = _zz_when_MacArrayV1_l201_5[31];
  always @(*) begin
    _zz_when_MacArrayV1_l251_6 = 10'h0;
    if(when_MacArrayV1_l213_2) begin
      _zz_when_MacArrayV1_l251_6 = 10'h0;
    end else begin
      if(when_MacArrayV1_l214_2) begin
        _zz_when_MacArrayV1_l251_6 = {_zz_when_MacArrayV1_l201_5[0],9'h0};
      end else begin
        if(when_MacArrayV1_l215_2) begin
          _zz_when_MacArrayV1_l251_6 = {_zz_when_MacArrayV1_l201_5[1 : 0],8'h0};
        end else begin
          if(when_MacArrayV1_l216_2) begin
            _zz_when_MacArrayV1_l251_6 = {_zz_when_MacArrayV1_l201_5[2 : 0],7'h0};
          end else begin
            if(when_MacArrayV1_l217_2) begin
              _zz_when_MacArrayV1_l251_6 = {_zz_when_MacArrayV1_l201_5[3 : 0],6'h0};
            end else begin
              if(when_MacArrayV1_l218_2) begin
                _zz_when_MacArrayV1_l251_6 = {_zz_when_MacArrayV1_l201_5[4 : 0],5'h0};
              end else begin
                if(when_MacArrayV1_l219_2) begin
                  _zz_when_MacArrayV1_l251_6 = {_zz_when_MacArrayV1_l201_5[5 : 0],4'b0000};
                end else begin
                  if(when_MacArrayV1_l220_2) begin
                    _zz_when_MacArrayV1_l251_6 = {_zz_when_MacArrayV1_l201_5[6 : 0],3'b000};
                  end else begin
                    if(when_MacArrayV1_l221_2) begin
                      _zz_when_MacArrayV1_l251_6 = {_zz_when_MacArrayV1_l201_5[7 : 0],2'b00};
                    end else begin
                      if(when_MacArrayV1_l222_2) begin
                        _zz_when_MacArrayV1_l251_6 = {_zz_when_MacArrayV1_l201_5[8 : 0],1'b0};
                      end else begin
                        if(when_MacArrayV1_l223_2) begin
                          _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[9 : 0];
                        end else begin
                          if(when_MacArrayV1_l224_2) begin
                            _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[10 : 1];
                          end else begin
                            if(when_MacArrayV1_l225_2) begin
                              _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[11 : 2];
                            end else begin
                              if(when_MacArrayV1_l226_2) begin
                                _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[12 : 3];
                              end else begin
                                if(when_MacArrayV1_l227_2) begin
                                  _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[13 : 4];
                                end else begin
                                  if(when_MacArrayV1_l228_2) begin
                                    _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[14 : 5];
                                  end else begin
                                    if(when_MacArrayV1_l229_2) begin
                                      _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[15 : 6];
                                    end else begin
                                      if(when_MacArrayV1_l230_2) begin
                                        _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[16 : 7];
                                      end else begin
                                        if(when_MacArrayV1_l231_2) begin
                                          _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[17 : 8];
                                        end else begin
                                          if(when_MacArrayV1_l232_2) begin
                                            _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[18 : 9];
                                          end else begin
                                            if(when_MacArrayV1_l233_2) begin
                                              _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[19 : 10];
                                            end else begin
                                              if(when_MacArrayV1_l234_2) begin
                                                _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[20 : 11];
                                              end else begin
                                                if(when_MacArrayV1_l235_2) begin
                                                  _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[21 : 12];
                                                end else begin
                                                  if(when_MacArrayV1_l236_2) begin
                                                    _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[22 : 13];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_2) begin
                                                      _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[23 : 14];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_2) begin
                                                        _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[24 : 15];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_2) begin
                                                          _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[25 : 16];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_2) begin
                                                            _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[26 : 17];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_2) begin
                                                              _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[27 : 18];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_2) begin
                                                                _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[28 : 19];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_2) begin
                                                                  _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l201_5[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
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
    _zz_when_MacArrayV1_l251_7 = 1'b0;
    if(when_MacArrayV1_l213_2) begin
      _zz_when_MacArrayV1_l251_7 = 1'b0;
    end else begin
      if(when_MacArrayV1_l214_2) begin
        _zz_when_MacArrayV1_l251_7 = 1'b0;
      end else begin
        if(when_MacArrayV1_l215_2) begin
          _zz_when_MacArrayV1_l251_7 = 1'b0;
        end else begin
          if(when_MacArrayV1_l216_2) begin
            _zz_when_MacArrayV1_l251_7 = 1'b0;
          end else begin
            if(when_MacArrayV1_l217_2) begin
              _zz_when_MacArrayV1_l251_7 = 1'b0;
            end else begin
              if(when_MacArrayV1_l218_2) begin
                _zz_when_MacArrayV1_l251_7 = 1'b0;
              end else begin
                if(when_MacArrayV1_l219_2) begin
                  _zz_when_MacArrayV1_l251_7 = 1'b0;
                end else begin
                  if(when_MacArrayV1_l220_2) begin
                    _zz_when_MacArrayV1_l251_7 = 1'b0;
                  end else begin
                    if(when_MacArrayV1_l221_2) begin
                      _zz_when_MacArrayV1_l251_7 = 1'b0;
                    end else begin
                      if(when_MacArrayV1_l222_2) begin
                        _zz_when_MacArrayV1_l251_7 = 1'b0;
                      end else begin
                        if(when_MacArrayV1_l223_2) begin
                          _zz_when_MacArrayV1_l251_7 = 1'b0;
                        end else begin
                          if(when_MacArrayV1_l224_2) begin
                            _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[0];
                          end else begin
                            if(when_MacArrayV1_l225_2) begin
                              _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[1];
                            end else begin
                              if(when_MacArrayV1_l226_2) begin
                                _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[2];
                              end else begin
                                if(when_MacArrayV1_l227_2) begin
                                  _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[3];
                                end else begin
                                  if(when_MacArrayV1_l228_2) begin
                                    _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[4];
                                  end else begin
                                    if(when_MacArrayV1_l229_2) begin
                                      _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[5];
                                    end else begin
                                      if(when_MacArrayV1_l230_2) begin
                                        _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[6];
                                      end else begin
                                        if(when_MacArrayV1_l231_2) begin
                                          _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[7];
                                        end else begin
                                          if(when_MacArrayV1_l232_2) begin
                                            _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[8];
                                          end else begin
                                            if(when_MacArrayV1_l233_2) begin
                                              _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[9];
                                            end else begin
                                              if(when_MacArrayV1_l234_2) begin
                                                _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[10];
                                              end else begin
                                                if(when_MacArrayV1_l235_2) begin
                                                  _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[11];
                                                end else begin
                                                  if(when_MacArrayV1_l236_2) begin
                                                    _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[12];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_2) begin
                                                      _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[13];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_2) begin
                                                        _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[14];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_2) begin
                                                          _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[15];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_2) begin
                                                            _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[16];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_2) begin
                                                              _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[17];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_2) begin
                                                                _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[18];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_2) begin
                                                                  _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[19];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l201_5[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArrayV1_l213_2 = (_zz_when_MacArrayV1_l213_2 == 5'h0);
  assign when_MacArrayV1_l214_2 = (_zz_when_MacArrayV1_l213_2 == 5'h01);
  assign when_MacArrayV1_l215_2 = (_zz_when_MacArrayV1_l213_2 == 5'h02);
  assign when_MacArrayV1_l216_2 = (_zz_when_MacArrayV1_l213_2 == 5'h03);
  assign when_MacArrayV1_l217_2 = (_zz_when_MacArrayV1_l213_2 == 5'h04);
  assign when_MacArrayV1_l218_2 = (_zz_when_MacArrayV1_l213_2 == 5'h05);
  assign when_MacArrayV1_l219_2 = (_zz_when_MacArrayV1_l213_2 == 5'h06);
  assign when_MacArrayV1_l220_2 = (_zz_when_MacArrayV1_l213_2 == 5'h07);
  assign when_MacArrayV1_l221_2 = (_zz_when_MacArrayV1_l213_2 == 5'h08);
  assign when_MacArrayV1_l222_2 = (_zz_when_MacArrayV1_l213_2 == 5'h09);
  assign when_MacArrayV1_l223_2 = (_zz_when_MacArrayV1_l213_2 == 5'h0a);
  assign when_MacArrayV1_l224_2 = (_zz_when_MacArrayV1_l213_2 == 5'h0b);
  assign when_MacArrayV1_l225_2 = (_zz_when_MacArrayV1_l213_2 == 5'h0c);
  assign when_MacArrayV1_l226_2 = (_zz_when_MacArrayV1_l213_2 == 5'h0d);
  assign when_MacArrayV1_l227_2 = (_zz_when_MacArrayV1_l213_2 == 5'h0e);
  assign when_MacArrayV1_l228_2 = (_zz_when_MacArrayV1_l213_2 == 5'h0f);
  assign when_MacArrayV1_l229_2 = (_zz_when_MacArrayV1_l213_2 == 5'h10);
  assign when_MacArrayV1_l230_2 = (_zz_when_MacArrayV1_l213_2 == 5'h11);
  assign when_MacArrayV1_l231_2 = (_zz_when_MacArrayV1_l213_2 == 5'h12);
  assign when_MacArrayV1_l232_2 = (_zz_when_MacArrayV1_l213_2 == 5'h13);
  assign when_MacArrayV1_l233_2 = (_zz_when_MacArrayV1_l213_2 == 5'h14);
  assign when_MacArrayV1_l234_2 = (_zz_when_MacArrayV1_l213_2 == 5'h15);
  assign when_MacArrayV1_l235_2 = (_zz_when_MacArrayV1_l213_2 == 5'h16);
  assign when_MacArrayV1_l236_2 = (_zz_when_MacArrayV1_l213_2 == 5'h17);
  assign when_MacArrayV1_l237_2 = (_zz_when_MacArrayV1_l213_2 == 5'h18);
  assign when_MacArrayV1_l238_2 = (_zz_when_MacArrayV1_l213_2 == 5'h19);
  assign when_MacArrayV1_l239_2 = (_zz_when_MacArrayV1_l213_2 == 5'h1a);
  assign when_MacArrayV1_l240_2 = (_zz_when_MacArrayV1_l213_2 == 5'h1b);
  assign when_MacArrayV1_l241_2 = (_zz_when_MacArrayV1_l213_2 == 5'h1c);
  assign when_MacArrayV1_l242_2 = (_zz_when_MacArrayV1_l213_2 == 5'h1d);
  assign when_MacArrayV1_l243_2 = (_zz_when_MacArrayV1_l213_2 == 5'h1e);
  assign _zz_when_MacArrayV1_l251_8 = (_zz__zz_when_MacArrayV1_l251_8 + _zz__zz_when_MacArrayV1_l251_8_1);
  assign when_MacArrayV1_l251_2 = _zz_when_MacArrayV1_l251_8[10];
  assign _zz_when_MacArrayV1_l257_2 = (_zz__zz_when_MacArrayV1_l257_2_1 + _zz__zz_when_MacArrayV1_l257_2_3);
  always @(*) begin
    if(when_MacArrayV1_l251_2) begin
      _zz_when_Fp16Ops_l76_41 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_41 = _zz_when_MacArrayV1_l251_8[9 : 0];
    end
  end

  assign when_MacArrayV1_l257_2 = (7'h1f <= _zz_when_MacArrayV1_l257_2);
  assign when_MacArrayV1_l259_2 = (_zz_when_MacArrayV1_l257_2 == 7'h0);
  assign _zz_when_Fp16Ops_l76_42 = (((_zz_when_Fp16Ops_l76_40[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_40[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_40[15],15'h0} : _zz_when_Fp16Ops_l76_40);
  assign _zz_when_Fp16Ops_l76_43 = (((scale_regs_2[14 : 10] == 5'h0) && (scale_regs_2[9 : 0] != 10'h0)) ? {scale_regs_2[15],15'h0} : scale_regs_2);
  assign _zz_dequant_fp16_2_1 = (_zz_when_Fp16Ops_l76_42[15] ^ _zz_when_Fp16Ops_l76_43[15]);
  assign _zz_when_Fp16Ops_l78_40 = (_zz_when_Fp16Ops_l76_42[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_41 = (_zz_when_Fp16Ops_l76_43[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_42 = ((_zz_when_Fp16Ops_l76_42[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_42[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_43 = ((_zz_when_Fp16Ops_l76_43[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_43[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_10 = (((_zz_when_Fp16Ops_l76_42[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_42[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_43[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_43[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_10) begin
      _zz_dequant_fp16_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_10) begin
        _zz_dequant_fp16_2 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_10) begin
          _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_10) begin
            _zz_dequant_fp16_2 = {_zz_dequant_fp16_2_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_10) begin
              _zz_dequant_fp16_2 = {{_zz_dequant_fp16_2_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_10) begin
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

  assign _zz_when_Fp16Ops_l108_10 = ({1'b1,_zz_when_Fp16Ops_l76_42[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_43[9 : 0]});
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
      _zz_dequant_fp16_2_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_2_2 = _zz_when_Fp16Ops_l121_32[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_10));
  assign when_Fp16Ops_l130_10 = ($signed(_zz_when_Fp16Ops_l128_10) <= $signed(8'h0));
  assign when_Fp16Ops_l78_10 = ((_zz_when_Fp16Ops_l78_42 && _zz_when_Fp16Ops_l78_41) || (_zz_when_Fp16Ops_l78_40 && _zz_when_Fp16Ops_l78_43));
  assign when_Fp16Ops_l80_10 = (_zz_when_Fp16Ops_l78_42 || _zz_when_Fp16Ops_l78_43);
  assign when_Fp16Ops_l82_10 = (_zz_when_Fp16Ops_l78_40 || _zz_when_Fp16Ops_l78_41);
  assign dequant_fp16_2 = _zz_dequant_fp16_2;
  assign _zz_when_MacArrayV1_l201_6 = accum_int_3[31];
  assign _zz_when_MacArrayV1_l201_7 = (_zz_when_MacArrayV1_l201_6 ? _zz__zz_when_MacArrayV1_l201_7 : accum_int_3);
  assign when_MacArrayV1_l194_3 = ($signed(accum_int_3) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV1_l194_3) begin
      _zz_when_Fp16Ops_l76_44 = 16'h0;
    end else begin
      if(when_MacArrayV1_l257_3) begin
        _zz_when_Fp16Ops_l76_44 = {{_zz_when_MacArrayV1_l201_6,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV1_l259_3) begin
          _zz_when_Fp16Ops_l76_44 = {_zz_when_MacArrayV1_l201_6,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_44 = {{_zz_when_MacArrayV1_l201_6,_zz_when_MacArrayV1_l257_3[4 : 0]},_zz_when_Fp16Ops_l76_45};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArrayV1_l213_3 = 5'h0;
    if(when_MacArrayV1_l201_93) begin
      _zz_when_MacArrayV1_l213_3 = 5'h01;
    end
    if(when_MacArrayV1_l201_94) begin
      _zz_when_MacArrayV1_l213_3 = 5'h02;
    end
    if(when_MacArrayV1_l201_95) begin
      _zz_when_MacArrayV1_l213_3 = 5'h03;
    end
    if(when_MacArrayV1_l201_96) begin
      _zz_when_MacArrayV1_l213_3 = 5'h04;
    end
    if(when_MacArrayV1_l201_97) begin
      _zz_when_MacArrayV1_l213_3 = 5'h05;
    end
    if(when_MacArrayV1_l201_98) begin
      _zz_when_MacArrayV1_l213_3 = 5'h06;
    end
    if(when_MacArrayV1_l201_99) begin
      _zz_when_MacArrayV1_l213_3 = 5'h07;
    end
    if(when_MacArrayV1_l201_100) begin
      _zz_when_MacArrayV1_l213_3 = 5'h08;
    end
    if(when_MacArrayV1_l201_101) begin
      _zz_when_MacArrayV1_l213_3 = 5'h09;
    end
    if(when_MacArrayV1_l201_102) begin
      _zz_when_MacArrayV1_l213_3 = 5'h0a;
    end
    if(when_MacArrayV1_l201_103) begin
      _zz_when_MacArrayV1_l213_3 = 5'h0b;
    end
    if(when_MacArrayV1_l201_104) begin
      _zz_when_MacArrayV1_l213_3 = 5'h0c;
    end
    if(when_MacArrayV1_l201_105) begin
      _zz_when_MacArrayV1_l213_3 = 5'h0d;
    end
    if(when_MacArrayV1_l201_106) begin
      _zz_when_MacArrayV1_l213_3 = 5'h0e;
    end
    if(when_MacArrayV1_l201_107) begin
      _zz_when_MacArrayV1_l213_3 = 5'h0f;
    end
    if(when_MacArrayV1_l201_108) begin
      _zz_when_MacArrayV1_l213_3 = 5'h10;
    end
    if(when_MacArrayV1_l201_109) begin
      _zz_when_MacArrayV1_l213_3 = 5'h11;
    end
    if(when_MacArrayV1_l201_110) begin
      _zz_when_MacArrayV1_l213_3 = 5'h12;
    end
    if(when_MacArrayV1_l201_111) begin
      _zz_when_MacArrayV1_l213_3 = 5'h13;
    end
    if(when_MacArrayV1_l201_112) begin
      _zz_when_MacArrayV1_l213_3 = 5'h14;
    end
    if(when_MacArrayV1_l201_113) begin
      _zz_when_MacArrayV1_l213_3 = 5'h15;
    end
    if(when_MacArrayV1_l201_114) begin
      _zz_when_MacArrayV1_l213_3 = 5'h16;
    end
    if(when_MacArrayV1_l201_115) begin
      _zz_when_MacArrayV1_l213_3 = 5'h17;
    end
    if(when_MacArrayV1_l201_116) begin
      _zz_when_MacArrayV1_l213_3 = 5'h18;
    end
    if(when_MacArrayV1_l201_117) begin
      _zz_when_MacArrayV1_l213_3 = 5'h19;
    end
    if(when_MacArrayV1_l201_118) begin
      _zz_when_MacArrayV1_l213_3 = 5'h1a;
    end
    if(when_MacArrayV1_l201_119) begin
      _zz_when_MacArrayV1_l213_3 = 5'h1b;
    end
    if(when_MacArrayV1_l201_120) begin
      _zz_when_MacArrayV1_l213_3 = 5'h1c;
    end
    if(when_MacArrayV1_l201_121) begin
      _zz_when_MacArrayV1_l213_3 = 5'h1d;
    end
    if(when_MacArrayV1_l201_122) begin
      _zz_when_MacArrayV1_l213_3 = 5'h1e;
    end
    if(when_MacArrayV1_l201_123) begin
      _zz_when_MacArrayV1_l213_3 = 5'h1f;
    end
  end

  assign when_MacArrayV1_l201_93 = _zz_when_MacArrayV1_l201_7[1];
  assign when_MacArrayV1_l201_94 = _zz_when_MacArrayV1_l201_7[2];
  assign when_MacArrayV1_l201_95 = _zz_when_MacArrayV1_l201_7[3];
  assign when_MacArrayV1_l201_96 = _zz_when_MacArrayV1_l201_7[4];
  assign when_MacArrayV1_l201_97 = _zz_when_MacArrayV1_l201_7[5];
  assign when_MacArrayV1_l201_98 = _zz_when_MacArrayV1_l201_7[6];
  assign when_MacArrayV1_l201_99 = _zz_when_MacArrayV1_l201_7[7];
  assign when_MacArrayV1_l201_100 = _zz_when_MacArrayV1_l201_7[8];
  assign when_MacArrayV1_l201_101 = _zz_when_MacArrayV1_l201_7[9];
  assign when_MacArrayV1_l201_102 = _zz_when_MacArrayV1_l201_7[10];
  assign when_MacArrayV1_l201_103 = _zz_when_MacArrayV1_l201_7[11];
  assign when_MacArrayV1_l201_104 = _zz_when_MacArrayV1_l201_7[12];
  assign when_MacArrayV1_l201_105 = _zz_when_MacArrayV1_l201_7[13];
  assign when_MacArrayV1_l201_106 = _zz_when_MacArrayV1_l201_7[14];
  assign when_MacArrayV1_l201_107 = _zz_when_MacArrayV1_l201_7[15];
  assign when_MacArrayV1_l201_108 = _zz_when_MacArrayV1_l201_7[16];
  assign when_MacArrayV1_l201_109 = _zz_when_MacArrayV1_l201_7[17];
  assign when_MacArrayV1_l201_110 = _zz_when_MacArrayV1_l201_7[18];
  assign when_MacArrayV1_l201_111 = _zz_when_MacArrayV1_l201_7[19];
  assign when_MacArrayV1_l201_112 = _zz_when_MacArrayV1_l201_7[20];
  assign when_MacArrayV1_l201_113 = _zz_when_MacArrayV1_l201_7[21];
  assign when_MacArrayV1_l201_114 = _zz_when_MacArrayV1_l201_7[22];
  assign when_MacArrayV1_l201_115 = _zz_when_MacArrayV1_l201_7[23];
  assign when_MacArrayV1_l201_116 = _zz_when_MacArrayV1_l201_7[24];
  assign when_MacArrayV1_l201_117 = _zz_when_MacArrayV1_l201_7[25];
  assign when_MacArrayV1_l201_118 = _zz_when_MacArrayV1_l201_7[26];
  assign when_MacArrayV1_l201_119 = _zz_when_MacArrayV1_l201_7[27];
  assign when_MacArrayV1_l201_120 = _zz_when_MacArrayV1_l201_7[28];
  assign when_MacArrayV1_l201_121 = _zz_when_MacArrayV1_l201_7[29];
  assign when_MacArrayV1_l201_122 = _zz_when_MacArrayV1_l201_7[30];
  assign when_MacArrayV1_l201_123 = _zz_when_MacArrayV1_l201_7[31];
  always @(*) begin
    _zz_when_MacArrayV1_l251_9 = 10'h0;
    if(when_MacArrayV1_l213_3) begin
      _zz_when_MacArrayV1_l251_9 = 10'h0;
    end else begin
      if(when_MacArrayV1_l214_3) begin
        _zz_when_MacArrayV1_l251_9 = {_zz_when_MacArrayV1_l201_7[0],9'h0};
      end else begin
        if(when_MacArrayV1_l215_3) begin
          _zz_when_MacArrayV1_l251_9 = {_zz_when_MacArrayV1_l201_7[1 : 0],8'h0};
        end else begin
          if(when_MacArrayV1_l216_3) begin
            _zz_when_MacArrayV1_l251_9 = {_zz_when_MacArrayV1_l201_7[2 : 0],7'h0};
          end else begin
            if(when_MacArrayV1_l217_3) begin
              _zz_when_MacArrayV1_l251_9 = {_zz_when_MacArrayV1_l201_7[3 : 0],6'h0};
            end else begin
              if(when_MacArrayV1_l218_3) begin
                _zz_when_MacArrayV1_l251_9 = {_zz_when_MacArrayV1_l201_7[4 : 0],5'h0};
              end else begin
                if(when_MacArrayV1_l219_3) begin
                  _zz_when_MacArrayV1_l251_9 = {_zz_when_MacArrayV1_l201_7[5 : 0],4'b0000};
                end else begin
                  if(when_MacArrayV1_l220_3) begin
                    _zz_when_MacArrayV1_l251_9 = {_zz_when_MacArrayV1_l201_7[6 : 0],3'b000};
                  end else begin
                    if(when_MacArrayV1_l221_3) begin
                      _zz_when_MacArrayV1_l251_9 = {_zz_when_MacArrayV1_l201_7[7 : 0],2'b00};
                    end else begin
                      if(when_MacArrayV1_l222_3) begin
                        _zz_when_MacArrayV1_l251_9 = {_zz_when_MacArrayV1_l201_7[8 : 0],1'b0};
                      end else begin
                        if(when_MacArrayV1_l223_3) begin
                          _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[9 : 0];
                        end else begin
                          if(when_MacArrayV1_l224_3) begin
                            _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[10 : 1];
                          end else begin
                            if(when_MacArrayV1_l225_3) begin
                              _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[11 : 2];
                            end else begin
                              if(when_MacArrayV1_l226_3) begin
                                _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[12 : 3];
                              end else begin
                                if(when_MacArrayV1_l227_3) begin
                                  _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[13 : 4];
                                end else begin
                                  if(when_MacArrayV1_l228_3) begin
                                    _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[14 : 5];
                                  end else begin
                                    if(when_MacArrayV1_l229_3) begin
                                      _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[15 : 6];
                                    end else begin
                                      if(when_MacArrayV1_l230_3) begin
                                        _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[16 : 7];
                                      end else begin
                                        if(when_MacArrayV1_l231_3) begin
                                          _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[17 : 8];
                                        end else begin
                                          if(when_MacArrayV1_l232_3) begin
                                            _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[18 : 9];
                                          end else begin
                                            if(when_MacArrayV1_l233_3) begin
                                              _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[19 : 10];
                                            end else begin
                                              if(when_MacArrayV1_l234_3) begin
                                                _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[20 : 11];
                                              end else begin
                                                if(when_MacArrayV1_l235_3) begin
                                                  _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[21 : 12];
                                                end else begin
                                                  if(when_MacArrayV1_l236_3) begin
                                                    _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[22 : 13];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_3) begin
                                                      _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[23 : 14];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_3) begin
                                                        _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[24 : 15];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_3) begin
                                                          _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[25 : 16];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_3) begin
                                                            _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[26 : 17];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_3) begin
                                                              _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[27 : 18];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_3) begin
                                                                _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[28 : 19];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_3) begin
                                                                  _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_9 = _zz_when_MacArrayV1_l201_7[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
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
    _zz_when_MacArrayV1_l251_10 = 1'b0;
    if(when_MacArrayV1_l213_3) begin
      _zz_when_MacArrayV1_l251_10 = 1'b0;
    end else begin
      if(when_MacArrayV1_l214_3) begin
        _zz_when_MacArrayV1_l251_10 = 1'b0;
      end else begin
        if(when_MacArrayV1_l215_3) begin
          _zz_when_MacArrayV1_l251_10 = 1'b0;
        end else begin
          if(when_MacArrayV1_l216_3) begin
            _zz_when_MacArrayV1_l251_10 = 1'b0;
          end else begin
            if(when_MacArrayV1_l217_3) begin
              _zz_when_MacArrayV1_l251_10 = 1'b0;
            end else begin
              if(when_MacArrayV1_l218_3) begin
                _zz_when_MacArrayV1_l251_10 = 1'b0;
              end else begin
                if(when_MacArrayV1_l219_3) begin
                  _zz_when_MacArrayV1_l251_10 = 1'b0;
                end else begin
                  if(when_MacArrayV1_l220_3) begin
                    _zz_when_MacArrayV1_l251_10 = 1'b0;
                  end else begin
                    if(when_MacArrayV1_l221_3) begin
                      _zz_when_MacArrayV1_l251_10 = 1'b0;
                    end else begin
                      if(when_MacArrayV1_l222_3) begin
                        _zz_when_MacArrayV1_l251_10 = 1'b0;
                      end else begin
                        if(when_MacArrayV1_l223_3) begin
                          _zz_when_MacArrayV1_l251_10 = 1'b0;
                        end else begin
                          if(when_MacArrayV1_l224_3) begin
                            _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[0];
                          end else begin
                            if(when_MacArrayV1_l225_3) begin
                              _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[1];
                            end else begin
                              if(when_MacArrayV1_l226_3) begin
                                _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[2];
                              end else begin
                                if(when_MacArrayV1_l227_3) begin
                                  _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[3];
                                end else begin
                                  if(when_MacArrayV1_l228_3) begin
                                    _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[4];
                                  end else begin
                                    if(when_MacArrayV1_l229_3) begin
                                      _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[5];
                                    end else begin
                                      if(when_MacArrayV1_l230_3) begin
                                        _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[6];
                                      end else begin
                                        if(when_MacArrayV1_l231_3) begin
                                          _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[7];
                                        end else begin
                                          if(when_MacArrayV1_l232_3) begin
                                            _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[8];
                                          end else begin
                                            if(when_MacArrayV1_l233_3) begin
                                              _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[9];
                                            end else begin
                                              if(when_MacArrayV1_l234_3) begin
                                                _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[10];
                                              end else begin
                                                if(when_MacArrayV1_l235_3) begin
                                                  _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[11];
                                                end else begin
                                                  if(when_MacArrayV1_l236_3) begin
                                                    _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[12];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_3) begin
                                                      _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[13];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_3) begin
                                                        _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[14];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_3) begin
                                                          _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[15];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_3) begin
                                                            _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[16];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_3) begin
                                                              _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[17];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_3) begin
                                                                _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[18];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_3) begin
                                                                  _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[19];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_10 = _zz_when_MacArrayV1_l201_7[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArrayV1_l213_3 = (_zz_when_MacArrayV1_l213_3 == 5'h0);
  assign when_MacArrayV1_l214_3 = (_zz_when_MacArrayV1_l213_3 == 5'h01);
  assign when_MacArrayV1_l215_3 = (_zz_when_MacArrayV1_l213_3 == 5'h02);
  assign when_MacArrayV1_l216_3 = (_zz_when_MacArrayV1_l213_3 == 5'h03);
  assign when_MacArrayV1_l217_3 = (_zz_when_MacArrayV1_l213_3 == 5'h04);
  assign when_MacArrayV1_l218_3 = (_zz_when_MacArrayV1_l213_3 == 5'h05);
  assign when_MacArrayV1_l219_3 = (_zz_when_MacArrayV1_l213_3 == 5'h06);
  assign when_MacArrayV1_l220_3 = (_zz_when_MacArrayV1_l213_3 == 5'h07);
  assign when_MacArrayV1_l221_3 = (_zz_when_MacArrayV1_l213_3 == 5'h08);
  assign when_MacArrayV1_l222_3 = (_zz_when_MacArrayV1_l213_3 == 5'h09);
  assign when_MacArrayV1_l223_3 = (_zz_when_MacArrayV1_l213_3 == 5'h0a);
  assign when_MacArrayV1_l224_3 = (_zz_when_MacArrayV1_l213_3 == 5'h0b);
  assign when_MacArrayV1_l225_3 = (_zz_when_MacArrayV1_l213_3 == 5'h0c);
  assign when_MacArrayV1_l226_3 = (_zz_when_MacArrayV1_l213_3 == 5'h0d);
  assign when_MacArrayV1_l227_3 = (_zz_when_MacArrayV1_l213_3 == 5'h0e);
  assign when_MacArrayV1_l228_3 = (_zz_when_MacArrayV1_l213_3 == 5'h0f);
  assign when_MacArrayV1_l229_3 = (_zz_when_MacArrayV1_l213_3 == 5'h10);
  assign when_MacArrayV1_l230_3 = (_zz_when_MacArrayV1_l213_3 == 5'h11);
  assign when_MacArrayV1_l231_3 = (_zz_when_MacArrayV1_l213_3 == 5'h12);
  assign when_MacArrayV1_l232_3 = (_zz_when_MacArrayV1_l213_3 == 5'h13);
  assign when_MacArrayV1_l233_3 = (_zz_when_MacArrayV1_l213_3 == 5'h14);
  assign when_MacArrayV1_l234_3 = (_zz_when_MacArrayV1_l213_3 == 5'h15);
  assign when_MacArrayV1_l235_3 = (_zz_when_MacArrayV1_l213_3 == 5'h16);
  assign when_MacArrayV1_l236_3 = (_zz_when_MacArrayV1_l213_3 == 5'h17);
  assign when_MacArrayV1_l237_3 = (_zz_when_MacArrayV1_l213_3 == 5'h18);
  assign when_MacArrayV1_l238_3 = (_zz_when_MacArrayV1_l213_3 == 5'h19);
  assign when_MacArrayV1_l239_3 = (_zz_when_MacArrayV1_l213_3 == 5'h1a);
  assign when_MacArrayV1_l240_3 = (_zz_when_MacArrayV1_l213_3 == 5'h1b);
  assign when_MacArrayV1_l241_3 = (_zz_when_MacArrayV1_l213_3 == 5'h1c);
  assign when_MacArrayV1_l242_3 = (_zz_when_MacArrayV1_l213_3 == 5'h1d);
  assign when_MacArrayV1_l243_3 = (_zz_when_MacArrayV1_l213_3 == 5'h1e);
  assign _zz_when_MacArrayV1_l251_11 = (_zz__zz_when_MacArrayV1_l251_11 + _zz__zz_when_MacArrayV1_l251_11_1);
  assign when_MacArrayV1_l251_3 = _zz_when_MacArrayV1_l251_11[10];
  assign _zz_when_MacArrayV1_l257_3 = (_zz__zz_when_MacArrayV1_l257_3_1 + _zz__zz_when_MacArrayV1_l257_3_3);
  always @(*) begin
    if(when_MacArrayV1_l251_3) begin
      _zz_when_Fp16Ops_l76_45 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_45 = _zz_when_MacArrayV1_l251_11[9 : 0];
    end
  end

  assign when_MacArrayV1_l257_3 = (7'h1f <= _zz_when_MacArrayV1_l257_3);
  assign when_MacArrayV1_l259_3 = (_zz_when_MacArrayV1_l257_3 == 7'h0);
  assign _zz_when_Fp16Ops_l76_46 = (((_zz_when_Fp16Ops_l76_44[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_44[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_44[15],15'h0} : _zz_when_Fp16Ops_l76_44);
  assign _zz_when_Fp16Ops_l76_47 = (((scale_regs_3[14 : 10] == 5'h0) && (scale_regs_3[9 : 0] != 10'h0)) ? {scale_regs_3[15],15'h0} : scale_regs_3);
  assign _zz_dequant_fp16_3_1 = (_zz_when_Fp16Ops_l76_46[15] ^ _zz_when_Fp16Ops_l76_47[15]);
  assign _zz_when_Fp16Ops_l78_44 = (_zz_when_Fp16Ops_l76_46[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_45 = (_zz_when_Fp16Ops_l76_47[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_46 = ((_zz_when_Fp16Ops_l76_46[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_46[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_47 = ((_zz_when_Fp16Ops_l76_47[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_47[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_11 = (((_zz_when_Fp16Ops_l76_46[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_46[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_47[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_47[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_11) begin
      _zz_dequant_fp16_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_11) begin
        _zz_dequant_fp16_3 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_11) begin
          _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_11) begin
            _zz_dequant_fp16_3 = {_zz_dequant_fp16_3_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_11) begin
              _zz_dequant_fp16_3 = {{_zz_dequant_fp16_3_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_11) begin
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

  assign _zz_when_Fp16Ops_l108_11 = ({1'b1,_zz_when_Fp16Ops_l76_46[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_47[9 : 0]});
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
      _zz_dequant_fp16_3_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_3_2 = _zz_when_Fp16Ops_l121_35[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_11));
  assign when_Fp16Ops_l130_11 = ($signed(_zz_when_Fp16Ops_l128_11) <= $signed(8'h0));
  assign when_Fp16Ops_l78_11 = ((_zz_when_Fp16Ops_l78_46 && _zz_when_Fp16Ops_l78_45) || (_zz_when_Fp16Ops_l78_44 && _zz_when_Fp16Ops_l78_47));
  assign when_Fp16Ops_l80_11 = (_zz_when_Fp16Ops_l78_46 || _zz_when_Fp16Ops_l78_47);
  assign when_Fp16Ops_l82_11 = (_zz_when_Fp16Ops_l78_44 || _zz_when_Fp16Ops_l78_45);
  assign dequant_fp16_3 = _zz_dequant_fp16_3;
  assign _zz_when_MacArrayV1_l201_8 = accum_int_4[31];
  assign _zz_when_MacArrayV1_l201_9 = (_zz_when_MacArrayV1_l201_8 ? _zz__zz_when_MacArrayV1_l201_9 : accum_int_4);
  assign when_MacArrayV1_l194_4 = ($signed(accum_int_4) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV1_l194_4) begin
      _zz_when_Fp16Ops_l76_48 = 16'h0;
    end else begin
      if(when_MacArrayV1_l257_4) begin
        _zz_when_Fp16Ops_l76_48 = {{_zz_when_MacArrayV1_l201_8,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV1_l259_4) begin
          _zz_when_Fp16Ops_l76_48 = {_zz_when_MacArrayV1_l201_8,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_48 = {{_zz_when_MacArrayV1_l201_8,_zz_when_MacArrayV1_l257_4[4 : 0]},_zz_when_Fp16Ops_l76_49};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArrayV1_l213_4 = 5'h0;
    if(when_MacArrayV1_l201_124) begin
      _zz_when_MacArrayV1_l213_4 = 5'h01;
    end
    if(when_MacArrayV1_l201_125) begin
      _zz_when_MacArrayV1_l213_4 = 5'h02;
    end
    if(when_MacArrayV1_l201_126) begin
      _zz_when_MacArrayV1_l213_4 = 5'h03;
    end
    if(when_MacArrayV1_l201_127) begin
      _zz_when_MacArrayV1_l213_4 = 5'h04;
    end
    if(when_MacArrayV1_l201_128) begin
      _zz_when_MacArrayV1_l213_4 = 5'h05;
    end
    if(when_MacArrayV1_l201_129) begin
      _zz_when_MacArrayV1_l213_4 = 5'h06;
    end
    if(when_MacArrayV1_l201_130) begin
      _zz_when_MacArrayV1_l213_4 = 5'h07;
    end
    if(when_MacArrayV1_l201_131) begin
      _zz_when_MacArrayV1_l213_4 = 5'h08;
    end
    if(when_MacArrayV1_l201_132) begin
      _zz_when_MacArrayV1_l213_4 = 5'h09;
    end
    if(when_MacArrayV1_l201_133) begin
      _zz_when_MacArrayV1_l213_4 = 5'h0a;
    end
    if(when_MacArrayV1_l201_134) begin
      _zz_when_MacArrayV1_l213_4 = 5'h0b;
    end
    if(when_MacArrayV1_l201_135) begin
      _zz_when_MacArrayV1_l213_4 = 5'h0c;
    end
    if(when_MacArrayV1_l201_136) begin
      _zz_when_MacArrayV1_l213_4 = 5'h0d;
    end
    if(when_MacArrayV1_l201_137) begin
      _zz_when_MacArrayV1_l213_4 = 5'h0e;
    end
    if(when_MacArrayV1_l201_138) begin
      _zz_when_MacArrayV1_l213_4 = 5'h0f;
    end
    if(when_MacArrayV1_l201_139) begin
      _zz_when_MacArrayV1_l213_4 = 5'h10;
    end
    if(when_MacArrayV1_l201_140) begin
      _zz_when_MacArrayV1_l213_4 = 5'h11;
    end
    if(when_MacArrayV1_l201_141) begin
      _zz_when_MacArrayV1_l213_4 = 5'h12;
    end
    if(when_MacArrayV1_l201_142) begin
      _zz_when_MacArrayV1_l213_4 = 5'h13;
    end
    if(when_MacArrayV1_l201_143) begin
      _zz_when_MacArrayV1_l213_4 = 5'h14;
    end
    if(when_MacArrayV1_l201_144) begin
      _zz_when_MacArrayV1_l213_4 = 5'h15;
    end
    if(when_MacArrayV1_l201_145) begin
      _zz_when_MacArrayV1_l213_4 = 5'h16;
    end
    if(when_MacArrayV1_l201_146) begin
      _zz_when_MacArrayV1_l213_4 = 5'h17;
    end
    if(when_MacArrayV1_l201_147) begin
      _zz_when_MacArrayV1_l213_4 = 5'h18;
    end
    if(when_MacArrayV1_l201_148) begin
      _zz_when_MacArrayV1_l213_4 = 5'h19;
    end
    if(when_MacArrayV1_l201_149) begin
      _zz_when_MacArrayV1_l213_4 = 5'h1a;
    end
    if(when_MacArrayV1_l201_150) begin
      _zz_when_MacArrayV1_l213_4 = 5'h1b;
    end
    if(when_MacArrayV1_l201_151) begin
      _zz_when_MacArrayV1_l213_4 = 5'h1c;
    end
    if(when_MacArrayV1_l201_152) begin
      _zz_when_MacArrayV1_l213_4 = 5'h1d;
    end
    if(when_MacArrayV1_l201_153) begin
      _zz_when_MacArrayV1_l213_4 = 5'h1e;
    end
    if(when_MacArrayV1_l201_154) begin
      _zz_when_MacArrayV1_l213_4 = 5'h1f;
    end
  end

  assign when_MacArrayV1_l201_124 = _zz_when_MacArrayV1_l201_9[1];
  assign when_MacArrayV1_l201_125 = _zz_when_MacArrayV1_l201_9[2];
  assign when_MacArrayV1_l201_126 = _zz_when_MacArrayV1_l201_9[3];
  assign when_MacArrayV1_l201_127 = _zz_when_MacArrayV1_l201_9[4];
  assign when_MacArrayV1_l201_128 = _zz_when_MacArrayV1_l201_9[5];
  assign when_MacArrayV1_l201_129 = _zz_when_MacArrayV1_l201_9[6];
  assign when_MacArrayV1_l201_130 = _zz_when_MacArrayV1_l201_9[7];
  assign when_MacArrayV1_l201_131 = _zz_when_MacArrayV1_l201_9[8];
  assign when_MacArrayV1_l201_132 = _zz_when_MacArrayV1_l201_9[9];
  assign when_MacArrayV1_l201_133 = _zz_when_MacArrayV1_l201_9[10];
  assign when_MacArrayV1_l201_134 = _zz_when_MacArrayV1_l201_9[11];
  assign when_MacArrayV1_l201_135 = _zz_when_MacArrayV1_l201_9[12];
  assign when_MacArrayV1_l201_136 = _zz_when_MacArrayV1_l201_9[13];
  assign when_MacArrayV1_l201_137 = _zz_when_MacArrayV1_l201_9[14];
  assign when_MacArrayV1_l201_138 = _zz_when_MacArrayV1_l201_9[15];
  assign when_MacArrayV1_l201_139 = _zz_when_MacArrayV1_l201_9[16];
  assign when_MacArrayV1_l201_140 = _zz_when_MacArrayV1_l201_9[17];
  assign when_MacArrayV1_l201_141 = _zz_when_MacArrayV1_l201_9[18];
  assign when_MacArrayV1_l201_142 = _zz_when_MacArrayV1_l201_9[19];
  assign when_MacArrayV1_l201_143 = _zz_when_MacArrayV1_l201_9[20];
  assign when_MacArrayV1_l201_144 = _zz_when_MacArrayV1_l201_9[21];
  assign when_MacArrayV1_l201_145 = _zz_when_MacArrayV1_l201_9[22];
  assign when_MacArrayV1_l201_146 = _zz_when_MacArrayV1_l201_9[23];
  assign when_MacArrayV1_l201_147 = _zz_when_MacArrayV1_l201_9[24];
  assign when_MacArrayV1_l201_148 = _zz_when_MacArrayV1_l201_9[25];
  assign when_MacArrayV1_l201_149 = _zz_when_MacArrayV1_l201_9[26];
  assign when_MacArrayV1_l201_150 = _zz_when_MacArrayV1_l201_9[27];
  assign when_MacArrayV1_l201_151 = _zz_when_MacArrayV1_l201_9[28];
  assign when_MacArrayV1_l201_152 = _zz_when_MacArrayV1_l201_9[29];
  assign when_MacArrayV1_l201_153 = _zz_when_MacArrayV1_l201_9[30];
  assign when_MacArrayV1_l201_154 = _zz_when_MacArrayV1_l201_9[31];
  always @(*) begin
    _zz_when_MacArrayV1_l251_12 = 10'h0;
    if(when_MacArrayV1_l213_4) begin
      _zz_when_MacArrayV1_l251_12 = 10'h0;
    end else begin
      if(when_MacArrayV1_l214_4) begin
        _zz_when_MacArrayV1_l251_12 = {_zz_when_MacArrayV1_l201_9[0],9'h0};
      end else begin
        if(when_MacArrayV1_l215_4) begin
          _zz_when_MacArrayV1_l251_12 = {_zz_when_MacArrayV1_l201_9[1 : 0],8'h0};
        end else begin
          if(when_MacArrayV1_l216_4) begin
            _zz_when_MacArrayV1_l251_12 = {_zz_when_MacArrayV1_l201_9[2 : 0],7'h0};
          end else begin
            if(when_MacArrayV1_l217_4) begin
              _zz_when_MacArrayV1_l251_12 = {_zz_when_MacArrayV1_l201_9[3 : 0],6'h0};
            end else begin
              if(when_MacArrayV1_l218_4) begin
                _zz_when_MacArrayV1_l251_12 = {_zz_when_MacArrayV1_l201_9[4 : 0],5'h0};
              end else begin
                if(when_MacArrayV1_l219_4) begin
                  _zz_when_MacArrayV1_l251_12 = {_zz_when_MacArrayV1_l201_9[5 : 0],4'b0000};
                end else begin
                  if(when_MacArrayV1_l220_4) begin
                    _zz_when_MacArrayV1_l251_12 = {_zz_when_MacArrayV1_l201_9[6 : 0],3'b000};
                  end else begin
                    if(when_MacArrayV1_l221_4) begin
                      _zz_when_MacArrayV1_l251_12 = {_zz_when_MacArrayV1_l201_9[7 : 0],2'b00};
                    end else begin
                      if(when_MacArrayV1_l222_4) begin
                        _zz_when_MacArrayV1_l251_12 = {_zz_when_MacArrayV1_l201_9[8 : 0],1'b0};
                      end else begin
                        if(when_MacArrayV1_l223_4) begin
                          _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[9 : 0];
                        end else begin
                          if(when_MacArrayV1_l224_4) begin
                            _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[10 : 1];
                          end else begin
                            if(when_MacArrayV1_l225_4) begin
                              _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[11 : 2];
                            end else begin
                              if(when_MacArrayV1_l226_4) begin
                                _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[12 : 3];
                              end else begin
                                if(when_MacArrayV1_l227_4) begin
                                  _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[13 : 4];
                                end else begin
                                  if(when_MacArrayV1_l228_4) begin
                                    _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[14 : 5];
                                  end else begin
                                    if(when_MacArrayV1_l229_4) begin
                                      _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[15 : 6];
                                    end else begin
                                      if(when_MacArrayV1_l230_4) begin
                                        _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[16 : 7];
                                      end else begin
                                        if(when_MacArrayV1_l231_4) begin
                                          _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[17 : 8];
                                        end else begin
                                          if(when_MacArrayV1_l232_4) begin
                                            _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[18 : 9];
                                          end else begin
                                            if(when_MacArrayV1_l233_4) begin
                                              _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[19 : 10];
                                            end else begin
                                              if(when_MacArrayV1_l234_4) begin
                                                _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[20 : 11];
                                              end else begin
                                                if(when_MacArrayV1_l235_4) begin
                                                  _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[21 : 12];
                                                end else begin
                                                  if(when_MacArrayV1_l236_4) begin
                                                    _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[22 : 13];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_4) begin
                                                      _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[23 : 14];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_4) begin
                                                        _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[24 : 15];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_4) begin
                                                          _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[25 : 16];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_4) begin
                                                            _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[26 : 17];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_4) begin
                                                              _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[27 : 18];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_4) begin
                                                                _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[28 : 19];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_4) begin
                                                                  _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_12 = _zz_when_MacArrayV1_l201_9[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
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
    _zz_when_MacArrayV1_l251_13 = 1'b0;
    if(when_MacArrayV1_l213_4) begin
      _zz_when_MacArrayV1_l251_13 = 1'b0;
    end else begin
      if(when_MacArrayV1_l214_4) begin
        _zz_when_MacArrayV1_l251_13 = 1'b0;
      end else begin
        if(when_MacArrayV1_l215_4) begin
          _zz_when_MacArrayV1_l251_13 = 1'b0;
        end else begin
          if(when_MacArrayV1_l216_4) begin
            _zz_when_MacArrayV1_l251_13 = 1'b0;
          end else begin
            if(when_MacArrayV1_l217_4) begin
              _zz_when_MacArrayV1_l251_13 = 1'b0;
            end else begin
              if(when_MacArrayV1_l218_4) begin
                _zz_when_MacArrayV1_l251_13 = 1'b0;
              end else begin
                if(when_MacArrayV1_l219_4) begin
                  _zz_when_MacArrayV1_l251_13 = 1'b0;
                end else begin
                  if(when_MacArrayV1_l220_4) begin
                    _zz_when_MacArrayV1_l251_13 = 1'b0;
                  end else begin
                    if(when_MacArrayV1_l221_4) begin
                      _zz_when_MacArrayV1_l251_13 = 1'b0;
                    end else begin
                      if(when_MacArrayV1_l222_4) begin
                        _zz_when_MacArrayV1_l251_13 = 1'b0;
                      end else begin
                        if(when_MacArrayV1_l223_4) begin
                          _zz_when_MacArrayV1_l251_13 = 1'b0;
                        end else begin
                          if(when_MacArrayV1_l224_4) begin
                            _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[0];
                          end else begin
                            if(when_MacArrayV1_l225_4) begin
                              _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[1];
                            end else begin
                              if(when_MacArrayV1_l226_4) begin
                                _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[2];
                              end else begin
                                if(when_MacArrayV1_l227_4) begin
                                  _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[3];
                                end else begin
                                  if(when_MacArrayV1_l228_4) begin
                                    _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[4];
                                  end else begin
                                    if(when_MacArrayV1_l229_4) begin
                                      _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[5];
                                    end else begin
                                      if(when_MacArrayV1_l230_4) begin
                                        _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[6];
                                      end else begin
                                        if(when_MacArrayV1_l231_4) begin
                                          _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[7];
                                        end else begin
                                          if(when_MacArrayV1_l232_4) begin
                                            _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[8];
                                          end else begin
                                            if(when_MacArrayV1_l233_4) begin
                                              _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[9];
                                            end else begin
                                              if(when_MacArrayV1_l234_4) begin
                                                _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[10];
                                              end else begin
                                                if(when_MacArrayV1_l235_4) begin
                                                  _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[11];
                                                end else begin
                                                  if(when_MacArrayV1_l236_4) begin
                                                    _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[12];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_4) begin
                                                      _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[13];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_4) begin
                                                        _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[14];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_4) begin
                                                          _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[15];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_4) begin
                                                            _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[16];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_4) begin
                                                              _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[17];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_4) begin
                                                                _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[18];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_4) begin
                                                                  _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[19];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_13 = _zz_when_MacArrayV1_l201_9[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArrayV1_l213_4 = (_zz_when_MacArrayV1_l213_4 == 5'h0);
  assign when_MacArrayV1_l214_4 = (_zz_when_MacArrayV1_l213_4 == 5'h01);
  assign when_MacArrayV1_l215_4 = (_zz_when_MacArrayV1_l213_4 == 5'h02);
  assign when_MacArrayV1_l216_4 = (_zz_when_MacArrayV1_l213_4 == 5'h03);
  assign when_MacArrayV1_l217_4 = (_zz_when_MacArrayV1_l213_4 == 5'h04);
  assign when_MacArrayV1_l218_4 = (_zz_when_MacArrayV1_l213_4 == 5'h05);
  assign when_MacArrayV1_l219_4 = (_zz_when_MacArrayV1_l213_4 == 5'h06);
  assign when_MacArrayV1_l220_4 = (_zz_when_MacArrayV1_l213_4 == 5'h07);
  assign when_MacArrayV1_l221_4 = (_zz_when_MacArrayV1_l213_4 == 5'h08);
  assign when_MacArrayV1_l222_4 = (_zz_when_MacArrayV1_l213_4 == 5'h09);
  assign when_MacArrayV1_l223_4 = (_zz_when_MacArrayV1_l213_4 == 5'h0a);
  assign when_MacArrayV1_l224_4 = (_zz_when_MacArrayV1_l213_4 == 5'h0b);
  assign when_MacArrayV1_l225_4 = (_zz_when_MacArrayV1_l213_4 == 5'h0c);
  assign when_MacArrayV1_l226_4 = (_zz_when_MacArrayV1_l213_4 == 5'h0d);
  assign when_MacArrayV1_l227_4 = (_zz_when_MacArrayV1_l213_4 == 5'h0e);
  assign when_MacArrayV1_l228_4 = (_zz_when_MacArrayV1_l213_4 == 5'h0f);
  assign when_MacArrayV1_l229_4 = (_zz_when_MacArrayV1_l213_4 == 5'h10);
  assign when_MacArrayV1_l230_4 = (_zz_when_MacArrayV1_l213_4 == 5'h11);
  assign when_MacArrayV1_l231_4 = (_zz_when_MacArrayV1_l213_4 == 5'h12);
  assign when_MacArrayV1_l232_4 = (_zz_when_MacArrayV1_l213_4 == 5'h13);
  assign when_MacArrayV1_l233_4 = (_zz_when_MacArrayV1_l213_4 == 5'h14);
  assign when_MacArrayV1_l234_4 = (_zz_when_MacArrayV1_l213_4 == 5'h15);
  assign when_MacArrayV1_l235_4 = (_zz_when_MacArrayV1_l213_4 == 5'h16);
  assign when_MacArrayV1_l236_4 = (_zz_when_MacArrayV1_l213_4 == 5'h17);
  assign when_MacArrayV1_l237_4 = (_zz_when_MacArrayV1_l213_4 == 5'h18);
  assign when_MacArrayV1_l238_4 = (_zz_when_MacArrayV1_l213_4 == 5'h19);
  assign when_MacArrayV1_l239_4 = (_zz_when_MacArrayV1_l213_4 == 5'h1a);
  assign when_MacArrayV1_l240_4 = (_zz_when_MacArrayV1_l213_4 == 5'h1b);
  assign when_MacArrayV1_l241_4 = (_zz_when_MacArrayV1_l213_4 == 5'h1c);
  assign when_MacArrayV1_l242_4 = (_zz_when_MacArrayV1_l213_4 == 5'h1d);
  assign when_MacArrayV1_l243_4 = (_zz_when_MacArrayV1_l213_4 == 5'h1e);
  assign _zz_when_MacArrayV1_l251_14 = (_zz__zz_when_MacArrayV1_l251_14 + _zz__zz_when_MacArrayV1_l251_14_1);
  assign when_MacArrayV1_l251_4 = _zz_when_MacArrayV1_l251_14[10];
  assign _zz_when_MacArrayV1_l257_4 = (_zz__zz_when_MacArrayV1_l257_4 + _zz__zz_when_MacArrayV1_l257_4_2);
  always @(*) begin
    if(when_MacArrayV1_l251_4) begin
      _zz_when_Fp16Ops_l76_49 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_49 = _zz_when_MacArrayV1_l251_14[9 : 0];
    end
  end

  assign when_MacArrayV1_l257_4 = (7'h1f <= _zz_when_MacArrayV1_l257_4);
  assign when_MacArrayV1_l259_4 = (_zz_when_MacArrayV1_l257_4 == 7'h0);
  assign _zz_when_Fp16Ops_l76_50 = (((_zz_when_Fp16Ops_l76_48[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_48[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_48[15],15'h0} : _zz_when_Fp16Ops_l76_48);
  assign _zz_when_Fp16Ops_l76_51 = (((scale_regs_4[14 : 10] == 5'h0) && (scale_regs_4[9 : 0] != 10'h0)) ? {scale_regs_4[15],15'h0} : scale_regs_4);
  assign _zz_dequant_fp16_4_1 = (_zz_when_Fp16Ops_l76_50[15] ^ _zz_when_Fp16Ops_l76_51[15]);
  assign _zz_when_Fp16Ops_l78_48 = (_zz_when_Fp16Ops_l76_50[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_49 = (_zz_when_Fp16Ops_l76_51[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_50 = ((_zz_when_Fp16Ops_l76_50[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_50[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_51 = ((_zz_when_Fp16Ops_l76_51[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_51[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_12 = (((_zz_when_Fp16Ops_l76_50[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_50[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_51[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_51[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_12) begin
      _zz_dequant_fp16_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_12) begin
        _zz_dequant_fp16_4 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_12) begin
          _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_12) begin
            _zz_dequant_fp16_4 = {_zz_dequant_fp16_4_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_12) begin
              _zz_dequant_fp16_4 = {{_zz_dequant_fp16_4_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_12) begin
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

  assign _zz_when_Fp16Ops_l108_12 = ({1'b1,_zz_when_Fp16Ops_l76_50[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_51[9 : 0]});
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
      _zz_dequant_fp16_4_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_4_2 = _zz_when_Fp16Ops_l121_38[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_12));
  assign when_Fp16Ops_l130_12 = ($signed(_zz_when_Fp16Ops_l128_12) <= $signed(8'h0));
  assign when_Fp16Ops_l78_12 = ((_zz_when_Fp16Ops_l78_50 && _zz_when_Fp16Ops_l78_49) || (_zz_when_Fp16Ops_l78_48 && _zz_when_Fp16Ops_l78_51));
  assign when_Fp16Ops_l80_12 = (_zz_when_Fp16Ops_l78_50 || _zz_when_Fp16Ops_l78_51);
  assign when_Fp16Ops_l82_12 = (_zz_when_Fp16Ops_l78_48 || _zz_when_Fp16Ops_l78_49);
  assign dequant_fp16_4 = _zz_dequant_fp16_4;
  assign _zz_when_MacArrayV1_l201_10 = accum_int_5[31];
  assign _zz_when_MacArrayV1_l201_11 = (_zz_when_MacArrayV1_l201_10 ? _zz__zz_when_MacArrayV1_l201_11 : accum_int_5);
  assign when_MacArrayV1_l194_5 = ($signed(accum_int_5) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV1_l194_5) begin
      _zz_when_Fp16Ops_l76_52 = 16'h0;
    end else begin
      if(when_MacArrayV1_l257_5) begin
        _zz_when_Fp16Ops_l76_52 = {{_zz_when_MacArrayV1_l201_10,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV1_l259_5) begin
          _zz_when_Fp16Ops_l76_52 = {_zz_when_MacArrayV1_l201_10,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_52 = {{_zz_when_MacArrayV1_l201_10,_zz_when_MacArrayV1_l257_5[4 : 0]},_zz_when_Fp16Ops_l76_53};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArrayV1_l213_5 = 5'h0;
    if(when_MacArrayV1_l201_155) begin
      _zz_when_MacArrayV1_l213_5 = 5'h01;
    end
    if(when_MacArrayV1_l201_156) begin
      _zz_when_MacArrayV1_l213_5 = 5'h02;
    end
    if(when_MacArrayV1_l201_157) begin
      _zz_when_MacArrayV1_l213_5 = 5'h03;
    end
    if(when_MacArrayV1_l201_158) begin
      _zz_when_MacArrayV1_l213_5 = 5'h04;
    end
    if(when_MacArrayV1_l201_159) begin
      _zz_when_MacArrayV1_l213_5 = 5'h05;
    end
    if(when_MacArrayV1_l201_160) begin
      _zz_when_MacArrayV1_l213_5 = 5'h06;
    end
    if(when_MacArrayV1_l201_161) begin
      _zz_when_MacArrayV1_l213_5 = 5'h07;
    end
    if(when_MacArrayV1_l201_162) begin
      _zz_when_MacArrayV1_l213_5 = 5'h08;
    end
    if(when_MacArrayV1_l201_163) begin
      _zz_when_MacArrayV1_l213_5 = 5'h09;
    end
    if(when_MacArrayV1_l201_164) begin
      _zz_when_MacArrayV1_l213_5 = 5'h0a;
    end
    if(when_MacArrayV1_l201_165) begin
      _zz_when_MacArrayV1_l213_5 = 5'h0b;
    end
    if(when_MacArrayV1_l201_166) begin
      _zz_when_MacArrayV1_l213_5 = 5'h0c;
    end
    if(when_MacArrayV1_l201_167) begin
      _zz_when_MacArrayV1_l213_5 = 5'h0d;
    end
    if(when_MacArrayV1_l201_168) begin
      _zz_when_MacArrayV1_l213_5 = 5'h0e;
    end
    if(when_MacArrayV1_l201_169) begin
      _zz_when_MacArrayV1_l213_5 = 5'h0f;
    end
    if(when_MacArrayV1_l201_170) begin
      _zz_when_MacArrayV1_l213_5 = 5'h10;
    end
    if(when_MacArrayV1_l201_171) begin
      _zz_when_MacArrayV1_l213_5 = 5'h11;
    end
    if(when_MacArrayV1_l201_172) begin
      _zz_when_MacArrayV1_l213_5 = 5'h12;
    end
    if(when_MacArrayV1_l201_173) begin
      _zz_when_MacArrayV1_l213_5 = 5'h13;
    end
    if(when_MacArrayV1_l201_174) begin
      _zz_when_MacArrayV1_l213_5 = 5'h14;
    end
    if(when_MacArrayV1_l201_175) begin
      _zz_when_MacArrayV1_l213_5 = 5'h15;
    end
    if(when_MacArrayV1_l201_176) begin
      _zz_when_MacArrayV1_l213_5 = 5'h16;
    end
    if(when_MacArrayV1_l201_177) begin
      _zz_when_MacArrayV1_l213_5 = 5'h17;
    end
    if(when_MacArrayV1_l201_178) begin
      _zz_when_MacArrayV1_l213_5 = 5'h18;
    end
    if(when_MacArrayV1_l201_179) begin
      _zz_when_MacArrayV1_l213_5 = 5'h19;
    end
    if(when_MacArrayV1_l201_180) begin
      _zz_when_MacArrayV1_l213_5 = 5'h1a;
    end
    if(when_MacArrayV1_l201_181) begin
      _zz_when_MacArrayV1_l213_5 = 5'h1b;
    end
    if(when_MacArrayV1_l201_182) begin
      _zz_when_MacArrayV1_l213_5 = 5'h1c;
    end
    if(when_MacArrayV1_l201_183) begin
      _zz_when_MacArrayV1_l213_5 = 5'h1d;
    end
    if(when_MacArrayV1_l201_184) begin
      _zz_when_MacArrayV1_l213_5 = 5'h1e;
    end
    if(when_MacArrayV1_l201_185) begin
      _zz_when_MacArrayV1_l213_5 = 5'h1f;
    end
  end

  assign when_MacArrayV1_l201_155 = _zz_when_MacArrayV1_l201_11[1];
  assign when_MacArrayV1_l201_156 = _zz_when_MacArrayV1_l201_11[2];
  assign when_MacArrayV1_l201_157 = _zz_when_MacArrayV1_l201_11[3];
  assign when_MacArrayV1_l201_158 = _zz_when_MacArrayV1_l201_11[4];
  assign when_MacArrayV1_l201_159 = _zz_when_MacArrayV1_l201_11[5];
  assign when_MacArrayV1_l201_160 = _zz_when_MacArrayV1_l201_11[6];
  assign when_MacArrayV1_l201_161 = _zz_when_MacArrayV1_l201_11[7];
  assign when_MacArrayV1_l201_162 = _zz_when_MacArrayV1_l201_11[8];
  assign when_MacArrayV1_l201_163 = _zz_when_MacArrayV1_l201_11[9];
  assign when_MacArrayV1_l201_164 = _zz_when_MacArrayV1_l201_11[10];
  assign when_MacArrayV1_l201_165 = _zz_when_MacArrayV1_l201_11[11];
  assign when_MacArrayV1_l201_166 = _zz_when_MacArrayV1_l201_11[12];
  assign when_MacArrayV1_l201_167 = _zz_when_MacArrayV1_l201_11[13];
  assign when_MacArrayV1_l201_168 = _zz_when_MacArrayV1_l201_11[14];
  assign when_MacArrayV1_l201_169 = _zz_when_MacArrayV1_l201_11[15];
  assign when_MacArrayV1_l201_170 = _zz_when_MacArrayV1_l201_11[16];
  assign when_MacArrayV1_l201_171 = _zz_when_MacArrayV1_l201_11[17];
  assign when_MacArrayV1_l201_172 = _zz_when_MacArrayV1_l201_11[18];
  assign when_MacArrayV1_l201_173 = _zz_when_MacArrayV1_l201_11[19];
  assign when_MacArrayV1_l201_174 = _zz_when_MacArrayV1_l201_11[20];
  assign when_MacArrayV1_l201_175 = _zz_when_MacArrayV1_l201_11[21];
  assign when_MacArrayV1_l201_176 = _zz_when_MacArrayV1_l201_11[22];
  assign when_MacArrayV1_l201_177 = _zz_when_MacArrayV1_l201_11[23];
  assign when_MacArrayV1_l201_178 = _zz_when_MacArrayV1_l201_11[24];
  assign when_MacArrayV1_l201_179 = _zz_when_MacArrayV1_l201_11[25];
  assign when_MacArrayV1_l201_180 = _zz_when_MacArrayV1_l201_11[26];
  assign when_MacArrayV1_l201_181 = _zz_when_MacArrayV1_l201_11[27];
  assign when_MacArrayV1_l201_182 = _zz_when_MacArrayV1_l201_11[28];
  assign when_MacArrayV1_l201_183 = _zz_when_MacArrayV1_l201_11[29];
  assign when_MacArrayV1_l201_184 = _zz_when_MacArrayV1_l201_11[30];
  assign when_MacArrayV1_l201_185 = _zz_when_MacArrayV1_l201_11[31];
  always @(*) begin
    _zz_when_MacArrayV1_l251_15 = 10'h0;
    if(when_MacArrayV1_l213_5) begin
      _zz_when_MacArrayV1_l251_15 = 10'h0;
    end else begin
      if(when_MacArrayV1_l214_5) begin
        _zz_when_MacArrayV1_l251_15 = {_zz_when_MacArrayV1_l201_11[0],9'h0};
      end else begin
        if(when_MacArrayV1_l215_5) begin
          _zz_when_MacArrayV1_l251_15 = {_zz_when_MacArrayV1_l201_11[1 : 0],8'h0};
        end else begin
          if(when_MacArrayV1_l216_5) begin
            _zz_when_MacArrayV1_l251_15 = {_zz_when_MacArrayV1_l201_11[2 : 0],7'h0};
          end else begin
            if(when_MacArrayV1_l217_5) begin
              _zz_when_MacArrayV1_l251_15 = {_zz_when_MacArrayV1_l201_11[3 : 0],6'h0};
            end else begin
              if(when_MacArrayV1_l218_5) begin
                _zz_when_MacArrayV1_l251_15 = {_zz_when_MacArrayV1_l201_11[4 : 0],5'h0};
              end else begin
                if(when_MacArrayV1_l219_5) begin
                  _zz_when_MacArrayV1_l251_15 = {_zz_when_MacArrayV1_l201_11[5 : 0],4'b0000};
                end else begin
                  if(when_MacArrayV1_l220_5) begin
                    _zz_when_MacArrayV1_l251_15 = {_zz_when_MacArrayV1_l201_11[6 : 0],3'b000};
                  end else begin
                    if(when_MacArrayV1_l221_5) begin
                      _zz_when_MacArrayV1_l251_15 = {_zz_when_MacArrayV1_l201_11[7 : 0],2'b00};
                    end else begin
                      if(when_MacArrayV1_l222_5) begin
                        _zz_when_MacArrayV1_l251_15 = {_zz_when_MacArrayV1_l201_11[8 : 0],1'b0};
                      end else begin
                        if(when_MacArrayV1_l223_5) begin
                          _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[9 : 0];
                        end else begin
                          if(when_MacArrayV1_l224_5) begin
                            _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[10 : 1];
                          end else begin
                            if(when_MacArrayV1_l225_5) begin
                              _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[11 : 2];
                            end else begin
                              if(when_MacArrayV1_l226_5) begin
                                _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[12 : 3];
                              end else begin
                                if(when_MacArrayV1_l227_5) begin
                                  _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[13 : 4];
                                end else begin
                                  if(when_MacArrayV1_l228_5) begin
                                    _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[14 : 5];
                                  end else begin
                                    if(when_MacArrayV1_l229_5) begin
                                      _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[15 : 6];
                                    end else begin
                                      if(when_MacArrayV1_l230_5) begin
                                        _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[16 : 7];
                                      end else begin
                                        if(when_MacArrayV1_l231_5) begin
                                          _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[17 : 8];
                                        end else begin
                                          if(when_MacArrayV1_l232_5) begin
                                            _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[18 : 9];
                                          end else begin
                                            if(when_MacArrayV1_l233_5) begin
                                              _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[19 : 10];
                                            end else begin
                                              if(when_MacArrayV1_l234_5) begin
                                                _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[20 : 11];
                                              end else begin
                                                if(when_MacArrayV1_l235_5) begin
                                                  _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[21 : 12];
                                                end else begin
                                                  if(when_MacArrayV1_l236_5) begin
                                                    _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[22 : 13];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_5) begin
                                                      _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[23 : 14];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_5) begin
                                                        _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[24 : 15];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_5) begin
                                                          _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[25 : 16];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_5) begin
                                                            _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[26 : 17];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_5) begin
                                                              _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[27 : 18];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_5) begin
                                                                _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[28 : 19];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_5) begin
                                                                  _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_15 = _zz_when_MacArrayV1_l201_11[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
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
    _zz_when_MacArrayV1_l251_16 = 1'b0;
    if(when_MacArrayV1_l213_5) begin
      _zz_when_MacArrayV1_l251_16 = 1'b0;
    end else begin
      if(when_MacArrayV1_l214_5) begin
        _zz_when_MacArrayV1_l251_16 = 1'b0;
      end else begin
        if(when_MacArrayV1_l215_5) begin
          _zz_when_MacArrayV1_l251_16 = 1'b0;
        end else begin
          if(when_MacArrayV1_l216_5) begin
            _zz_when_MacArrayV1_l251_16 = 1'b0;
          end else begin
            if(when_MacArrayV1_l217_5) begin
              _zz_when_MacArrayV1_l251_16 = 1'b0;
            end else begin
              if(when_MacArrayV1_l218_5) begin
                _zz_when_MacArrayV1_l251_16 = 1'b0;
              end else begin
                if(when_MacArrayV1_l219_5) begin
                  _zz_when_MacArrayV1_l251_16 = 1'b0;
                end else begin
                  if(when_MacArrayV1_l220_5) begin
                    _zz_when_MacArrayV1_l251_16 = 1'b0;
                  end else begin
                    if(when_MacArrayV1_l221_5) begin
                      _zz_when_MacArrayV1_l251_16 = 1'b0;
                    end else begin
                      if(when_MacArrayV1_l222_5) begin
                        _zz_when_MacArrayV1_l251_16 = 1'b0;
                      end else begin
                        if(when_MacArrayV1_l223_5) begin
                          _zz_when_MacArrayV1_l251_16 = 1'b0;
                        end else begin
                          if(when_MacArrayV1_l224_5) begin
                            _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[0];
                          end else begin
                            if(when_MacArrayV1_l225_5) begin
                              _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[1];
                            end else begin
                              if(when_MacArrayV1_l226_5) begin
                                _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[2];
                              end else begin
                                if(when_MacArrayV1_l227_5) begin
                                  _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[3];
                                end else begin
                                  if(when_MacArrayV1_l228_5) begin
                                    _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[4];
                                  end else begin
                                    if(when_MacArrayV1_l229_5) begin
                                      _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[5];
                                    end else begin
                                      if(when_MacArrayV1_l230_5) begin
                                        _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[6];
                                      end else begin
                                        if(when_MacArrayV1_l231_5) begin
                                          _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[7];
                                        end else begin
                                          if(when_MacArrayV1_l232_5) begin
                                            _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[8];
                                          end else begin
                                            if(when_MacArrayV1_l233_5) begin
                                              _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[9];
                                            end else begin
                                              if(when_MacArrayV1_l234_5) begin
                                                _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[10];
                                              end else begin
                                                if(when_MacArrayV1_l235_5) begin
                                                  _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[11];
                                                end else begin
                                                  if(when_MacArrayV1_l236_5) begin
                                                    _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[12];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_5) begin
                                                      _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[13];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_5) begin
                                                        _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[14];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_5) begin
                                                          _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[15];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_5) begin
                                                            _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[16];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_5) begin
                                                              _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[17];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_5) begin
                                                                _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[18];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_5) begin
                                                                  _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[19];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_16 = _zz_when_MacArrayV1_l201_11[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArrayV1_l213_5 = (_zz_when_MacArrayV1_l213_5 == 5'h0);
  assign when_MacArrayV1_l214_5 = (_zz_when_MacArrayV1_l213_5 == 5'h01);
  assign when_MacArrayV1_l215_5 = (_zz_when_MacArrayV1_l213_5 == 5'h02);
  assign when_MacArrayV1_l216_5 = (_zz_when_MacArrayV1_l213_5 == 5'h03);
  assign when_MacArrayV1_l217_5 = (_zz_when_MacArrayV1_l213_5 == 5'h04);
  assign when_MacArrayV1_l218_5 = (_zz_when_MacArrayV1_l213_5 == 5'h05);
  assign when_MacArrayV1_l219_5 = (_zz_when_MacArrayV1_l213_5 == 5'h06);
  assign when_MacArrayV1_l220_5 = (_zz_when_MacArrayV1_l213_5 == 5'h07);
  assign when_MacArrayV1_l221_5 = (_zz_when_MacArrayV1_l213_5 == 5'h08);
  assign when_MacArrayV1_l222_5 = (_zz_when_MacArrayV1_l213_5 == 5'h09);
  assign when_MacArrayV1_l223_5 = (_zz_when_MacArrayV1_l213_5 == 5'h0a);
  assign when_MacArrayV1_l224_5 = (_zz_when_MacArrayV1_l213_5 == 5'h0b);
  assign when_MacArrayV1_l225_5 = (_zz_when_MacArrayV1_l213_5 == 5'h0c);
  assign when_MacArrayV1_l226_5 = (_zz_when_MacArrayV1_l213_5 == 5'h0d);
  assign when_MacArrayV1_l227_5 = (_zz_when_MacArrayV1_l213_5 == 5'h0e);
  assign when_MacArrayV1_l228_5 = (_zz_when_MacArrayV1_l213_5 == 5'h0f);
  assign when_MacArrayV1_l229_5 = (_zz_when_MacArrayV1_l213_5 == 5'h10);
  assign when_MacArrayV1_l230_5 = (_zz_when_MacArrayV1_l213_5 == 5'h11);
  assign when_MacArrayV1_l231_5 = (_zz_when_MacArrayV1_l213_5 == 5'h12);
  assign when_MacArrayV1_l232_5 = (_zz_when_MacArrayV1_l213_5 == 5'h13);
  assign when_MacArrayV1_l233_5 = (_zz_when_MacArrayV1_l213_5 == 5'h14);
  assign when_MacArrayV1_l234_5 = (_zz_when_MacArrayV1_l213_5 == 5'h15);
  assign when_MacArrayV1_l235_5 = (_zz_when_MacArrayV1_l213_5 == 5'h16);
  assign when_MacArrayV1_l236_5 = (_zz_when_MacArrayV1_l213_5 == 5'h17);
  assign when_MacArrayV1_l237_5 = (_zz_when_MacArrayV1_l213_5 == 5'h18);
  assign when_MacArrayV1_l238_5 = (_zz_when_MacArrayV1_l213_5 == 5'h19);
  assign when_MacArrayV1_l239_5 = (_zz_when_MacArrayV1_l213_5 == 5'h1a);
  assign when_MacArrayV1_l240_5 = (_zz_when_MacArrayV1_l213_5 == 5'h1b);
  assign when_MacArrayV1_l241_5 = (_zz_when_MacArrayV1_l213_5 == 5'h1c);
  assign when_MacArrayV1_l242_5 = (_zz_when_MacArrayV1_l213_5 == 5'h1d);
  assign when_MacArrayV1_l243_5 = (_zz_when_MacArrayV1_l213_5 == 5'h1e);
  assign _zz_when_MacArrayV1_l251_17 = (_zz__zz_when_MacArrayV1_l251_17 + _zz__zz_when_MacArrayV1_l251_17_1);
  assign when_MacArrayV1_l251_5 = _zz_when_MacArrayV1_l251_17[10];
  assign _zz_when_MacArrayV1_l257_5 = (_zz__zz_when_MacArrayV1_l257_5 + _zz__zz_when_MacArrayV1_l257_5_2);
  always @(*) begin
    if(when_MacArrayV1_l251_5) begin
      _zz_when_Fp16Ops_l76_53 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_53 = _zz_when_MacArrayV1_l251_17[9 : 0];
    end
  end

  assign when_MacArrayV1_l257_5 = (7'h1f <= _zz_when_MacArrayV1_l257_5);
  assign when_MacArrayV1_l259_5 = (_zz_when_MacArrayV1_l257_5 == 7'h0);
  assign _zz_when_Fp16Ops_l76_54 = (((_zz_when_Fp16Ops_l76_52[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_52[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_52[15],15'h0} : _zz_when_Fp16Ops_l76_52);
  assign _zz_when_Fp16Ops_l76_55 = (((scale_regs_5[14 : 10] == 5'h0) && (scale_regs_5[9 : 0] != 10'h0)) ? {scale_regs_5[15],15'h0} : scale_regs_5);
  assign _zz_dequant_fp16_5_1 = (_zz_when_Fp16Ops_l76_54[15] ^ _zz_when_Fp16Ops_l76_55[15]);
  assign _zz_when_Fp16Ops_l78_52 = (_zz_when_Fp16Ops_l76_54[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_53 = (_zz_when_Fp16Ops_l76_55[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_54 = ((_zz_when_Fp16Ops_l76_54[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_54[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_55 = ((_zz_when_Fp16Ops_l76_55[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_55[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_13 = (((_zz_when_Fp16Ops_l76_54[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_54[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_55[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_55[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_13) begin
      _zz_dequant_fp16_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_13) begin
        _zz_dequant_fp16_5 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_13) begin
          _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_13) begin
            _zz_dequant_fp16_5 = {_zz_dequant_fp16_5_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_13) begin
              _zz_dequant_fp16_5 = {{_zz_dequant_fp16_5_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_13) begin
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

  assign _zz_when_Fp16Ops_l108_13 = ({1'b1,_zz_when_Fp16Ops_l76_54[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_55[9 : 0]});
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
      _zz_dequant_fp16_5_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_5_2 = _zz_when_Fp16Ops_l121_41[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_13));
  assign when_Fp16Ops_l130_13 = ($signed(_zz_when_Fp16Ops_l128_13) <= $signed(8'h0));
  assign when_Fp16Ops_l78_13 = ((_zz_when_Fp16Ops_l78_54 && _zz_when_Fp16Ops_l78_53) || (_zz_when_Fp16Ops_l78_52 && _zz_when_Fp16Ops_l78_55));
  assign when_Fp16Ops_l80_13 = (_zz_when_Fp16Ops_l78_54 || _zz_when_Fp16Ops_l78_55);
  assign when_Fp16Ops_l82_13 = (_zz_when_Fp16Ops_l78_52 || _zz_when_Fp16Ops_l78_53);
  assign dequant_fp16_5 = _zz_dequant_fp16_5;
  assign _zz_when_MacArrayV1_l201_12 = accum_int_6[31];
  assign _zz_when_MacArrayV1_l201_13 = (_zz_when_MacArrayV1_l201_12 ? _zz__zz_when_MacArrayV1_l201_13 : accum_int_6);
  assign when_MacArrayV1_l194_6 = ($signed(accum_int_6) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV1_l194_6) begin
      _zz_when_Fp16Ops_l76_56 = 16'h0;
    end else begin
      if(when_MacArrayV1_l257_6) begin
        _zz_when_Fp16Ops_l76_56 = {{_zz_when_MacArrayV1_l201_12,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV1_l259_6) begin
          _zz_when_Fp16Ops_l76_56 = {_zz_when_MacArrayV1_l201_12,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_56 = {{_zz_when_MacArrayV1_l201_12,_zz_when_MacArrayV1_l257_6[4 : 0]},_zz_when_Fp16Ops_l76_57};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArrayV1_l213_6 = 5'h0;
    if(when_MacArrayV1_l201_186) begin
      _zz_when_MacArrayV1_l213_6 = 5'h01;
    end
    if(when_MacArrayV1_l201_187) begin
      _zz_when_MacArrayV1_l213_6 = 5'h02;
    end
    if(when_MacArrayV1_l201_188) begin
      _zz_when_MacArrayV1_l213_6 = 5'h03;
    end
    if(when_MacArrayV1_l201_189) begin
      _zz_when_MacArrayV1_l213_6 = 5'h04;
    end
    if(when_MacArrayV1_l201_190) begin
      _zz_when_MacArrayV1_l213_6 = 5'h05;
    end
    if(when_MacArrayV1_l201_191) begin
      _zz_when_MacArrayV1_l213_6 = 5'h06;
    end
    if(when_MacArrayV1_l201_192) begin
      _zz_when_MacArrayV1_l213_6 = 5'h07;
    end
    if(when_MacArrayV1_l201_193) begin
      _zz_when_MacArrayV1_l213_6 = 5'h08;
    end
    if(when_MacArrayV1_l201_194) begin
      _zz_when_MacArrayV1_l213_6 = 5'h09;
    end
    if(when_MacArrayV1_l201_195) begin
      _zz_when_MacArrayV1_l213_6 = 5'h0a;
    end
    if(when_MacArrayV1_l201_196) begin
      _zz_when_MacArrayV1_l213_6 = 5'h0b;
    end
    if(when_MacArrayV1_l201_197) begin
      _zz_when_MacArrayV1_l213_6 = 5'h0c;
    end
    if(when_MacArrayV1_l201_198) begin
      _zz_when_MacArrayV1_l213_6 = 5'h0d;
    end
    if(when_MacArrayV1_l201_199) begin
      _zz_when_MacArrayV1_l213_6 = 5'h0e;
    end
    if(when_MacArrayV1_l201_200) begin
      _zz_when_MacArrayV1_l213_6 = 5'h0f;
    end
    if(when_MacArrayV1_l201_201) begin
      _zz_when_MacArrayV1_l213_6 = 5'h10;
    end
    if(when_MacArrayV1_l201_202) begin
      _zz_when_MacArrayV1_l213_6 = 5'h11;
    end
    if(when_MacArrayV1_l201_203) begin
      _zz_when_MacArrayV1_l213_6 = 5'h12;
    end
    if(when_MacArrayV1_l201_204) begin
      _zz_when_MacArrayV1_l213_6 = 5'h13;
    end
    if(when_MacArrayV1_l201_205) begin
      _zz_when_MacArrayV1_l213_6 = 5'h14;
    end
    if(when_MacArrayV1_l201_206) begin
      _zz_when_MacArrayV1_l213_6 = 5'h15;
    end
    if(when_MacArrayV1_l201_207) begin
      _zz_when_MacArrayV1_l213_6 = 5'h16;
    end
    if(when_MacArrayV1_l201_208) begin
      _zz_when_MacArrayV1_l213_6 = 5'h17;
    end
    if(when_MacArrayV1_l201_209) begin
      _zz_when_MacArrayV1_l213_6 = 5'h18;
    end
    if(when_MacArrayV1_l201_210) begin
      _zz_when_MacArrayV1_l213_6 = 5'h19;
    end
    if(when_MacArrayV1_l201_211) begin
      _zz_when_MacArrayV1_l213_6 = 5'h1a;
    end
    if(when_MacArrayV1_l201_212) begin
      _zz_when_MacArrayV1_l213_6 = 5'h1b;
    end
    if(when_MacArrayV1_l201_213) begin
      _zz_when_MacArrayV1_l213_6 = 5'h1c;
    end
    if(when_MacArrayV1_l201_214) begin
      _zz_when_MacArrayV1_l213_6 = 5'h1d;
    end
    if(when_MacArrayV1_l201_215) begin
      _zz_when_MacArrayV1_l213_6 = 5'h1e;
    end
    if(when_MacArrayV1_l201_216) begin
      _zz_when_MacArrayV1_l213_6 = 5'h1f;
    end
  end

  assign when_MacArrayV1_l201_186 = _zz_when_MacArrayV1_l201_13[1];
  assign when_MacArrayV1_l201_187 = _zz_when_MacArrayV1_l201_13[2];
  assign when_MacArrayV1_l201_188 = _zz_when_MacArrayV1_l201_13[3];
  assign when_MacArrayV1_l201_189 = _zz_when_MacArrayV1_l201_13[4];
  assign when_MacArrayV1_l201_190 = _zz_when_MacArrayV1_l201_13[5];
  assign when_MacArrayV1_l201_191 = _zz_when_MacArrayV1_l201_13[6];
  assign when_MacArrayV1_l201_192 = _zz_when_MacArrayV1_l201_13[7];
  assign when_MacArrayV1_l201_193 = _zz_when_MacArrayV1_l201_13[8];
  assign when_MacArrayV1_l201_194 = _zz_when_MacArrayV1_l201_13[9];
  assign when_MacArrayV1_l201_195 = _zz_when_MacArrayV1_l201_13[10];
  assign when_MacArrayV1_l201_196 = _zz_when_MacArrayV1_l201_13[11];
  assign when_MacArrayV1_l201_197 = _zz_when_MacArrayV1_l201_13[12];
  assign when_MacArrayV1_l201_198 = _zz_when_MacArrayV1_l201_13[13];
  assign when_MacArrayV1_l201_199 = _zz_when_MacArrayV1_l201_13[14];
  assign when_MacArrayV1_l201_200 = _zz_when_MacArrayV1_l201_13[15];
  assign when_MacArrayV1_l201_201 = _zz_when_MacArrayV1_l201_13[16];
  assign when_MacArrayV1_l201_202 = _zz_when_MacArrayV1_l201_13[17];
  assign when_MacArrayV1_l201_203 = _zz_when_MacArrayV1_l201_13[18];
  assign when_MacArrayV1_l201_204 = _zz_when_MacArrayV1_l201_13[19];
  assign when_MacArrayV1_l201_205 = _zz_when_MacArrayV1_l201_13[20];
  assign when_MacArrayV1_l201_206 = _zz_when_MacArrayV1_l201_13[21];
  assign when_MacArrayV1_l201_207 = _zz_when_MacArrayV1_l201_13[22];
  assign when_MacArrayV1_l201_208 = _zz_when_MacArrayV1_l201_13[23];
  assign when_MacArrayV1_l201_209 = _zz_when_MacArrayV1_l201_13[24];
  assign when_MacArrayV1_l201_210 = _zz_when_MacArrayV1_l201_13[25];
  assign when_MacArrayV1_l201_211 = _zz_when_MacArrayV1_l201_13[26];
  assign when_MacArrayV1_l201_212 = _zz_when_MacArrayV1_l201_13[27];
  assign when_MacArrayV1_l201_213 = _zz_when_MacArrayV1_l201_13[28];
  assign when_MacArrayV1_l201_214 = _zz_when_MacArrayV1_l201_13[29];
  assign when_MacArrayV1_l201_215 = _zz_when_MacArrayV1_l201_13[30];
  assign when_MacArrayV1_l201_216 = _zz_when_MacArrayV1_l201_13[31];
  always @(*) begin
    _zz_when_MacArrayV1_l251_18 = 10'h0;
    if(when_MacArrayV1_l213_6) begin
      _zz_when_MacArrayV1_l251_18 = 10'h0;
    end else begin
      if(when_MacArrayV1_l214_6) begin
        _zz_when_MacArrayV1_l251_18 = {_zz_when_MacArrayV1_l201_13[0],9'h0};
      end else begin
        if(when_MacArrayV1_l215_6) begin
          _zz_when_MacArrayV1_l251_18 = {_zz_when_MacArrayV1_l201_13[1 : 0],8'h0};
        end else begin
          if(when_MacArrayV1_l216_6) begin
            _zz_when_MacArrayV1_l251_18 = {_zz_when_MacArrayV1_l201_13[2 : 0],7'h0};
          end else begin
            if(when_MacArrayV1_l217_6) begin
              _zz_when_MacArrayV1_l251_18 = {_zz_when_MacArrayV1_l201_13[3 : 0],6'h0};
            end else begin
              if(when_MacArrayV1_l218_6) begin
                _zz_when_MacArrayV1_l251_18 = {_zz_when_MacArrayV1_l201_13[4 : 0],5'h0};
              end else begin
                if(when_MacArrayV1_l219_6) begin
                  _zz_when_MacArrayV1_l251_18 = {_zz_when_MacArrayV1_l201_13[5 : 0],4'b0000};
                end else begin
                  if(when_MacArrayV1_l220_6) begin
                    _zz_when_MacArrayV1_l251_18 = {_zz_when_MacArrayV1_l201_13[6 : 0],3'b000};
                  end else begin
                    if(when_MacArrayV1_l221_6) begin
                      _zz_when_MacArrayV1_l251_18 = {_zz_when_MacArrayV1_l201_13[7 : 0],2'b00};
                    end else begin
                      if(when_MacArrayV1_l222_6) begin
                        _zz_when_MacArrayV1_l251_18 = {_zz_when_MacArrayV1_l201_13[8 : 0],1'b0};
                      end else begin
                        if(when_MacArrayV1_l223_6) begin
                          _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[9 : 0];
                        end else begin
                          if(when_MacArrayV1_l224_6) begin
                            _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[10 : 1];
                          end else begin
                            if(when_MacArrayV1_l225_6) begin
                              _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[11 : 2];
                            end else begin
                              if(when_MacArrayV1_l226_6) begin
                                _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[12 : 3];
                              end else begin
                                if(when_MacArrayV1_l227_6) begin
                                  _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[13 : 4];
                                end else begin
                                  if(when_MacArrayV1_l228_6) begin
                                    _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[14 : 5];
                                  end else begin
                                    if(when_MacArrayV1_l229_6) begin
                                      _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[15 : 6];
                                    end else begin
                                      if(when_MacArrayV1_l230_6) begin
                                        _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[16 : 7];
                                      end else begin
                                        if(when_MacArrayV1_l231_6) begin
                                          _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[17 : 8];
                                        end else begin
                                          if(when_MacArrayV1_l232_6) begin
                                            _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[18 : 9];
                                          end else begin
                                            if(when_MacArrayV1_l233_6) begin
                                              _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[19 : 10];
                                            end else begin
                                              if(when_MacArrayV1_l234_6) begin
                                                _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[20 : 11];
                                              end else begin
                                                if(when_MacArrayV1_l235_6) begin
                                                  _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[21 : 12];
                                                end else begin
                                                  if(when_MacArrayV1_l236_6) begin
                                                    _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[22 : 13];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_6) begin
                                                      _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[23 : 14];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_6) begin
                                                        _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[24 : 15];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_6) begin
                                                          _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[25 : 16];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_6) begin
                                                            _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[26 : 17];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_6) begin
                                                              _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[27 : 18];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_6) begin
                                                                _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[28 : 19];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_6) begin
                                                                  _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_18 = _zz_when_MacArrayV1_l201_13[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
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
    _zz_when_MacArrayV1_l251_19 = 1'b0;
    if(when_MacArrayV1_l213_6) begin
      _zz_when_MacArrayV1_l251_19 = 1'b0;
    end else begin
      if(when_MacArrayV1_l214_6) begin
        _zz_when_MacArrayV1_l251_19 = 1'b0;
      end else begin
        if(when_MacArrayV1_l215_6) begin
          _zz_when_MacArrayV1_l251_19 = 1'b0;
        end else begin
          if(when_MacArrayV1_l216_6) begin
            _zz_when_MacArrayV1_l251_19 = 1'b0;
          end else begin
            if(when_MacArrayV1_l217_6) begin
              _zz_when_MacArrayV1_l251_19 = 1'b0;
            end else begin
              if(when_MacArrayV1_l218_6) begin
                _zz_when_MacArrayV1_l251_19 = 1'b0;
              end else begin
                if(when_MacArrayV1_l219_6) begin
                  _zz_when_MacArrayV1_l251_19 = 1'b0;
                end else begin
                  if(when_MacArrayV1_l220_6) begin
                    _zz_when_MacArrayV1_l251_19 = 1'b0;
                  end else begin
                    if(when_MacArrayV1_l221_6) begin
                      _zz_when_MacArrayV1_l251_19 = 1'b0;
                    end else begin
                      if(when_MacArrayV1_l222_6) begin
                        _zz_when_MacArrayV1_l251_19 = 1'b0;
                      end else begin
                        if(when_MacArrayV1_l223_6) begin
                          _zz_when_MacArrayV1_l251_19 = 1'b0;
                        end else begin
                          if(when_MacArrayV1_l224_6) begin
                            _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[0];
                          end else begin
                            if(when_MacArrayV1_l225_6) begin
                              _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[1];
                            end else begin
                              if(when_MacArrayV1_l226_6) begin
                                _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[2];
                              end else begin
                                if(when_MacArrayV1_l227_6) begin
                                  _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[3];
                                end else begin
                                  if(when_MacArrayV1_l228_6) begin
                                    _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[4];
                                  end else begin
                                    if(when_MacArrayV1_l229_6) begin
                                      _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[5];
                                    end else begin
                                      if(when_MacArrayV1_l230_6) begin
                                        _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[6];
                                      end else begin
                                        if(when_MacArrayV1_l231_6) begin
                                          _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[7];
                                        end else begin
                                          if(when_MacArrayV1_l232_6) begin
                                            _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[8];
                                          end else begin
                                            if(when_MacArrayV1_l233_6) begin
                                              _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[9];
                                            end else begin
                                              if(when_MacArrayV1_l234_6) begin
                                                _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[10];
                                              end else begin
                                                if(when_MacArrayV1_l235_6) begin
                                                  _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[11];
                                                end else begin
                                                  if(when_MacArrayV1_l236_6) begin
                                                    _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[12];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_6) begin
                                                      _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[13];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_6) begin
                                                        _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[14];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_6) begin
                                                          _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[15];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_6) begin
                                                            _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[16];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_6) begin
                                                              _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[17];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_6) begin
                                                                _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[18];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_6) begin
                                                                  _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[19];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_19 = _zz_when_MacArrayV1_l201_13[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArrayV1_l213_6 = (_zz_when_MacArrayV1_l213_6 == 5'h0);
  assign when_MacArrayV1_l214_6 = (_zz_when_MacArrayV1_l213_6 == 5'h01);
  assign when_MacArrayV1_l215_6 = (_zz_when_MacArrayV1_l213_6 == 5'h02);
  assign when_MacArrayV1_l216_6 = (_zz_when_MacArrayV1_l213_6 == 5'h03);
  assign when_MacArrayV1_l217_6 = (_zz_when_MacArrayV1_l213_6 == 5'h04);
  assign when_MacArrayV1_l218_6 = (_zz_when_MacArrayV1_l213_6 == 5'h05);
  assign when_MacArrayV1_l219_6 = (_zz_when_MacArrayV1_l213_6 == 5'h06);
  assign when_MacArrayV1_l220_6 = (_zz_when_MacArrayV1_l213_6 == 5'h07);
  assign when_MacArrayV1_l221_6 = (_zz_when_MacArrayV1_l213_6 == 5'h08);
  assign when_MacArrayV1_l222_6 = (_zz_when_MacArrayV1_l213_6 == 5'h09);
  assign when_MacArrayV1_l223_6 = (_zz_when_MacArrayV1_l213_6 == 5'h0a);
  assign when_MacArrayV1_l224_6 = (_zz_when_MacArrayV1_l213_6 == 5'h0b);
  assign when_MacArrayV1_l225_6 = (_zz_when_MacArrayV1_l213_6 == 5'h0c);
  assign when_MacArrayV1_l226_6 = (_zz_when_MacArrayV1_l213_6 == 5'h0d);
  assign when_MacArrayV1_l227_6 = (_zz_when_MacArrayV1_l213_6 == 5'h0e);
  assign when_MacArrayV1_l228_6 = (_zz_when_MacArrayV1_l213_6 == 5'h0f);
  assign when_MacArrayV1_l229_6 = (_zz_when_MacArrayV1_l213_6 == 5'h10);
  assign when_MacArrayV1_l230_6 = (_zz_when_MacArrayV1_l213_6 == 5'h11);
  assign when_MacArrayV1_l231_6 = (_zz_when_MacArrayV1_l213_6 == 5'h12);
  assign when_MacArrayV1_l232_6 = (_zz_when_MacArrayV1_l213_6 == 5'h13);
  assign when_MacArrayV1_l233_6 = (_zz_when_MacArrayV1_l213_6 == 5'h14);
  assign when_MacArrayV1_l234_6 = (_zz_when_MacArrayV1_l213_6 == 5'h15);
  assign when_MacArrayV1_l235_6 = (_zz_when_MacArrayV1_l213_6 == 5'h16);
  assign when_MacArrayV1_l236_6 = (_zz_when_MacArrayV1_l213_6 == 5'h17);
  assign when_MacArrayV1_l237_6 = (_zz_when_MacArrayV1_l213_6 == 5'h18);
  assign when_MacArrayV1_l238_6 = (_zz_when_MacArrayV1_l213_6 == 5'h19);
  assign when_MacArrayV1_l239_6 = (_zz_when_MacArrayV1_l213_6 == 5'h1a);
  assign when_MacArrayV1_l240_6 = (_zz_when_MacArrayV1_l213_6 == 5'h1b);
  assign when_MacArrayV1_l241_6 = (_zz_when_MacArrayV1_l213_6 == 5'h1c);
  assign when_MacArrayV1_l242_6 = (_zz_when_MacArrayV1_l213_6 == 5'h1d);
  assign when_MacArrayV1_l243_6 = (_zz_when_MacArrayV1_l213_6 == 5'h1e);
  assign _zz_when_MacArrayV1_l251_20 = (_zz__zz_when_MacArrayV1_l251_20 + _zz__zz_when_MacArrayV1_l251_20_1);
  assign when_MacArrayV1_l251_6 = _zz_when_MacArrayV1_l251_20[10];
  assign _zz_when_MacArrayV1_l257_6 = (_zz__zz_when_MacArrayV1_l257_6 + _zz__zz_when_MacArrayV1_l257_6_2);
  always @(*) begin
    if(when_MacArrayV1_l251_6) begin
      _zz_when_Fp16Ops_l76_57 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_57 = _zz_when_MacArrayV1_l251_20[9 : 0];
    end
  end

  assign when_MacArrayV1_l257_6 = (7'h1f <= _zz_when_MacArrayV1_l257_6);
  assign when_MacArrayV1_l259_6 = (_zz_when_MacArrayV1_l257_6 == 7'h0);
  assign _zz_when_Fp16Ops_l76_58 = (((_zz_when_Fp16Ops_l76_56[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_56[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_56[15],15'h0} : _zz_when_Fp16Ops_l76_56);
  assign _zz_when_Fp16Ops_l76_59 = (((scale_regs_6[14 : 10] == 5'h0) && (scale_regs_6[9 : 0] != 10'h0)) ? {scale_regs_6[15],15'h0} : scale_regs_6);
  assign _zz_dequant_fp16_6_1 = (_zz_when_Fp16Ops_l76_58[15] ^ _zz_when_Fp16Ops_l76_59[15]);
  assign _zz_when_Fp16Ops_l78_56 = (_zz_when_Fp16Ops_l76_58[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_57 = (_zz_when_Fp16Ops_l76_59[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_58 = ((_zz_when_Fp16Ops_l76_58[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_58[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_59 = ((_zz_when_Fp16Ops_l76_59[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_59[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_14 = (((_zz_when_Fp16Ops_l76_58[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_58[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_59[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_59[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_14) begin
      _zz_dequant_fp16_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_14) begin
        _zz_dequant_fp16_6 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_14) begin
          _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_14) begin
            _zz_dequant_fp16_6 = {_zz_dequant_fp16_6_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_14) begin
              _zz_dequant_fp16_6 = {{_zz_dequant_fp16_6_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_14) begin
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

  assign _zz_when_Fp16Ops_l108_14 = ({1'b1,_zz_when_Fp16Ops_l76_58[9 : 0]} * {1'b1,_zz_when_Fp16Ops_l76_59[9 : 0]});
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
      _zz_dequant_fp16_6_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_6_2 = _zz_when_Fp16Ops_l121_44[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_14));
  assign when_Fp16Ops_l130_14 = ($signed(_zz_when_Fp16Ops_l128_14) <= $signed(8'h0));
  assign when_Fp16Ops_l78_14 = ((_zz_when_Fp16Ops_l78_58 && _zz_when_Fp16Ops_l78_57) || (_zz_when_Fp16Ops_l78_56 && _zz_when_Fp16Ops_l78_59));
  assign when_Fp16Ops_l80_14 = (_zz_when_Fp16Ops_l78_58 || _zz_when_Fp16Ops_l78_59);
  assign when_Fp16Ops_l82_14 = (_zz_when_Fp16Ops_l78_56 || _zz_when_Fp16Ops_l78_57);
  assign dequant_fp16_6 = _zz_dequant_fp16_6;
  assign _zz_when_MacArrayV1_l201_14 = accum_int_7[31];
  assign _zz_when_MacArrayV1_l201_15 = (_zz_when_MacArrayV1_l201_14 ? _zz__zz_when_MacArrayV1_l201_15 : accum_int_7);
  assign when_MacArrayV1_l194_7 = ($signed(accum_int_7) == $signed(32'h0));
  always @(*) begin
    if(when_MacArrayV1_l194_7) begin
      _zz_when_Fp16Ops_l76_60 = 16'h0;
    end else begin
      if(when_MacArrayV1_l257_7) begin
        _zz_when_Fp16Ops_l76_60 = {{_zz_when_MacArrayV1_l201_14,5'h1f},10'h0};
      end else begin
        if(when_MacArrayV1_l259_7) begin
          _zz_when_Fp16Ops_l76_60 = {_zz_when_MacArrayV1_l201_14,15'h0};
        end else begin
          _zz_when_Fp16Ops_l76_60 = {{_zz_when_MacArrayV1_l201_14,_zz_when_MacArrayV1_l257_7[4 : 0]},_zz_when_Fp16Ops_l76_61};
        end
      end
    end
  end

  always @(*) begin
    _zz_when_MacArrayV1_l213_7 = 5'h0;
    if(when_MacArrayV1_l201_217) begin
      _zz_when_MacArrayV1_l213_7 = 5'h01;
    end
    if(when_MacArrayV1_l201_218) begin
      _zz_when_MacArrayV1_l213_7 = 5'h02;
    end
    if(when_MacArrayV1_l201_219) begin
      _zz_when_MacArrayV1_l213_7 = 5'h03;
    end
    if(when_MacArrayV1_l201_220) begin
      _zz_when_MacArrayV1_l213_7 = 5'h04;
    end
    if(when_MacArrayV1_l201_221) begin
      _zz_when_MacArrayV1_l213_7 = 5'h05;
    end
    if(when_MacArrayV1_l201_222) begin
      _zz_when_MacArrayV1_l213_7 = 5'h06;
    end
    if(when_MacArrayV1_l201_223) begin
      _zz_when_MacArrayV1_l213_7 = 5'h07;
    end
    if(when_MacArrayV1_l201_224) begin
      _zz_when_MacArrayV1_l213_7 = 5'h08;
    end
    if(when_MacArrayV1_l201_225) begin
      _zz_when_MacArrayV1_l213_7 = 5'h09;
    end
    if(when_MacArrayV1_l201_226) begin
      _zz_when_MacArrayV1_l213_7 = 5'h0a;
    end
    if(when_MacArrayV1_l201_227) begin
      _zz_when_MacArrayV1_l213_7 = 5'h0b;
    end
    if(when_MacArrayV1_l201_228) begin
      _zz_when_MacArrayV1_l213_7 = 5'h0c;
    end
    if(when_MacArrayV1_l201_229) begin
      _zz_when_MacArrayV1_l213_7 = 5'h0d;
    end
    if(when_MacArrayV1_l201_230) begin
      _zz_when_MacArrayV1_l213_7 = 5'h0e;
    end
    if(when_MacArrayV1_l201_231) begin
      _zz_when_MacArrayV1_l213_7 = 5'h0f;
    end
    if(when_MacArrayV1_l201_232) begin
      _zz_when_MacArrayV1_l213_7 = 5'h10;
    end
    if(when_MacArrayV1_l201_233) begin
      _zz_when_MacArrayV1_l213_7 = 5'h11;
    end
    if(when_MacArrayV1_l201_234) begin
      _zz_when_MacArrayV1_l213_7 = 5'h12;
    end
    if(when_MacArrayV1_l201_235) begin
      _zz_when_MacArrayV1_l213_7 = 5'h13;
    end
    if(when_MacArrayV1_l201_236) begin
      _zz_when_MacArrayV1_l213_7 = 5'h14;
    end
    if(when_MacArrayV1_l201_237) begin
      _zz_when_MacArrayV1_l213_7 = 5'h15;
    end
    if(when_MacArrayV1_l201_238) begin
      _zz_when_MacArrayV1_l213_7 = 5'h16;
    end
    if(when_MacArrayV1_l201_239) begin
      _zz_when_MacArrayV1_l213_7 = 5'h17;
    end
    if(when_MacArrayV1_l201_240) begin
      _zz_when_MacArrayV1_l213_7 = 5'h18;
    end
    if(when_MacArrayV1_l201_241) begin
      _zz_when_MacArrayV1_l213_7 = 5'h19;
    end
    if(when_MacArrayV1_l201_242) begin
      _zz_when_MacArrayV1_l213_7 = 5'h1a;
    end
    if(when_MacArrayV1_l201_243) begin
      _zz_when_MacArrayV1_l213_7 = 5'h1b;
    end
    if(when_MacArrayV1_l201_244) begin
      _zz_when_MacArrayV1_l213_7 = 5'h1c;
    end
    if(when_MacArrayV1_l201_245) begin
      _zz_when_MacArrayV1_l213_7 = 5'h1d;
    end
    if(when_MacArrayV1_l201_246) begin
      _zz_when_MacArrayV1_l213_7 = 5'h1e;
    end
    if(when_MacArrayV1_l201_247) begin
      _zz_when_MacArrayV1_l213_7 = 5'h1f;
    end
  end

  assign when_MacArrayV1_l201_217 = _zz_when_MacArrayV1_l201_15[1];
  assign when_MacArrayV1_l201_218 = _zz_when_MacArrayV1_l201_15[2];
  assign when_MacArrayV1_l201_219 = _zz_when_MacArrayV1_l201_15[3];
  assign when_MacArrayV1_l201_220 = _zz_when_MacArrayV1_l201_15[4];
  assign when_MacArrayV1_l201_221 = _zz_when_MacArrayV1_l201_15[5];
  assign when_MacArrayV1_l201_222 = _zz_when_MacArrayV1_l201_15[6];
  assign when_MacArrayV1_l201_223 = _zz_when_MacArrayV1_l201_15[7];
  assign when_MacArrayV1_l201_224 = _zz_when_MacArrayV1_l201_15[8];
  assign when_MacArrayV1_l201_225 = _zz_when_MacArrayV1_l201_15[9];
  assign when_MacArrayV1_l201_226 = _zz_when_MacArrayV1_l201_15[10];
  assign when_MacArrayV1_l201_227 = _zz_when_MacArrayV1_l201_15[11];
  assign when_MacArrayV1_l201_228 = _zz_when_MacArrayV1_l201_15[12];
  assign when_MacArrayV1_l201_229 = _zz_when_MacArrayV1_l201_15[13];
  assign when_MacArrayV1_l201_230 = _zz_when_MacArrayV1_l201_15[14];
  assign when_MacArrayV1_l201_231 = _zz_when_MacArrayV1_l201_15[15];
  assign when_MacArrayV1_l201_232 = _zz_when_MacArrayV1_l201_15[16];
  assign when_MacArrayV1_l201_233 = _zz_when_MacArrayV1_l201_15[17];
  assign when_MacArrayV1_l201_234 = _zz_when_MacArrayV1_l201_15[18];
  assign when_MacArrayV1_l201_235 = _zz_when_MacArrayV1_l201_15[19];
  assign when_MacArrayV1_l201_236 = _zz_when_MacArrayV1_l201_15[20];
  assign when_MacArrayV1_l201_237 = _zz_when_MacArrayV1_l201_15[21];
  assign when_MacArrayV1_l201_238 = _zz_when_MacArrayV1_l201_15[22];
  assign when_MacArrayV1_l201_239 = _zz_when_MacArrayV1_l201_15[23];
  assign when_MacArrayV1_l201_240 = _zz_when_MacArrayV1_l201_15[24];
  assign when_MacArrayV1_l201_241 = _zz_when_MacArrayV1_l201_15[25];
  assign when_MacArrayV1_l201_242 = _zz_when_MacArrayV1_l201_15[26];
  assign when_MacArrayV1_l201_243 = _zz_when_MacArrayV1_l201_15[27];
  assign when_MacArrayV1_l201_244 = _zz_when_MacArrayV1_l201_15[28];
  assign when_MacArrayV1_l201_245 = _zz_when_MacArrayV1_l201_15[29];
  assign when_MacArrayV1_l201_246 = _zz_when_MacArrayV1_l201_15[30];
  assign when_MacArrayV1_l201_247 = _zz_when_MacArrayV1_l201_15[31];
  always @(*) begin
    _zz_when_MacArrayV1_l251_21 = 10'h0;
    if(when_MacArrayV1_l213_7) begin
      _zz_when_MacArrayV1_l251_21 = 10'h0;
    end else begin
      if(when_MacArrayV1_l214_7) begin
        _zz_when_MacArrayV1_l251_21 = {_zz_when_MacArrayV1_l201_15[0],9'h0};
      end else begin
        if(when_MacArrayV1_l215_7) begin
          _zz_when_MacArrayV1_l251_21 = {_zz_when_MacArrayV1_l201_15[1 : 0],8'h0};
        end else begin
          if(when_MacArrayV1_l216_7) begin
            _zz_when_MacArrayV1_l251_21 = {_zz_when_MacArrayV1_l201_15[2 : 0],7'h0};
          end else begin
            if(when_MacArrayV1_l217_7) begin
              _zz_when_MacArrayV1_l251_21 = {_zz_when_MacArrayV1_l201_15[3 : 0],6'h0};
            end else begin
              if(when_MacArrayV1_l218_7) begin
                _zz_when_MacArrayV1_l251_21 = {_zz_when_MacArrayV1_l201_15[4 : 0],5'h0};
              end else begin
                if(when_MacArrayV1_l219_7) begin
                  _zz_when_MacArrayV1_l251_21 = {_zz_when_MacArrayV1_l201_15[5 : 0],4'b0000};
                end else begin
                  if(when_MacArrayV1_l220_7) begin
                    _zz_when_MacArrayV1_l251_21 = {_zz_when_MacArrayV1_l201_15[6 : 0],3'b000};
                  end else begin
                    if(when_MacArrayV1_l221_7) begin
                      _zz_when_MacArrayV1_l251_21 = {_zz_when_MacArrayV1_l201_15[7 : 0],2'b00};
                    end else begin
                      if(when_MacArrayV1_l222_7) begin
                        _zz_when_MacArrayV1_l251_21 = {_zz_when_MacArrayV1_l201_15[8 : 0],1'b0};
                      end else begin
                        if(when_MacArrayV1_l223_7) begin
                          _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[9 : 0];
                        end else begin
                          if(when_MacArrayV1_l224_7) begin
                            _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[10 : 1];
                          end else begin
                            if(when_MacArrayV1_l225_7) begin
                              _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[11 : 2];
                            end else begin
                              if(when_MacArrayV1_l226_7) begin
                                _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[12 : 3];
                              end else begin
                                if(when_MacArrayV1_l227_7) begin
                                  _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[13 : 4];
                                end else begin
                                  if(when_MacArrayV1_l228_7) begin
                                    _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[14 : 5];
                                  end else begin
                                    if(when_MacArrayV1_l229_7) begin
                                      _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[15 : 6];
                                    end else begin
                                      if(when_MacArrayV1_l230_7) begin
                                        _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[16 : 7];
                                      end else begin
                                        if(when_MacArrayV1_l231_7) begin
                                          _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[17 : 8];
                                        end else begin
                                          if(when_MacArrayV1_l232_7) begin
                                            _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[18 : 9];
                                          end else begin
                                            if(when_MacArrayV1_l233_7) begin
                                              _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[19 : 10];
                                            end else begin
                                              if(when_MacArrayV1_l234_7) begin
                                                _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[20 : 11];
                                              end else begin
                                                if(when_MacArrayV1_l235_7) begin
                                                  _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[21 : 12];
                                                end else begin
                                                  if(when_MacArrayV1_l236_7) begin
                                                    _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[22 : 13];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_7) begin
                                                      _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[23 : 14];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_7) begin
                                                        _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[24 : 15];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_7) begin
                                                          _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[25 : 16];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_7) begin
                                                            _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[26 : 17];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_7) begin
                                                              _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[27 : 18];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_7) begin
                                                                _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[28 : 19];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_7) begin
                                                                  _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[29 : 20];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_21 = _zz_when_MacArrayV1_l201_15[30 : 21];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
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
    _zz_when_MacArrayV1_l251_22 = 1'b0;
    if(when_MacArrayV1_l213_7) begin
      _zz_when_MacArrayV1_l251_22 = 1'b0;
    end else begin
      if(when_MacArrayV1_l214_7) begin
        _zz_when_MacArrayV1_l251_22 = 1'b0;
      end else begin
        if(when_MacArrayV1_l215_7) begin
          _zz_when_MacArrayV1_l251_22 = 1'b0;
        end else begin
          if(when_MacArrayV1_l216_7) begin
            _zz_when_MacArrayV1_l251_22 = 1'b0;
          end else begin
            if(when_MacArrayV1_l217_7) begin
              _zz_when_MacArrayV1_l251_22 = 1'b0;
            end else begin
              if(when_MacArrayV1_l218_7) begin
                _zz_when_MacArrayV1_l251_22 = 1'b0;
              end else begin
                if(when_MacArrayV1_l219_7) begin
                  _zz_when_MacArrayV1_l251_22 = 1'b0;
                end else begin
                  if(when_MacArrayV1_l220_7) begin
                    _zz_when_MacArrayV1_l251_22 = 1'b0;
                  end else begin
                    if(when_MacArrayV1_l221_7) begin
                      _zz_when_MacArrayV1_l251_22 = 1'b0;
                    end else begin
                      if(when_MacArrayV1_l222_7) begin
                        _zz_when_MacArrayV1_l251_22 = 1'b0;
                      end else begin
                        if(when_MacArrayV1_l223_7) begin
                          _zz_when_MacArrayV1_l251_22 = 1'b0;
                        end else begin
                          if(when_MacArrayV1_l224_7) begin
                            _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[0];
                          end else begin
                            if(when_MacArrayV1_l225_7) begin
                              _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[1];
                            end else begin
                              if(when_MacArrayV1_l226_7) begin
                                _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[2];
                              end else begin
                                if(when_MacArrayV1_l227_7) begin
                                  _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[3];
                                end else begin
                                  if(when_MacArrayV1_l228_7) begin
                                    _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[4];
                                  end else begin
                                    if(when_MacArrayV1_l229_7) begin
                                      _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[5];
                                    end else begin
                                      if(when_MacArrayV1_l230_7) begin
                                        _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[6];
                                      end else begin
                                        if(when_MacArrayV1_l231_7) begin
                                          _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[7];
                                        end else begin
                                          if(when_MacArrayV1_l232_7) begin
                                            _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[8];
                                          end else begin
                                            if(when_MacArrayV1_l233_7) begin
                                              _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[9];
                                            end else begin
                                              if(when_MacArrayV1_l234_7) begin
                                                _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[10];
                                              end else begin
                                                if(when_MacArrayV1_l235_7) begin
                                                  _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[11];
                                                end else begin
                                                  if(when_MacArrayV1_l236_7) begin
                                                    _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[12];
                                                  end else begin
                                                    if(when_MacArrayV1_l237_7) begin
                                                      _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[13];
                                                    end else begin
                                                      if(when_MacArrayV1_l238_7) begin
                                                        _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[14];
                                                      end else begin
                                                        if(when_MacArrayV1_l239_7) begin
                                                          _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[15];
                                                        end else begin
                                                          if(when_MacArrayV1_l240_7) begin
                                                            _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[16];
                                                          end else begin
                                                            if(when_MacArrayV1_l241_7) begin
                                                              _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[17];
                                                            end else begin
                                                              if(when_MacArrayV1_l242_7) begin
                                                                _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[18];
                                                              end else begin
                                                                if(when_MacArrayV1_l243_7) begin
                                                                  _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[19];
                                                                end else begin
                                                                  _zz_when_MacArrayV1_l251_22 = _zz_when_MacArrayV1_l201_15[20];
                                                                end
                                                              end
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_MacArrayV1_l213_7 = (_zz_when_MacArrayV1_l213_7 == 5'h0);
  assign when_MacArrayV1_l214_7 = (_zz_when_MacArrayV1_l213_7 == 5'h01);
  assign when_MacArrayV1_l215_7 = (_zz_when_MacArrayV1_l213_7 == 5'h02);
  assign when_MacArrayV1_l216_7 = (_zz_when_MacArrayV1_l213_7 == 5'h03);
  assign when_MacArrayV1_l217_7 = (_zz_when_MacArrayV1_l213_7 == 5'h04);
  assign when_MacArrayV1_l218_7 = (_zz_when_MacArrayV1_l213_7 == 5'h05);
  assign when_MacArrayV1_l219_7 = (_zz_when_MacArrayV1_l213_7 == 5'h06);
  assign when_MacArrayV1_l220_7 = (_zz_when_MacArrayV1_l213_7 == 5'h07);
  assign when_MacArrayV1_l221_7 = (_zz_when_MacArrayV1_l213_7 == 5'h08);
  assign when_MacArrayV1_l222_7 = (_zz_when_MacArrayV1_l213_7 == 5'h09);
  assign when_MacArrayV1_l223_7 = (_zz_when_MacArrayV1_l213_7 == 5'h0a);
  assign when_MacArrayV1_l224_7 = (_zz_when_MacArrayV1_l213_7 == 5'h0b);
  assign when_MacArrayV1_l225_7 = (_zz_when_MacArrayV1_l213_7 == 5'h0c);
  assign when_MacArrayV1_l226_7 = (_zz_when_MacArrayV1_l213_7 == 5'h0d);
  assign when_MacArrayV1_l227_7 = (_zz_when_MacArrayV1_l213_7 == 5'h0e);
  assign when_MacArrayV1_l228_7 = (_zz_when_MacArrayV1_l213_7 == 5'h0f);
  assign when_MacArrayV1_l229_7 = (_zz_when_MacArrayV1_l213_7 == 5'h10);
  assign when_MacArrayV1_l230_7 = (_zz_when_MacArrayV1_l213_7 == 5'h11);
  assign when_MacArrayV1_l231_7 = (_zz_when_MacArrayV1_l213_7 == 5'h12);
  assign when_MacArrayV1_l232_7 = (_zz_when_MacArrayV1_l213_7 == 5'h13);
  assign when_MacArrayV1_l233_7 = (_zz_when_MacArrayV1_l213_7 == 5'h14);
  assign when_MacArrayV1_l234_7 = (_zz_when_MacArrayV1_l213_7 == 5'h15);
  assign when_MacArrayV1_l235_7 = (_zz_when_MacArrayV1_l213_7 == 5'h16);
  assign when_MacArrayV1_l236_7 = (_zz_when_MacArrayV1_l213_7 == 5'h17);
  assign when_MacArrayV1_l237_7 = (_zz_when_MacArrayV1_l213_7 == 5'h18);
  assign when_MacArrayV1_l238_7 = (_zz_when_MacArrayV1_l213_7 == 5'h19);
  assign when_MacArrayV1_l239_7 = (_zz_when_MacArrayV1_l213_7 == 5'h1a);
  assign when_MacArrayV1_l240_7 = (_zz_when_MacArrayV1_l213_7 == 5'h1b);
  assign when_MacArrayV1_l241_7 = (_zz_when_MacArrayV1_l213_7 == 5'h1c);
  assign when_MacArrayV1_l242_7 = (_zz_when_MacArrayV1_l213_7 == 5'h1d);
  assign when_MacArrayV1_l243_7 = (_zz_when_MacArrayV1_l213_7 == 5'h1e);
  assign _zz_when_MacArrayV1_l251_23 = (_zz__zz_when_MacArrayV1_l251_23 + _zz__zz_when_MacArrayV1_l251_23_1);
  assign when_MacArrayV1_l251_7 = _zz_when_MacArrayV1_l251_23[10];
  assign _zz_when_MacArrayV1_l257_7 = (_zz__zz_when_MacArrayV1_l257_7 + _zz__zz_when_MacArrayV1_l257_7_2);
  always @(*) begin
    if(when_MacArrayV1_l251_7) begin
      _zz_when_Fp16Ops_l76_61 = 10'h0;
    end else begin
      _zz_when_Fp16Ops_l76_61 = _zz_when_MacArrayV1_l251_23[9 : 0];
    end
  end

  assign when_MacArrayV1_l257_7 = (7'h1f <= _zz_when_MacArrayV1_l257_7);
  assign when_MacArrayV1_l259_7 = (_zz_when_MacArrayV1_l257_7 == 7'h0);
  assign _zz_when_Fp16Ops_l76_62 = (((_zz_when_Fp16Ops_l76_60[14 : 10] == 5'h0) && (_zz_when_Fp16Ops_l76_60[9 : 0] != 10'h0)) ? {_zz_when_Fp16Ops_l76_60[15],15'h0} : _zz_when_Fp16Ops_l76_60);
  assign _zz_when_Fp16Ops_l76_63 = (((scale_regs_7[14 : 10] == 5'h0) && (scale_regs_7[9 : 0] != 10'h0)) ? {scale_regs_7[15],15'h0} : scale_regs_7);
  assign _zz_dequant_fp16_7_1 = (_zz_when_Fp16Ops_l76_62[15] ^ _zz_when_Fp16Ops_l76_63[15]);
  assign _zz_when_Fp16Ops_l78_60 = (_zz_when_Fp16Ops_l76_62[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_61 = (_zz_when_Fp16Ops_l76_63[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l78_62 = ((_zz_when_Fp16Ops_l76_62[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_62[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l78_63 = ((_zz_when_Fp16Ops_l76_63[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_63[9 : 0] == 10'h0));
  assign when_Fp16Ops_l76_15 = (((_zz_when_Fp16Ops_l76_62[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_62[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l76_63[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l76_63[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l76_15) begin
      _zz_dequant_fp16_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l78_15) begin
        _zz_dequant_fp16_7 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l80_15) begin
          _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l82_15) begin
            _zz_dequant_fp16_7 = {_zz_dequant_fp16_7_1,15'h0};
          end else begin
            if(when_Fp16Ops_l128_15) begin
              _zz_dequant_fp16_7 = {{_zz_dequant_fp16_7_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l130_15) begin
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
      _zz_dequant_fp16_7_2 = 10'h0;
    end else begin
      _zz_dequant_fp16_7_2 = _zz_when_Fp16Ops_l121_47[9 : 0];
    end
  end

  assign when_Fp16Ops_l128_15 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l128_15));
  assign when_Fp16Ops_l130_15 = ($signed(_zz_when_Fp16Ops_l128_15) <= $signed(8'h0));
  assign when_Fp16Ops_l78_15 = ((_zz_when_Fp16Ops_l78_62 && _zz_when_Fp16Ops_l78_61) || (_zz_when_Fp16Ops_l78_60 && _zz_when_Fp16Ops_l78_63));
  assign when_Fp16Ops_l80_15 = (_zz_when_Fp16Ops_l78_62 || _zz_when_Fp16Ops_l78_63);
  assign when_Fp16Ops_l82_15 = (_zz_when_Fp16Ops_l78_60 || _zz_when_Fp16Ops_l78_61);
  assign dequant_fp16_7 = _zz_dequant_fp16_7;
  assign when_MacArrayV1_l301 = (! io_accum);
  assign when_MacArrayV1_l315 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l318 = (fp_row_idx == 3'b000);
  assign _zz_when_Fp16Ops_l184_6 = (((accum_fp_0[14 : 10] == 5'h0) && (accum_fp_0[9 : 0] != 10'h0)) ? {accum_fp_0[15],15'h0} : accum_fp_0);
  assign _zz_when_Fp16Ops_l186_6 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
  assign _zz_when_Fp16Ops_l173_14 = _zz_when_Fp16Ops_l184_6[15];
  assign _zz_when_Fp16Ops_l173_15 = _zz_when_Fp16Ops_l186_6[15];
  assign _zz_when_Fp16Ops_l213_27 = _zz_when_Fp16Ops_l184_6[14 : 10];
  assign _zz_when_Fp16Ops_l213_28 = _zz_when_Fp16Ops_l186_6[14 : 10];
  assign when_Fp16Ops_l184_7 = (_zz_when_Fp16Ops_l184_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_7 = (_zz_when_Fp16Ops_l186_6[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_7 = ((_zz_when_Fp16Ops_l184_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_7 = ((_zz_when_Fp16Ops_l186_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_6[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_7 = (((_zz_when_Fp16Ops_l184_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_6[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_7) begin
      _zz_accum_fp_0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_7) begin
        if(when_Fp16Ops_l173_7) begin
          _zz_accum_fp_0 = 16'h7e00;
        end else begin
          _zz_accum_fp_0 = _zz_when_Fp16Ops_l184_6;
        end
      end else begin
        if(when_Fp16Ops_l178_7) begin
          _zz_accum_fp_0 = _zz_when_Fp16Ops_l184_6;
        end else begin
          if(when_Fp16Ops_l180_7) begin
            _zz_accum_fp_0 = _zz_when_Fp16Ops_l186_6;
          end else begin
            if(when_Fp16Ops_l182_7) begin
              _zz_accum_fp_0 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_7) begin
                _zz_accum_fp_0 = _zz_when_Fp16Ops_l186_6;
              end else begin
                if(when_Fp16Ops_l186_7) begin
                  _zz_accum_fp_0 = _zz_when_Fp16Ops_l184_6;
                end else begin
                  if(when_Fp16Ops_l232_7) begin
                    _zz_accum_fp_0 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_7) begin
                      _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l224_30,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_7) begin
                        _zz_accum_fp_0 = {_zz_when_Fp16Ops_l224_30,15'h0};
                      end else begin
                        _zz_accum_fp_0 = {{_zz_when_Fp16Ops_l224_30,_zz__zz_accum_fp_0},_zz_accum_fp_0_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_27 = {1'b1,_zz_when_Fp16Ops_l184_6[9 : 0]};
  assign _zz_when_Fp16Ops_l224_28 = {1'b1,_zz_when_Fp16Ops_l186_6[9 : 0]};
  assign _zz_when_Fp16Ops_l224_29 = ((_zz_when_Fp16Ops_l213_27 < _zz_when_Fp16Ops_l213_28) || ((_zz_when_Fp16Ops_l213_28 == _zz_when_Fp16Ops_l213_27) && (_zz_when_Fp16Ops_l224_27 < _zz_when_Fp16Ops_l224_28)));
  assign _zz_when_Fp16Ops_l224_30 = (_zz_when_Fp16Ops_l224_29 ? _zz_when_Fp16Ops_l173_15 : _zz_when_Fp16Ops_l173_14);
  assign _zz_when_Fp16Ops_l213_29 = (_zz_when_Fp16Ops_l224_29 ? _zz_when_Fp16Ops_l213_28 : _zz_when_Fp16Ops_l213_27);
  assign _zz_when_Fp16Ops_l213_30 = (_zz_when_Fp16Ops_l213_29 - (_zz_when_Fp16Ops_l224_29 ? _zz_when_Fp16Ops_l213_27 : _zz_when_Fp16Ops_l213_28));
  assign _zz_when_Fp16Ops_l232_21 = {(_zz_when_Fp16Ops_l224_29 ? _zz_when_Fp16Ops_l224_28 : _zz_when_Fp16Ops_l224_27),2'b00};
  assign when_Fp16Ops_l213_7 = (5'h0d <= _zz_when_Fp16Ops_l213_30);
  always @(*) begin
    if(when_Fp16Ops_l213_7) begin
      _zz_when_Fp16Ops_l232_22 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_22 = ({(_zz_when_Fp16Ops_l224_29 ? _zz_when_Fp16Ops_l224_27 : _zz_when_Fp16Ops_l224_28),2'b00} >>> _zz_when_Fp16Ops_l213_30);
    end
  end

  assign when_Fp16Ops_l224_7 = (_zz_when_Fp16Ops_l224_30 != (_zz_when_Fp16Ops_l224_29 ? _zz_when_Fp16Ops_l173_14 : _zz_when_Fp16Ops_l173_15));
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
  assign _zz_when_Fp16Ops_l304_6 = ($signed(_zz__zz_when_Fp16Ops_l304_6_1) + $signed(_zz__zz_when_Fp16Ops_l304_6_7));
  always @(*) begin
    if(when_Fp16Ops_l298_7) begin
      _zz_accum_fp_0_1 = 10'h0;
    end else begin
      _zz_accum_fp_0_1 = _zz_when_Fp16Ops_l298_15[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_7 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_6));
  assign when_Fp16Ops_l306_7 = ($signed(_zz_when_Fp16Ops_l304_6) <= $signed(8'h0));
  assign when_Fp16Ops_l172_7 = (when_Fp16Ops_l178_7 && when_Fp16Ops_l180_7);
  assign when_Fp16Ops_l182_7 = (when_Fp16Ops_l184_7 && when_Fp16Ops_l186_7);
  assign when_MacArrayV1_l318_1 = (fp_row_idx == 3'b001);
  assign _zz_when_Fp16Ops_l184_7 = (((accum_fp_1[14 : 10] == 5'h0) && (accum_fp_1[9 : 0] != 10'h0)) ? {accum_fp_1[15],15'h0} : accum_fp_1);
  assign _zz_when_Fp16Ops_l186_7 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
  assign _zz_when_Fp16Ops_l173_16 = _zz_when_Fp16Ops_l184_7[15];
  assign _zz_when_Fp16Ops_l173_17 = _zz_when_Fp16Ops_l186_7[15];
  assign _zz_when_Fp16Ops_l213_31 = _zz_when_Fp16Ops_l184_7[14 : 10];
  assign _zz_when_Fp16Ops_l213_32 = _zz_when_Fp16Ops_l186_7[14 : 10];
  assign when_Fp16Ops_l184_8 = (_zz_when_Fp16Ops_l184_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_8 = (_zz_when_Fp16Ops_l186_7[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_8 = ((_zz_when_Fp16Ops_l184_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_8 = ((_zz_when_Fp16Ops_l186_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_8 = (((_zz_when_Fp16Ops_l184_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_7[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_8) begin
      _zz_accum_fp_1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_8) begin
        if(when_Fp16Ops_l173_8) begin
          _zz_accum_fp_1 = 16'h7e00;
        end else begin
          _zz_accum_fp_1 = _zz_when_Fp16Ops_l184_7;
        end
      end else begin
        if(when_Fp16Ops_l178_8) begin
          _zz_accum_fp_1 = _zz_when_Fp16Ops_l184_7;
        end else begin
          if(when_Fp16Ops_l180_8) begin
            _zz_accum_fp_1 = _zz_when_Fp16Ops_l186_7;
          end else begin
            if(when_Fp16Ops_l182_8) begin
              _zz_accum_fp_1 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_8) begin
                _zz_accum_fp_1 = _zz_when_Fp16Ops_l186_7;
              end else begin
                if(when_Fp16Ops_l186_8) begin
                  _zz_accum_fp_1 = _zz_when_Fp16Ops_l184_7;
                end else begin
                  if(when_Fp16Ops_l232_8) begin
                    _zz_accum_fp_1 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_8) begin
                      _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l224_34,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_8) begin
                        _zz_accum_fp_1 = {_zz_when_Fp16Ops_l224_34,15'h0};
                      end else begin
                        _zz_accum_fp_1 = {{_zz_when_Fp16Ops_l224_34,_zz__zz_accum_fp_1},_zz_accum_fp_1_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_31 = {1'b1,_zz_when_Fp16Ops_l184_7[9 : 0]};
  assign _zz_when_Fp16Ops_l224_32 = {1'b1,_zz_when_Fp16Ops_l186_7[9 : 0]};
  assign _zz_when_Fp16Ops_l224_33 = ((_zz_when_Fp16Ops_l213_31 < _zz_when_Fp16Ops_l213_32) || ((_zz_when_Fp16Ops_l213_32 == _zz_when_Fp16Ops_l213_31) && (_zz_when_Fp16Ops_l224_31 < _zz_when_Fp16Ops_l224_32)));
  assign _zz_when_Fp16Ops_l224_34 = (_zz_when_Fp16Ops_l224_33 ? _zz_when_Fp16Ops_l173_17 : _zz_when_Fp16Ops_l173_16);
  assign _zz_when_Fp16Ops_l213_33 = (_zz_when_Fp16Ops_l224_33 ? _zz_when_Fp16Ops_l213_32 : _zz_when_Fp16Ops_l213_31);
  assign _zz_when_Fp16Ops_l213_34 = (_zz_when_Fp16Ops_l213_33 - (_zz_when_Fp16Ops_l224_33 ? _zz_when_Fp16Ops_l213_31 : _zz_when_Fp16Ops_l213_32));
  assign _zz_when_Fp16Ops_l232_24 = {(_zz_when_Fp16Ops_l224_33 ? _zz_when_Fp16Ops_l224_32 : _zz_when_Fp16Ops_l224_31),2'b00};
  assign when_Fp16Ops_l213_8 = (5'h0d <= _zz_when_Fp16Ops_l213_34);
  always @(*) begin
    if(when_Fp16Ops_l213_8) begin
      _zz_when_Fp16Ops_l232_25 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_25 = ({(_zz_when_Fp16Ops_l224_33 ? _zz_when_Fp16Ops_l224_31 : _zz_when_Fp16Ops_l224_32),2'b00} >>> _zz_when_Fp16Ops_l213_34);
    end
  end

  assign when_Fp16Ops_l224_8 = (_zz_when_Fp16Ops_l224_34 != (_zz_when_Fp16Ops_l224_33 ? _zz_when_Fp16Ops_l173_16 : _zz_when_Fp16Ops_l173_17));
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
  assign _zz_when_Fp16Ops_l304_7 = ($signed(_zz__zz_when_Fp16Ops_l304_7_1) + $signed(_zz__zz_when_Fp16Ops_l304_7_7));
  always @(*) begin
    if(when_Fp16Ops_l298_8) begin
      _zz_accum_fp_1_1 = 10'h0;
    end else begin
      _zz_accum_fp_1_1 = _zz_when_Fp16Ops_l298_17[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_8 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_7));
  assign when_Fp16Ops_l306_8 = ($signed(_zz_when_Fp16Ops_l304_7) <= $signed(8'h0));
  assign when_Fp16Ops_l172_8 = (when_Fp16Ops_l178_8 && when_Fp16Ops_l180_8);
  assign when_Fp16Ops_l182_8 = (when_Fp16Ops_l184_8 && when_Fp16Ops_l186_8);
  assign when_MacArrayV1_l318_2 = (fp_row_idx == 3'b010);
  assign _zz_when_Fp16Ops_l184_8 = (((accum_fp_2[14 : 10] == 5'h0) && (accum_fp_2[9 : 0] != 10'h0)) ? {accum_fp_2[15],15'h0} : accum_fp_2);
  assign _zz_when_Fp16Ops_l186_8 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
  assign _zz_when_Fp16Ops_l173_18 = _zz_when_Fp16Ops_l184_8[15];
  assign _zz_when_Fp16Ops_l173_19 = _zz_when_Fp16Ops_l186_8[15];
  assign _zz_when_Fp16Ops_l213_35 = _zz_when_Fp16Ops_l184_8[14 : 10];
  assign _zz_when_Fp16Ops_l213_36 = _zz_when_Fp16Ops_l186_8[14 : 10];
  assign when_Fp16Ops_l184_9 = (_zz_when_Fp16Ops_l184_8[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_9 = (_zz_when_Fp16Ops_l186_8[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_9 = ((_zz_when_Fp16Ops_l184_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_8[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_9 = ((_zz_when_Fp16Ops_l186_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_8[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_9 = (((_zz_when_Fp16Ops_l184_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_8[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_8[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_8[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_9) begin
      _zz_accum_fp_2 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_9) begin
        if(when_Fp16Ops_l173_9) begin
          _zz_accum_fp_2 = 16'h7e00;
        end else begin
          _zz_accum_fp_2 = _zz_when_Fp16Ops_l184_8;
        end
      end else begin
        if(when_Fp16Ops_l178_9) begin
          _zz_accum_fp_2 = _zz_when_Fp16Ops_l184_8;
        end else begin
          if(when_Fp16Ops_l180_9) begin
            _zz_accum_fp_2 = _zz_when_Fp16Ops_l186_8;
          end else begin
            if(when_Fp16Ops_l182_9) begin
              _zz_accum_fp_2 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_9) begin
                _zz_accum_fp_2 = _zz_when_Fp16Ops_l186_8;
              end else begin
                if(when_Fp16Ops_l186_9) begin
                  _zz_accum_fp_2 = _zz_when_Fp16Ops_l184_8;
                end else begin
                  if(when_Fp16Ops_l232_9) begin
                    _zz_accum_fp_2 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_9) begin
                      _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l224_38,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_9) begin
                        _zz_accum_fp_2 = {_zz_when_Fp16Ops_l224_38,15'h0};
                      end else begin
                        _zz_accum_fp_2 = {{_zz_when_Fp16Ops_l224_38,_zz__zz_accum_fp_2},_zz_accum_fp_2_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_35 = {1'b1,_zz_when_Fp16Ops_l184_8[9 : 0]};
  assign _zz_when_Fp16Ops_l224_36 = {1'b1,_zz_when_Fp16Ops_l186_8[9 : 0]};
  assign _zz_when_Fp16Ops_l224_37 = ((_zz_when_Fp16Ops_l213_35 < _zz_when_Fp16Ops_l213_36) || ((_zz_when_Fp16Ops_l213_36 == _zz_when_Fp16Ops_l213_35) && (_zz_when_Fp16Ops_l224_35 < _zz_when_Fp16Ops_l224_36)));
  assign _zz_when_Fp16Ops_l224_38 = (_zz_when_Fp16Ops_l224_37 ? _zz_when_Fp16Ops_l173_19 : _zz_when_Fp16Ops_l173_18);
  assign _zz_when_Fp16Ops_l213_37 = (_zz_when_Fp16Ops_l224_37 ? _zz_when_Fp16Ops_l213_36 : _zz_when_Fp16Ops_l213_35);
  assign _zz_when_Fp16Ops_l213_38 = (_zz_when_Fp16Ops_l213_37 - (_zz_when_Fp16Ops_l224_37 ? _zz_when_Fp16Ops_l213_35 : _zz_when_Fp16Ops_l213_36));
  assign _zz_when_Fp16Ops_l232_27 = {(_zz_when_Fp16Ops_l224_37 ? _zz_when_Fp16Ops_l224_36 : _zz_when_Fp16Ops_l224_35),2'b00};
  assign when_Fp16Ops_l213_9 = (5'h0d <= _zz_when_Fp16Ops_l213_38);
  always @(*) begin
    if(when_Fp16Ops_l213_9) begin
      _zz_when_Fp16Ops_l232_28 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_28 = ({(_zz_when_Fp16Ops_l224_37 ? _zz_when_Fp16Ops_l224_35 : _zz_when_Fp16Ops_l224_36),2'b00} >>> _zz_when_Fp16Ops_l213_38);
    end
  end

  assign when_Fp16Ops_l224_9 = (_zz_when_Fp16Ops_l224_38 != (_zz_when_Fp16Ops_l224_37 ? _zz_when_Fp16Ops_l173_18 : _zz_when_Fp16Ops_l173_19));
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
  assign _zz_when_Fp16Ops_l304_8 = ($signed(_zz__zz_when_Fp16Ops_l304_8_1) + $signed(_zz__zz_when_Fp16Ops_l304_8_7));
  always @(*) begin
    if(when_Fp16Ops_l298_9) begin
      _zz_accum_fp_2_1 = 10'h0;
    end else begin
      _zz_accum_fp_2_1 = _zz_when_Fp16Ops_l298_19[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_9 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_8));
  assign when_Fp16Ops_l306_9 = ($signed(_zz_when_Fp16Ops_l304_8) <= $signed(8'h0));
  assign when_Fp16Ops_l172_9 = (when_Fp16Ops_l178_9 && when_Fp16Ops_l180_9);
  assign when_Fp16Ops_l182_9 = (when_Fp16Ops_l184_9 && when_Fp16Ops_l186_9);
  assign when_MacArrayV1_l318_3 = (fp_row_idx == 3'b011);
  assign _zz_when_Fp16Ops_l184_9 = (((accum_fp_3[14 : 10] == 5'h0) && (accum_fp_3[9 : 0] != 10'h0)) ? {accum_fp_3[15],15'h0} : accum_fp_3);
  assign _zz_when_Fp16Ops_l186_9 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
  assign _zz_when_Fp16Ops_l173_20 = _zz_when_Fp16Ops_l184_9[15];
  assign _zz_when_Fp16Ops_l173_21 = _zz_when_Fp16Ops_l186_9[15];
  assign _zz_when_Fp16Ops_l213_39 = _zz_when_Fp16Ops_l184_9[14 : 10];
  assign _zz_when_Fp16Ops_l213_40 = _zz_when_Fp16Ops_l186_9[14 : 10];
  assign when_Fp16Ops_l184_10 = (_zz_when_Fp16Ops_l184_9[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_10 = (_zz_when_Fp16Ops_l186_9[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_10 = ((_zz_when_Fp16Ops_l184_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_10 = ((_zz_when_Fp16Ops_l186_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_9[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_10 = (((_zz_when_Fp16Ops_l184_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_9[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_9[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_9[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_10) begin
      _zz_accum_fp_3 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_10) begin
        if(when_Fp16Ops_l173_10) begin
          _zz_accum_fp_3 = 16'h7e00;
        end else begin
          _zz_accum_fp_3 = _zz_when_Fp16Ops_l184_9;
        end
      end else begin
        if(when_Fp16Ops_l178_10) begin
          _zz_accum_fp_3 = _zz_when_Fp16Ops_l184_9;
        end else begin
          if(when_Fp16Ops_l180_10) begin
            _zz_accum_fp_3 = _zz_when_Fp16Ops_l186_9;
          end else begin
            if(when_Fp16Ops_l182_10) begin
              _zz_accum_fp_3 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_10) begin
                _zz_accum_fp_3 = _zz_when_Fp16Ops_l186_9;
              end else begin
                if(when_Fp16Ops_l186_10) begin
                  _zz_accum_fp_3 = _zz_when_Fp16Ops_l184_9;
                end else begin
                  if(when_Fp16Ops_l232_10) begin
                    _zz_accum_fp_3 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_10) begin
                      _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l224_42,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_10) begin
                        _zz_accum_fp_3 = {_zz_when_Fp16Ops_l224_42,15'h0};
                      end else begin
                        _zz_accum_fp_3 = {{_zz_when_Fp16Ops_l224_42,_zz__zz_accum_fp_3},_zz_accum_fp_3_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_39 = {1'b1,_zz_when_Fp16Ops_l184_9[9 : 0]};
  assign _zz_when_Fp16Ops_l224_40 = {1'b1,_zz_when_Fp16Ops_l186_9[9 : 0]};
  assign _zz_when_Fp16Ops_l224_41 = ((_zz_when_Fp16Ops_l213_39 < _zz_when_Fp16Ops_l213_40) || ((_zz_when_Fp16Ops_l213_40 == _zz_when_Fp16Ops_l213_39) && (_zz_when_Fp16Ops_l224_39 < _zz_when_Fp16Ops_l224_40)));
  assign _zz_when_Fp16Ops_l224_42 = (_zz_when_Fp16Ops_l224_41 ? _zz_when_Fp16Ops_l173_21 : _zz_when_Fp16Ops_l173_20);
  assign _zz_when_Fp16Ops_l213_41 = (_zz_when_Fp16Ops_l224_41 ? _zz_when_Fp16Ops_l213_40 : _zz_when_Fp16Ops_l213_39);
  assign _zz_when_Fp16Ops_l213_42 = (_zz_when_Fp16Ops_l213_41 - (_zz_when_Fp16Ops_l224_41 ? _zz_when_Fp16Ops_l213_39 : _zz_when_Fp16Ops_l213_40));
  assign _zz_when_Fp16Ops_l232_30 = {(_zz_when_Fp16Ops_l224_41 ? _zz_when_Fp16Ops_l224_40 : _zz_when_Fp16Ops_l224_39),2'b00};
  assign when_Fp16Ops_l213_10 = (5'h0d <= _zz_when_Fp16Ops_l213_42);
  always @(*) begin
    if(when_Fp16Ops_l213_10) begin
      _zz_when_Fp16Ops_l232_31 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_31 = ({(_zz_when_Fp16Ops_l224_41 ? _zz_when_Fp16Ops_l224_39 : _zz_when_Fp16Ops_l224_40),2'b00} >>> _zz_when_Fp16Ops_l213_42);
    end
  end

  assign when_Fp16Ops_l224_10 = (_zz_when_Fp16Ops_l224_42 != (_zz_when_Fp16Ops_l224_41 ? _zz_when_Fp16Ops_l173_20 : _zz_when_Fp16Ops_l173_21));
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
  assign _zz_when_Fp16Ops_l304_9 = ($signed(_zz__zz_when_Fp16Ops_l304_9) + $signed(_zz__zz_when_Fp16Ops_l304_9_6));
  always @(*) begin
    if(when_Fp16Ops_l298_10) begin
      _zz_accum_fp_3_1 = 10'h0;
    end else begin
      _zz_accum_fp_3_1 = _zz_when_Fp16Ops_l298_21[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_10 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_9));
  assign when_Fp16Ops_l306_10 = ($signed(_zz_when_Fp16Ops_l304_9) <= $signed(8'h0));
  assign when_Fp16Ops_l172_10 = (when_Fp16Ops_l178_10 && when_Fp16Ops_l180_10);
  assign when_Fp16Ops_l182_10 = (when_Fp16Ops_l184_10 && when_Fp16Ops_l186_10);
  assign when_MacArrayV1_l318_4 = (fp_row_idx == 3'b100);
  assign _zz_when_Fp16Ops_l184_10 = (((accum_fp_4[14 : 10] == 5'h0) && (accum_fp_4[9 : 0] != 10'h0)) ? {accum_fp_4[15],15'h0} : accum_fp_4);
  assign _zz_when_Fp16Ops_l186_10 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
  assign _zz_when_Fp16Ops_l173_22 = _zz_when_Fp16Ops_l184_10[15];
  assign _zz_when_Fp16Ops_l173_23 = _zz_when_Fp16Ops_l186_10[15];
  assign _zz_when_Fp16Ops_l213_43 = _zz_when_Fp16Ops_l184_10[14 : 10];
  assign _zz_when_Fp16Ops_l213_44 = _zz_when_Fp16Ops_l186_10[14 : 10];
  assign when_Fp16Ops_l184_11 = (_zz_when_Fp16Ops_l184_10[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_11 = (_zz_when_Fp16Ops_l186_10[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_11 = ((_zz_when_Fp16Ops_l184_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_10[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_11 = ((_zz_when_Fp16Ops_l186_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_10[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_11 = (((_zz_when_Fp16Ops_l184_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_10[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_10[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_10[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_11) begin
      _zz_accum_fp_4 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_11) begin
        if(when_Fp16Ops_l173_11) begin
          _zz_accum_fp_4 = 16'h7e00;
        end else begin
          _zz_accum_fp_4 = _zz_when_Fp16Ops_l184_10;
        end
      end else begin
        if(when_Fp16Ops_l178_11) begin
          _zz_accum_fp_4 = _zz_when_Fp16Ops_l184_10;
        end else begin
          if(when_Fp16Ops_l180_11) begin
            _zz_accum_fp_4 = _zz_when_Fp16Ops_l186_10;
          end else begin
            if(when_Fp16Ops_l182_11) begin
              _zz_accum_fp_4 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_11) begin
                _zz_accum_fp_4 = _zz_when_Fp16Ops_l186_10;
              end else begin
                if(when_Fp16Ops_l186_11) begin
                  _zz_accum_fp_4 = _zz_when_Fp16Ops_l184_10;
                end else begin
                  if(when_Fp16Ops_l232_11) begin
                    _zz_accum_fp_4 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_11) begin
                      _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l224_46,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_11) begin
                        _zz_accum_fp_4 = {_zz_when_Fp16Ops_l224_46,15'h0};
                      end else begin
                        _zz_accum_fp_4 = {{_zz_when_Fp16Ops_l224_46,_zz__zz_accum_fp_4},_zz_accum_fp_4_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_43 = {1'b1,_zz_when_Fp16Ops_l184_10[9 : 0]};
  assign _zz_when_Fp16Ops_l224_44 = {1'b1,_zz_when_Fp16Ops_l186_10[9 : 0]};
  assign _zz_when_Fp16Ops_l224_45 = ((_zz_when_Fp16Ops_l213_43 < _zz_when_Fp16Ops_l213_44) || ((_zz_when_Fp16Ops_l213_44 == _zz_when_Fp16Ops_l213_43) && (_zz_when_Fp16Ops_l224_43 < _zz_when_Fp16Ops_l224_44)));
  assign _zz_when_Fp16Ops_l224_46 = (_zz_when_Fp16Ops_l224_45 ? _zz_when_Fp16Ops_l173_23 : _zz_when_Fp16Ops_l173_22);
  assign _zz_when_Fp16Ops_l213_45 = (_zz_when_Fp16Ops_l224_45 ? _zz_when_Fp16Ops_l213_44 : _zz_when_Fp16Ops_l213_43);
  assign _zz_when_Fp16Ops_l213_46 = (_zz_when_Fp16Ops_l213_45 - (_zz_when_Fp16Ops_l224_45 ? _zz_when_Fp16Ops_l213_43 : _zz_when_Fp16Ops_l213_44));
  assign _zz_when_Fp16Ops_l232_33 = {(_zz_when_Fp16Ops_l224_45 ? _zz_when_Fp16Ops_l224_44 : _zz_when_Fp16Ops_l224_43),2'b00};
  assign when_Fp16Ops_l213_11 = (5'h0d <= _zz_when_Fp16Ops_l213_46);
  always @(*) begin
    if(when_Fp16Ops_l213_11) begin
      _zz_when_Fp16Ops_l232_34 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_34 = ({(_zz_when_Fp16Ops_l224_45 ? _zz_when_Fp16Ops_l224_43 : _zz_when_Fp16Ops_l224_44),2'b00} >>> _zz_when_Fp16Ops_l213_46);
    end
  end

  assign when_Fp16Ops_l224_11 = (_zz_when_Fp16Ops_l224_46 != (_zz_when_Fp16Ops_l224_45 ? _zz_when_Fp16Ops_l173_22 : _zz_when_Fp16Ops_l173_23));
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
  assign _zz_when_Fp16Ops_l304_10 = ($signed(_zz__zz_when_Fp16Ops_l304_10) + $signed(_zz__zz_when_Fp16Ops_l304_10_6));
  always @(*) begin
    if(when_Fp16Ops_l298_11) begin
      _zz_accum_fp_4_1 = 10'h0;
    end else begin
      _zz_accum_fp_4_1 = _zz_when_Fp16Ops_l298_23[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_11 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_10));
  assign when_Fp16Ops_l306_11 = ($signed(_zz_when_Fp16Ops_l304_10) <= $signed(8'h0));
  assign when_Fp16Ops_l172_11 = (when_Fp16Ops_l178_11 && when_Fp16Ops_l180_11);
  assign when_Fp16Ops_l182_11 = (when_Fp16Ops_l184_11 && when_Fp16Ops_l186_11);
  assign when_MacArrayV1_l318_5 = (fp_row_idx == 3'b101);
  assign _zz_when_Fp16Ops_l184_11 = (((accum_fp_5[14 : 10] == 5'h0) && (accum_fp_5[9 : 0] != 10'h0)) ? {accum_fp_5[15],15'h0} : accum_fp_5);
  assign _zz_when_Fp16Ops_l186_11 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
  assign _zz_when_Fp16Ops_l173_24 = _zz_when_Fp16Ops_l184_11[15];
  assign _zz_when_Fp16Ops_l173_25 = _zz_when_Fp16Ops_l186_11[15];
  assign _zz_when_Fp16Ops_l213_47 = _zz_when_Fp16Ops_l184_11[14 : 10];
  assign _zz_when_Fp16Ops_l213_48 = _zz_when_Fp16Ops_l186_11[14 : 10];
  assign when_Fp16Ops_l184_12 = (_zz_when_Fp16Ops_l184_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_12 = (_zz_when_Fp16Ops_l186_11[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_12 = ((_zz_when_Fp16Ops_l184_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_12 = ((_zz_when_Fp16Ops_l186_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_11[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_12 = (((_zz_when_Fp16Ops_l184_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_11[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_11[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_11[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_12) begin
      _zz_accum_fp_5 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_12) begin
        if(when_Fp16Ops_l173_12) begin
          _zz_accum_fp_5 = 16'h7e00;
        end else begin
          _zz_accum_fp_5 = _zz_when_Fp16Ops_l184_11;
        end
      end else begin
        if(when_Fp16Ops_l178_12) begin
          _zz_accum_fp_5 = _zz_when_Fp16Ops_l184_11;
        end else begin
          if(when_Fp16Ops_l180_12) begin
            _zz_accum_fp_5 = _zz_when_Fp16Ops_l186_11;
          end else begin
            if(when_Fp16Ops_l182_12) begin
              _zz_accum_fp_5 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_12) begin
                _zz_accum_fp_5 = _zz_when_Fp16Ops_l186_11;
              end else begin
                if(when_Fp16Ops_l186_12) begin
                  _zz_accum_fp_5 = _zz_when_Fp16Ops_l184_11;
                end else begin
                  if(when_Fp16Ops_l232_12) begin
                    _zz_accum_fp_5 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_12) begin
                      _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l224_50,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_12) begin
                        _zz_accum_fp_5 = {_zz_when_Fp16Ops_l224_50,15'h0};
                      end else begin
                        _zz_accum_fp_5 = {{_zz_when_Fp16Ops_l224_50,_zz__zz_accum_fp_5},_zz_accum_fp_5_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_47 = {1'b1,_zz_when_Fp16Ops_l184_11[9 : 0]};
  assign _zz_when_Fp16Ops_l224_48 = {1'b1,_zz_when_Fp16Ops_l186_11[9 : 0]};
  assign _zz_when_Fp16Ops_l224_49 = ((_zz_when_Fp16Ops_l213_47 < _zz_when_Fp16Ops_l213_48) || ((_zz_when_Fp16Ops_l213_48 == _zz_when_Fp16Ops_l213_47) && (_zz_when_Fp16Ops_l224_47 < _zz_when_Fp16Ops_l224_48)));
  assign _zz_when_Fp16Ops_l224_50 = (_zz_when_Fp16Ops_l224_49 ? _zz_when_Fp16Ops_l173_25 : _zz_when_Fp16Ops_l173_24);
  assign _zz_when_Fp16Ops_l213_49 = (_zz_when_Fp16Ops_l224_49 ? _zz_when_Fp16Ops_l213_48 : _zz_when_Fp16Ops_l213_47);
  assign _zz_when_Fp16Ops_l213_50 = (_zz_when_Fp16Ops_l213_49 - (_zz_when_Fp16Ops_l224_49 ? _zz_when_Fp16Ops_l213_47 : _zz_when_Fp16Ops_l213_48));
  assign _zz_when_Fp16Ops_l232_36 = {(_zz_when_Fp16Ops_l224_49 ? _zz_when_Fp16Ops_l224_48 : _zz_when_Fp16Ops_l224_47),2'b00};
  assign when_Fp16Ops_l213_12 = (5'h0d <= _zz_when_Fp16Ops_l213_50);
  always @(*) begin
    if(when_Fp16Ops_l213_12) begin
      _zz_when_Fp16Ops_l232_37 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_37 = ({(_zz_when_Fp16Ops_l224_49 ? _zz_when_Fp16Ops_l224_47 : _zz_when_Fp16Ops_l224_48),2'b00} >>> _zz_when_Fp16Ops_l213_50);
    end
  end

  assign when_Fp16Ops_l224_12 = (_zz_when_Fp16Ops_l224_50 != (_zz_when_Fp16Ops_l224_49 ? _zz_when_Fp16Ops_l173_24 : _zz_when_Fp16Ops_l173_25));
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
  assign _zz_when_Fp16Ops_l304_11 = ($signed(_zz__zz_when_Fp16Ops_l304_11) + $signed(_zz__zz_when_Fp16Ops_l304_11_6));
  always @(*) begin
    if(when_Fp16Ops_l298_12) begin
      _zz_accum_fp_5_1 = 10'h0;
    end else begin
      _zz_accum_fp_5_1 = _zz_when_Fp16Ops_l298_25[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_12 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_11));
  assign when_Fp16Ops_l306_12 = ($signed(_zz_when_Fp16Ops_l304_11) <= $signed(8'h0));
  assign when_Fp16Ops_l172_12 = (when_Fp16Ops_l178_12 && when_Fp16Ops_l180_12);
  assign when_Fp16Ops_l182_12 = (when_Fp16Ops_l184_12 && when_Fp16Ops_l186_12);
  assign when_MacArrayV1_l318_6 = (fp_row_idx == 3'b110);
  assign _zz_when_Fp16Ops_l184_12 = (((accum_fp_6[14 : 10] == 5'h0) && (accum_fp_6[9 : 0] != 10'h0)) ? {accum_fp_6[15],15'h0} : accum_fp_6);
  assign _zz_when_Fp16Ops_l186_12 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
  assign _zz_when_Fp16Ops_l173_26 = _zz_when_Fp16Ops_l184_12[15];
  assign _zz_when_Fp16Ops_l173_27 = _zz_when_Fp16Ops_l186_12[15];
  assign _zz_when_Fp16Ops_l213_51 = _zz_when_Fp16Ops_l184_12[14 : 10];
  assign _zz_when_Fp16Ops_l213_52 = _zz_when_Fp16Ops_l186_12[14 : 10];
  assign when_Fp16Ops_l184_13 = (_zz_when_Fp16Ops_l184_12[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_13 = (_zz_when_Fp16Ops_l186_12[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_13 = ((_zz_when_Fp16Ops_l184_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_12[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_13 = ((_zz_when_Fp16Ops_l186_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_12[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_13 = (((_zz_when_Fp16Ops_l184_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_12[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_12[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_12[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_13) begin
      _zz_accum_fp_6 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_13) begin
        if(when_Fp16Ops_l173_13) begin
          _zz_accum_fp_6 = 16'h7e00;
        end else begin
          _zz_accum_fp_6 = _zz_when_Fp16Ops_l184_12;
        end
      end else begin
        if(when_Fp16Ops_l178_13) begin
          _zz_accum_fp_6 = _zz_when_Fp16Ops_l184_12;
        end else begin
          if(when_Fp16Ops_l180_13) begin
            _zz_accum_fp_6 = _zz_when_Fp16Ops_l186_12;
          end else begin
            if(when_Fp16Ops_l182_13) begin
              _zz_accum_fp_6 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_13) begin
                _zz_accum_fp_6 = _zz_when_Fp16Ops_l186_12;
              end else begin
                if(when_Fp16Ops_l186_13) begin
                  _zz_accum_fp_6 = _zz_when_Fp16Ops_l184_12;
                end else begin
                  if(when_Fp16Ops_l232_13) begin
                    _zz_accum_fp_6 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_13) begin
                      _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l224_54,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_13) begin
                        _zz_accum_fp_6 = {_zz_when_Fp16Ops_l224_54,15'h0};
                      end else begin
                        _zz_accum_fp_6 = {{_zz_when_Fp16Ops_l224_54,_zz__zz_accum_fp_6},_zz_accum_fp_6_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_51 = {1'b1,_zz_when_Fp16Ops_l184_12[9 : 0]};
  assign _zz_when_Fp16Ops_l224_52 = {1'b1,_zz_when_Fp16Ops_l186_12[9 : 0]};
  assign _zz_when_Fp16Ops_l224_53 = ((_zz_when_Fp16Ops_l213_51 < _zz_when_Fp16Ops_l213_52) || ((_zz_when_Fp16Ops_l213_52 == _zz_when_Fp16Ops_l213_51) && (_zz_when_Fp16Ops_l224_51 < _zz_when_Fp16Ops_l224_52)));
  assign _zz_when_Fp16Ops_l224_54 = (_zz_when_Fp16Ops_l224_53 ? _zz_when_Fp16Ops_l173_27 : _zz_when_Fp16Ops_l173_26);
  assign _zz_when_Fp16Ops_l213_53 = (_zz_when_Fp16Ops_l224_53 ? _zz_when_Fp16Ops_l213_52 : _zz_when_Fp16Ops_l213_51);
  assign _zz_when_Fp16Ops_l213_54 = (_zz_when_Fp16Ops_l213_53 - (_zz_when_Fp16Ops_l224_53 ? _zz_when_Fp16Ops_l213_51 : _zz_when_Fp16Ops_l213_52));
  assign _zz_when_Fp16Ops_l232_39 = {(_zz_when_Fp16Ops_l224_53 ? _zz_when_Fp16Ops_l224_52 : _zz_when_Fp16Ops_l224_51),2'b00};
  assign when_Fp16Ops_l213_13 = (5'h0d <= _zz_when_Fp16Ops_l213_54);
  always @(*) begin
    if(when_Fp16Ops_l213_13) begin
      _zz_when_Fp16Ops_l232_40 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_40 = ({(_zz_when_Fp16Ops_l224_53 ? _zz_when_Fp16Ops_l224_51 : _zz_when_Fp16Ops_l224_52),2'b00} >>> _zz_when_Fp16Ops_l213_54);
    end
  end

  assign when_Fp16Ops_l224_13 = (_zz_when_Fp16Ops_l224_54 != (_zz_when_Fp16Ops_l224_53 ? _zz_when_Fp16Ops_l173_26 : _zz_when_Fp16Ops_l173_27));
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
  assign _zz_when_Fp16Ops_l304_12 = ($signed(_zz__zz_when_Fp16Ops_l304_12) + $signed(_zz__zz_when_Fp16Ops_l304_12_6));
  always @(*) begin
    if(when_Fp16Ops_l298_13) begin
      _zz_accum_fp_6_1 = 10'h0;
    end else begin
      _zz_accum_fp_6_1 = _zz_when_Fp16Ops_l298_27[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_13 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_12));
  assign when_Fp16Ops_l306_13 = ($signed(_zz_when_Fp16Ops_l304_12) <= $signed(8'h0));
  assign when_Fp16Ops_l172_13 = (when_Fp16Ops_l178_13 && when_Fp16Ops_l180_13);
  assign when_Fp16Ops_l182_13 = (when_Fp16Ops_l184_13 && when_Fp16Ops_l186_13);
  assign when_MacArrayV1_l318_7 = (fp_row_idx == 3'b111);
  assign _zz_when_Fp16Ops_l184_13 = (((accum_fp_7[14 : 10] == 5'h0) && (accum_fp_7[9 : 0] != 10'h0)) ? {accum_fp_7[15],15'h0} : accum_fp_7);
  assign _zz_when_Fp16Ops_l186_13 = (((fp_dot_result[14 : 10] == 5'h0) && (fp_dot_result[9 : 0] != 10'h0)) ? {fp_dot_result[15],15'h0} : fp_dot_result);
  assign _zz_when_Fp16Ops_l173_28 = _zz_when_Fp16Ops_l184_13[15];
  assign _zz_when_Fp16Ops_l173_29 = _zz_when_Fp16Ops_l186_13[15];
  assign _zz_when_Fp16Ops_l213_55 = _zz_when_Fp16Ops_l184_13[14 : 10];
  assign _zz_when_Fp16Ops_l213_56 = _zz_when_Fp16Ops_l186_13[14 : 10];
  assign when_Fp16Ops_l184_14 = (_zz_when_Fp16Ops_l184_13[14 : 0] == 15'h0);
  assign when_Fp16Ops_l186_14 = (_zz_when_Fp16Ops_l186_13[14 : 0] == 15'h0);
  assign when_Fp16Ops_l178_14 = ((_zz_when_Fp16Ops_l184_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_13[9 : 0] == 10'h0));
  assign when_Fp16Ops_l180_14 = ((_zz_when_Fp16Ops_l186_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_13[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_14 = (((_zz_when_Fp16Ops_l184_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l184_13[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l186_13[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l186_13[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l170_14) begin
      _zz_accum_fp_7 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l172_14) begin
        if(when_Fp16Ops_l173_14) begin
          _zz_accum_fp_7 = 16'h7e00;
        end else begin
          _zz_accum_fp_7 = _zz_when_Fp16Ops_l184_13;
        end
      end else begin
        if(when_Fp16Ops_l178_14) begin
          _zz_accum_fp_7 = _zz_when_Fp16Ops_l184_13;
        end else begin
          if(when_Fp16Ops_l180_14) begin
            _zz_accum_fp_7 = _zz_when_Fp16Ops_l186_13;
          end else begin
            if(when_Fp16Ops_l182_14) begin
              _zz_accum_fp_7 = 16'h0;
            end else begin
              if(when_Fp16Ops_l184_14) begin
                _zz_accum_fp_7 = _zz_when_Fp16Ops_l186_13;
              end else begin
                if(when_Fp16Ops_l186_14) begin
                  _zz_accum_fp_7 = _zz_when_Fp16Ops_l184_13;
                end else begin
                  if(when_Fp16Ops_l232_14) begin
                    _zz_accum_fp_7 = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l304_14) begin
                      _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l224_58,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l306_14) begin
                        _zz_accum_fp_7 = {_zz_when_Fp16Ops_l224_58,15'h0};
                      end else begin
                        _zz_accum_fp_7 = {{_zz_when_Fp16Ops_l224_58,_zz__zz_accum_fp_7},_zz_accum_fp_7_1};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l224_55 = {1'b1,_zz_when_Fp16Ops_l184_13[9 : 0]};
  assign _zz_when_Fp16Ops_l224_56 = {1'b1,_zz_when_Fp16Ops_l186_13[9 : 0]};
  assign _zz_when_Fp16Ops_l224_57 = ((_zz_when_Fp16Ops_l213_55 < _zz_when_Fp16Ops_l213_56) || ((_zz_when_Fp16Ops_l213_56 == _zz_when_Fp16Ops_l213_55) && (_zz_when_Fp16Ops_l224_55 < _zz_when_Fp16Ops_l224_56)));
  assign _zz_when_Fp16Ops_l224_58 = (_zz_when_Fp16Ops_l224_57 ? _zz_when_Fp16Ops_l173_29 : _zz_when_Fp16Ops_l173_28);
  assign _zz_when_Fp16Ops_l213_57 = (_zz_when_Fp16Ops_l224_57 ? _zz_when_Fp16Ops_l213_56 : _zz_when_Fp16Ops_l213_55);
  assign _zz_when_Fp16Ops_l213_58 = (_zz_when_Fp16Ops_l213_57 - (_zz_when_Fp16Ops_l224_57 ? _zz_when_Fp16Ops_l213_55 : _zz_when_Fp16Ops_l213_56));
  assign _zz_when_Fp16Ops_l232_42 = {(_zz_when_Fp16Ops_l224_57 ? _zz_when_Fp16Ops_l224_56 : _zz_when_Fp16Ops_l224_55),2'b00};
  assign when_Fp16Ops_l213_14 = (5'h0d <= _zz_when_Fp16Ops_l213_58);
  always @(*) begin
    if(when_Fp16Ops_l213_14) begin
      _zz_when_Fp16Ops_l232_43 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l232_43 = ({(_zz_when_Fp16Ops_l224_57 ? _zz_when_Fp16Ops_l224_55 : _zz_when_Fp16Ops_l224_56),2'b00} >>> _zz_when_Fp16Ops_l213_58);
    end
  end

  assign when_Fp16Ops_l224_14 = (_zz_when_Fp16Ops_l224_58 != (_zz_when_Fp16Ops_l224_57 ? _zz_when_Fp16Ops_l173_28 : _zz_when_Fp16Ops_l173_29));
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
  assign _zz_when_Fp16Ops_l304_13 = ($signed(_zz__zz_when_Fp16Ops_l304_13) + $signed(_zz__zz_when_Fp16Ops_l304_13_6));
  always @(*) begin
    if(when_Fp16Ops_l298_14) begin
      _zz_accum_fp_7_1 = 10'h0;
    end else begin
      _zz_accum_fp_7_1 = _zz_when_Fp16Ops_l298_29[9 : 0];
    end
  end

  assign when_Fp16Ops_l304_14 = ($signed(8'h1f) <= $signed(_zz_when_Fp16Ops_l304_13));
  assign when_Fp16Ops_l306_14 = ($signed(_zz_when_Fp16Ops_l304_13) <= $signed(8'h0));
  assign when_Fp16Ops_l172_14 = (when_Fp16Ops_l178_14 && when_Fp16Ops_l180_14);
  assign when_Fp16Ops_l182_14 = (when_Fp16Ops_l184_14 && when_Fp16Ops_l186_14);
  assign when_MacArrayV1_l348 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l348_1 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l348_2 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l348_3 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l348_4 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l348_5 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l348_6 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l348_7 = (lat_mode == MODE_FP16);
  assign when_MacArrayV1_l355 = ((lat_mode == MODE_FP16) && (! lat_outmode));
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
            if(when_MacArrayV1_l301) begin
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
          if(when_MacArrayV1_l315) begin
            if(when_MacArrayV1_l318) begin
              accum_fp_0 <= _zz_accum_fp_0;
            end
            if(when_MacArrayV1_l318_1) begin
              accum_fp_1 <= _zz_accum_fp_1;
            end
            if(when_MacArrayV1_l318_2) begin
              accum_fp_2 <= _zz_accum_fp_2;
            end
            if(when_MacArrayV1_l318_3) begin
              accum_fp_3 <= _zz_accum_fp_3;
            end
            if(when_MacArrayV1_l318_4) begin
              accum_fp_4 <= _zz_accum_fp_4;
            end
            if(when_MacArrayV1_l318_5) begin
              accum_fp_5 <= _zz_accum_fp_5;
            end
            if(when_MacArrayV1_l318_6) begin
              accum_fp_6 <= _zz_accum_fp_6;
            end
            if(when_MacArrayV1_l318_7) begin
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
          if(when_MacArrayV1_l348) begin
            result_raw_reg_0 <= {16'h0,accum_fp_0};
          end else begin
            result_raw_reg_0 <= accum_int_0;
          end
          if(when_MacArrayV1_l348_1) begin
            result_raw_reg_1 <= {16'h0,accum_fp_1};
          end else begin
            result_raw_reg_1 <= accum_int_1;
          end
          if(when_MacArrayV1_l348_2) begin
            result_raw_reg_2 <= {16'h0,accum_fp_2};
          end else begin
            result_raw_reg_2 <= accum_int_2;
          end
          if(when_MacArrayV1_l348_3) begin
            result_raw_reg_3 <= {16'h0,accum_fp_3};
          end else begin
            result_raw_reg_3 <= accum_int_3;
          end
          if(when_MacArrayV1_l348_4) begin
            result_raw_reg_4 <= {16'h0,accum_fp_4};
          end else begin
            result_raw_reg_4 <= accum_int_4;
          end
          if(when_MacArrayV1_l348_5) begin
            result_raw_reg_5 <= {16'h0,accum_fp_5};
          end else begin
            result_raw_reg_5 <= accum_int_5;
          end
          if(when_MacArrayV1_l348_6) begin
            result_raw_reg_6 <= {16'h0,accum_fp_6};
          end else begin
            result_raw_reg_6 <= accum_int_6;
          end
          if(when_MacArrayV1_l348_7) begin
            result_raw_reg_7 <= {16'h0,accum_fp_7};
          end else begin
            result_raw_reg_7 <= accum_int_7;
          end
          if(when_MacArrayV1_l355) begin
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
