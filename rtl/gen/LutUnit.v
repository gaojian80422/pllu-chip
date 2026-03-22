// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : LutUnit
// Git hash  : 6764b6c0cfdde32d2ee12cdf7d0a255187965f2c

`timescale 1ns/1ps

module LutUnit (
  input  wire          io_load_en,
  input  wire [7:0]    io_load_addr,
  input  wire [15:0]   io_load_data,
  input  wire [15:0]   io_range_min,
  input  wire [15:0]   io_range_max,
  input  wire [15:0]   io_range_inv,
  input  wire          io_exec_en,
  input  wire [15:0]   io_exec_in,
  output wire          io_exec_done,
  output wire [15:0]   io_exec_out,
  input  wire          clk,
  input  wire          reset
);

  reg        [15:0]   ramMem_spinal_port1;
  reg        [15:0]   ramMem_spinal_port2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_2_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_2_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_2_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_1_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_1_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_1_3;
  wire       [7:0]    _zz__zz_c0_diff_5;
  wire       [7:0]    _zz__zz_c0_diff_5_1;
  wire       [7:0]    _zz__zz_c0_diff_5_2;
  wire       [7:0]    _zz__zz_c0_diff_5_3;
  wire       [7:0]    _zz__zz_c0_diff_5_4;
  wire       [7:0]    _zz__zz_c0_diff_5_5;
  wire       [7:0]    _zz__zz_c0_diff_5_6;
  wire       [7:0]    _zz__zz_c0_diff_5_7;
  wire       [0:0]    _zz__zz_c0_diff_5_8;
  wire       [4:0]    _zz_c0_diff_7;
  wire       [4:0]    _zz_c0_below_4;
  wire       [4:0]    _zz_c0_below_5;
  wire       [9:0]    _zz_c0_below_6;
  wire       [9:0]    _zz_c0_below_7;
  wire       [4:0]    _zz_c0_below_8;
  wire       [4:0]    _zz_c0_below_9;
  wire       [9:0]    _zz_c0_below_10;
  wire       [9:0]    _zz_c0_below_11;
  wire                _zz_c0_below_12;
  wire                _zz_c0_below_13;
  wire                _zz_c0_below_14;
  wire                _zz_c0_below_15;
  wire       [4:0]    _zz_c0_above_4;
  wire       [4:0]    _zz_c0_above_5;
  wire       [9:0]    _zz_c0_above_6;
  wire       [9:0]    _zz_c0_above_7;
  wire       [4:0]    _zz_c0_above_8;
  wire       [4:0]    _zz_c0_above_9;
  wire       [9:0]    _zz_c0_above_10;
  wire       [9:0]    _zz_c0_above_11;
  wire                _zz_c0_above_12;
  wire                _zz_c0_above_13;
  wire                _zz_c0_above_14;
  wire                _zz_c0_above_15;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_2_2;
  wire       [7:0]    _zz__zz_c0_norm_raw_1;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_1;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_2;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_3;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_4;
  wire       [4:0]    _zz__zz_c0_norm_raw_1_5;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_6;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_7;
  wire       [4:0]    _zz__zz_c0_norm_raw_1_8;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_9;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_10;
  wire       [0:0]    _zz__zz_c0_norm_raw_1_11;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_12;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_13;
  wire       [0:0]    _zz__zz_c0_norm_raw_1_14;
  wire       [4:0]    _zz_c0_norm_raw_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_5_2;
  wire       [7:0]    _zz__zz_c1_mapped_1;
  wire       [7:0]    _zz__zz_c1_mapped_1_1;
  wire       [7:0]    _zz__zz_c1_mapped_1_2;
  wire       [7:0]    _zz__zz_c1_mapped_1_3;
  wire       [7:0]    _zz__zz_c1_mapped_1_4;
  wire       [4:0]    _zz__zz_c1_mapped_1_5;
  wire       [7:0]    _zz__zz_c1_mapped_1_6;
  wire       [7:0]    _zz__zz_c1_mapped_1_7;
  wire       [4:0]    _zz__zz_c1_mapped_1_8;
  wire       [7:0]    _zz__zz_c1_mapped_1_9;
  wire       [7:0]    _zz__zz_c1_mapped_1_10;
  wire       [0:0]    _zz__zz_c1_mapped_1_11;
  wire       [7:0]    _zz__zz_c1_mapped_1_12;
  wire       [7:0]    _zz__zz_c1_mapped_1_13;
  wire       [0:0]    _zz__zz_c1_mapped_1_14;
  wire       [4:0]    _zz_c1_mapped_3;
  wire       [1:0]    _zz_c1_idx;
  wire       [2:0]    _zz_c1_idx_1;
  wire       [3:0]    _zz_c1_idx_2;
  wire       [4:0]    _zz_c1_idx_3;
  wire       [5:0]    _zz_c1_idx_4;
  wire       [6:0]    _zz_c1_idx_5;
  wire       [7:0]    _zz_c1_next_addr;
  wire       [4:0]    _zz_c1_frac_fp_2;
  wire       [4:0]    _zz_c1_frac_fp_3;
  wire                _zz_ramMem_port;
  wire                _zz_r2_base;
  wire                _zz_ramMem_port_1;
  wire                _zz_r2_next;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_5_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_5_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_3_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_3_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_3_3;
  wire       [7:0]    _zz__zz_c2_one_m_frac_5;
  wire       [7:0]    _zz__zz_c2_one_m_frac_5_1;
  wire       [7:0]    _zz__zz_c2_one_m_frac_5_2;
  wire       [7:0]    _zz__zz_c2_one_m_frac_5_3;
  wire       [7:0]    _zz__zz_c2_one_m_frac_5_4;
  wire       [7:0]    _zz__zz_c2_one_m_frac_5_5;
  wire       [7:0]    _zz__zz_c2_one_m_frac_5_6;
  wire       [7:0]    _zz__zz_c2_one_m_frac_5_7;
  wire       [0:0]    _zz__zz_c2_one_m_frac_5_8;
  wire       [4:0]    _zz_c2_one_m_frac_7;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_8;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_8_2;
  wire       [7:0]    _zz__zz_c2_term0_1;
  wire       [7:0]    _zz__zz_c2_term0_1_1;
  wire       [7:0]    _zz__zz_c2_term0_1_2;
  wire       [7:0]    _zz__zz_c2_term0_1_3;
  wire       [7:0]    _zz__zz_c2_term0_1_4;
  wire       [4:0]    _zz__zz_c2_term0_1_5;
  wire       [7:0]    _zz__zz_c2_term0_1_6;
  wire       [7:0]    _zz__zz_c2_term0_1_7;
  wire       [4:0]    _zz__zz_c2_term0_1_8;
  wire       [7:0]    _zz__zz_c2_term0_1_9;
  wire       [7:0]    _zz__zz_c2_term0_1_10;
  wire       [0:0]    _zz__zz_c2_term0_1_11;
  wire       [7:0]    _zz__zz_c2_term0_1_12;
  wire       [7:0]    _zz__zz_c2_term0_1_13;
  wire       [0:0]    _zz__zz_c2_term0_1_14;
  wire       [4:0]    _zz_c2_term0_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_11;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l125_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l125_11_2;
  wire       [7:0]    _zz__zz_c2_term1_1;
  wire       [7:0]    _zz__zz_c2_term1_1_1;
  wire       [7:0]    _zz__zz_c2_term1_1_2;
  wire       [7:0]    _zz__zz_c2_term1_1_3;
  wire       [7:0]    _zz__zz_c2_term1_1_4;
  wire       [4:0]    _zz__zz_c2_term1_1_5;
  wire       [7:0]    _zz__zz_c2_term1_1_6;
  wire       [7:0]    _zz__zz_c2_term1_1_7;
  wire       [4:0]    _zz__zz_c2_term1_1_8;
  wire       [7:0]    _zz__zz_c2_term1_1_9;
  wire       [7:0]    _zz__zz_c2_term1_1_10;
  wire       [0:0]    _zz__zz_c2_term1_1_11;
  wire       [7:0]    _zz__zz_c2_term1_1_12;
  wire       [7:0]    _zz__zz_c2_term1_1_13;
  wire       [0:0]    _zz__zz_c2_term1_1_14;
  wire       [4:0]    _zz_c2_term1_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_8;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_8_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_8_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l236_8_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l302_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l302_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l302_5_3;
  wire       [7:0]    _zz__zz_c2_interp_4;
  wire       [7:0]    _zz__zz_c2_interp_4_1;
  wire       [7:0]    _zz__zz_c2_interp_4_2;
  wire       [7:0]    _zz__zz_c2_interp_4_3;
  wire       [7:0]    _zz__zz_c2_interp_4_4;
  wire       [7:0]    _zz__zz_c2_interp_4_5;
  wire       [7:0]    _zz__zz_c2_interp_4_6;
  wire       [7:0]    _zz__zz_c2_interp_4_7;
  wire       [0:0]    _zz__zz_c2_interp_4_8;
  wire       [4:0]    _zz_c2_interp_6;
  reg                 _zz_1;
  reg        [15:0]   reg_rmin;
  reg        [15:0]   reg_rmax;
  reg        [15:0]   reg_rinv;
  wire                when_LutUnit_l67;
  wire       [15:0]   FP16_255;
  wire       [15:0]   FP16_ONE;
  wire       [15:0]   FP16_ZERO;
  wire       [15:0]   _zz_c0_diff;
  wire       [15:0]   _zz_c0_diff_1;
  wire       [15:0]   _zz_c0_diff_2;
  reg        [15:0]   c0_diff;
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
  wire                _zz_c0_diff_3;
  wire       [4:0]    _zz_c0_diff_4;
  wire       [4:0]    _zz_when_Fp16Ops_l217_2;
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
  wire       [7:0]    _zz_c0_diff_5;
  reg        [9:0]    _zz_c0_diff_6;
  wire                when_Fp16Ops_l308;
  wire                when_Fp16Ops_l310;
  wire                when_Fp16Ops_l176;
  wire                when_Fp16Ops_l186;
  wire                _zz_c0_below;
  wire                _zz_c0_below_1;
  wire       [14:0]   _zz_c0_below_2;
  wire       [14:0]   _zz_c0_below_3;
  wire                c0_below;
  wire                _zz_c0_above;
  wire                _zz_c0_above_1;
  wire       [14:0]   _zz_c0_above_2;
  wire       [14:0]   _zz_c0_above_3;
  wire                c0_above;
  wire       [15:0]   _zz_when_Fp16Ops_l80;
  wire       [15:0]   _zz_when_Fp16Ops_l80_1;
  reg        [15:0]   c0_norm_raw;
  wire                _zz_c0_norm_raw;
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
  wire       [7:0]    _zz_c0_norm_raw_1;
  reg        [9:0]    _zz_c0_norm_raw_2;
  wire                when_Fp16Ops_l132;
  wire                when_Fp16Ops_l134;
  wire                when_Fp16Ops_l82;
  wire                when_Fp16Ops_l84;
  wire                when_Fp16Ops_l86;
  reg        [15:0]   c0_norm;
  reg                 p0_valid;
  reg        [15:0]   p0_norm;
  reg                 p0_above;
  reg                 p0_clamped;
  wire       [15:0]   _zz_when_Fp16Ops_l80_2;
  wire       [15:0]   _zz_when_Fp16Ops_l80_3;
  reg        [15:0]   c1_mapped;
  wire                _zz_c1_mapped;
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
  wire       [7:0]    _zz_c1_mapped_1;
  reg        [9:0]    _zz_c1_mapped_2;
  wire                when_Fp16Ops_l132_1;
  wire                when_Fp16Ops_l134_1;
  wire                when_Fp16Ops_l82_1;
  wire                when_Fp16Ops_l84_1;
  wire                when_Fp16Ops_l86_1;
  wire       [4:0]    c1_exp_u;
  wire       [9:0]    c1_man_u;
  wire                c1_sign_b;
  wire       [10:0]   c1_full;
  reg        [7:0]    c1_idx;
  reg        [7:0]    c1_frac;
  wire                when_LutUnit_l140;
  wire       [4:0]    _zz_when_LutUnit_l149;
  wire                when_LutUnit_l149;
  wire                when_LutUnit_l150;
  wire                when_LutUnit_l151;
  wire                when_LutUnit_l152;
  wire                when_LutUnit_l153;
  wire                when_LutUnit_l154;
  wire                when_LutUnit_l155;
  wire                when_LutUnit_l156;
  wire       [4:0]    _zz_when_LutUnit_l160;
  wire                when_LutUnit_l160;
  wire                when_LutUnit_l163;
  wire                when_LutUnit_l166;
  wire                when_LutUnit_l169;
  wire                when_LutUnit_l172;
  wire                when_LutUnit_l175;
  wire                when_LutUnit_l178;
  wire                when_LutUnit_l143;
  wire                when_LutUnit_l146;
  wire       [7:0]    c1_base_addr;
  wire       [7:0]    c1_next_addr;
  reg        [15:0]   c1_frac_fp;
  wire                when_LutUnit_l193;
  reg        [2:0]    _zz_c1_frac_fp;
  wire                when_LutUnit_l198;
  wire                when_LutUnit_l199;
  wire                when_LutUnit_l200;
  wire                when_LutUnit_l201;
  wire                when_LutUnit_l202;
  wire                when_LutUnit_l203;
  wire                when_LutUnit_l204;
  reg        [9:0]    _zz_c1_frac_fp_1;
  wire                when_LutUnit_l209;
  wire                when_LutUnit_l210;
  wire                when_LutUnit_l211;
  wire                when_LutUnit_l212;
  wire                when_LutUnit_l213;
  wire                when_LutUnit_l214;
  wire                when_LutUnit_l215;
  wire       [15:0]   r2_base;
  wire       [15:0]   r2_next;
  reg                 p1_valid;
  reg        [15:0]   p1_frac_fp;
  reg                 p1_clamped;
  wire       [15:0]   _zz_c2_one_m_frac;
  wire       [15:0]   _zz_c2_one_m_frac_1;
  wire       [15:0]   _zz_c2_one_m_frac_2;
  reg        [15:0]   c2_one_m_frac;
  wire                _zz_when_Fp16Ops_l177_2;
  wire                _zz_when_Fp16Ops_l177_3;
  wire       [4:0]    _zz_when_Fp16Ops_l217_3;
  wire       [4:0]    _zz_when_Fp16Ops_l217_4;
  wire                when_Fp16Ops_l188_1;
  wire                when_Fp16Ops_l190_1;
  wire                when_Fp16Ops_l182_1;
  wire                when_Fp16Ops_l184_1;
  wire                when_Fp16Ops_l174_1;
  wire                when_Fp16Ops_l177_1;
  wire       [10:0]   _zz_when_Fp16Ops_l228_3;
  wire       [10:0]   _zz_when_Fp16Ops_l228_4;
  wire                _zz_when_Fp16Ops_l228_5;
  wire                _zz_c2_one_m_frac_3;
  wire       [4:0]    _zz_c2_one_m_frac_4;
  wire       [4:0]    _zz_when_Fp16Ops_l217_5;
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
  wire       [7:0]    _zz_c2_one_m_frac_5;
  reg        [9:0]    _zz_c2_one_m_frac_6;
  wire                when_Fp16Ops_l308_1;
  wire                when_Fp16Ops_l310_1;
  wire                when_Fp16Ops_l176_1;
  wire                when_Fp16Ops_l186_1;
  wire       [15:0]   _zz_when_Fp16Ops_l80_4;
  wire       [15:0]   _zz_when_Fp16Ops_l80_5;
  reg        [15:0]   c2_term0;
  wire                _zz_c2_term0;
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
  wire       [7:0]    _zz_c2_term0_1;
  reg        [9:0]    _zz_c2_term0_2;
  wire                when_Fp16Ops_l132_2;
  wire                when_Fp16Ops_l134_2;
  wire                when_Fp16Ops_l82_2;
  wire                when_Fp16Ops_l84_2;
  wire                when_Fp16Ops_l86_2;
  wire       [15:0]   _zz_when_Fp16Ops_l80_6;
  wire       [15:0]   _zz_when_Fp16Ops_l80_7;
  reg        [15:0]   c2_term1;
  wire                _zz_c2_term1;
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
  wire       [7:0]    _zz_c2_term1_1;
  reg        [9:0]    _zz_c2_term1_2;
  wire                when_Fp16Ops_l132_3;
  wire                when_Fp16Ops_l134_3;
  wire                when_Fp16Ops_l82_3;
  wire                when_Fp16Ops_l84_3;
  wire                when_Fp16Ops_l86_3;
  wire       [15:0]   _zz_c2_interp;
  wire       [15:0]   _zz_c2_interp_1;
  reg        [15:0]   c2_interp;
  wire                _zz_when_Fp16Ops_l177_4;
  wire                _zz_when_Fp16Ops_l177_5;
  wire       [4:0]    _zz_when_Fp16Ops_l217_6;
  wire       [4:0]    _zz_when_Fp16Ops_l217_7;
  wire                when_Fp16Ops_l188_2;
  wire                when_Fp16Ops_l190_2;
  wire                when_Fp16Ops_l182_2;
  wire                when_Fp16Ops_l184_2;
  wire                when_Fp16Ops_l174_2;
  wire                when_Fp16Ops_l177_2;
  wire       [10:0]   _zz_when_Fp16Ops_l228_6;
  wire       [10:0]   _zz_when_Fp16Ops_l228_7;
  wire                _zz_when_Fp16Ops_l228_8;
  wire                _zz_c2_interp_2;
  wire       [4:0]    _zz_c2_interp_3;
  wire       [4:0]    _zz_when_Fp16Ops_l217_8;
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
  wire       [7:0]    _zz_c2_interp_4;
  reg        [9:0]    _zz_c2_interp_5;
  wire                when_Fp16Ops_l308_2;
  wire                when_Fp16Ops_l310_2;
  wire                when_Fp16Ops_l176_2;
  wire                when_Fp16Ops_l186_2;
  wire       [15:0]   c2_out;
  reg [15:0] ramMem [0:255];

  assign _zz__zz_when_Fp16Ops_l236_2 = {1'd0, _zz_when_Fp16Ops_l236};
  assign _zz__zz_when_Fp16Ops_l236_2_1 = {1'd0, _zz_when_Fp16Ops_l236_1};
  assign _zz__zz_when_Fp16Ops_l236_2_2 = {1'd0, _zz_when_Fp16Ops_l236};
  assign _zz__zz_when_Fp16Ops_l236_2_3 = {1'd0, _zz_when_Fp16Ops_l236_1};
  assign _zz__zz_when_Fp16Ops_l302_1_1 = _zz_when_Fp16Ops_l302[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_1 = {1'd0, _zz__zz_when_Fp16Ops_l302_1_1};
  assign _zz__zz_when_Fp16Ops_l302_1_3 = _zz_when_Fp16Ops_l302[1];
  assign _zz__zz_when_Fp16Ops_l302_1_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_1_3};
  assign _zz__zz_c0_diff_5 = ($signed(_zz__zz_c0_diff_5_1) - $signed(8'h0c));
  assign _zz__zz_c0_diff_5_1 = ($signed(_zz__zz_c0_diff_5_2) + $signed(_zz__zz_c0_diff_5_4));
  assign _zz__zz_c0_diff_5_2 = _zz__zz_c0_diff_5_3;
  assign _zz__zz_c0_diff_5_3 = {3'd0, _zz_c0_diff_4};
  assign _zz__zz_c0_diff_5_4 = _zz__zz_c0_diff_5_5;
  assign _zz__zz_c0_diff_5_5 = {4'd0, switch_Fp16Ops_l276};
  assign _zz__zz_c0_diff_5_6 = _zz__zz_c0_diff_5_7;
  assign _zz__zz_c0_diff_5_8 = when_Fp16Ops_l302;
  assign _zz__zz_c0_diff_5_7 = {7'd0, _zz__zz_c0_diff_5_8};
  assign _zz_c0_diff_7 = _zz_c0_diff_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_2 = {1'd0, _zz_when_Fp16Ops_l125};
  assign _zz__zz_when_Fp16Ops_l125_2_2 = _zz_when_Fp16Ops_l125_1;
  assign _zz__zz_when_Fp16Ops_l125_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_2_2};
  assign _zz__zz_c0_norm_raw_1 = ($signed(_zz__zz_c0_norm_raw_1_1) + $signed(_zz__zz_c0_norm_raw_1_9));
  assign _zz__zz_c0_norm_raw_1_1 = ($signed(_zz__zz_c0_norm_raw_1_2) - $signed(8'h0f));
  assign _zz__zz_c0_norm_raw_1_2 = ($signed(_zz__zz_c0_norm_raw_1_3) + $signed(_zz__zz_c0_norm_raw_1_6));
  assign _zz__zz_c0_norm_raw_1_3 = _zz__zz_c0_norm_raw_1_4;
  assign _zz__zz_c0_norm_raw_1_5 = _zz_when_Fp16Ops_l80[14 : 10];
  assign _zz__zz_c0_norm_raw_1_4 = {3'd0, _zz__zz_c0_norm_raw_1_5};
  assign _zz__zz_c0_norm_raw_1_6 = _zz__zz_c0_norm_raw_1_7;
  assign _zz__zz_c0_norm_raw_1_8 = _zz_when_Fp16Ops_l80_1[14 : 10];
  assign _zz__zz_c0_norm_raw_1_7 = {3'd0, _zz__zz_c0_norm_raw_1_8};
  assign _zz__zz_c0_norm_raw_1_9 = _zz__zz_c0_norm_raw_1_10;
  assign _zz__zz_c0_norm_raw_1_11 = when_Fp16Ops_l112;
  assign _zz__zz_c0_norm_raw_1_10 = {7'd0, _zz__zz_c0_norm_raw_1_11};
  assign _zz__zz_c0_norm_raw_1_12 = _zz__zz_c0_norm_raw_1_13;
  assign _zz__zz_c0_norm_raw_1_14 = when_Fp16Ops_l125;
  assign _zz__zz_c0_norm_raw_1_13 = {7'd0, _zz__zz_c0_norm_raw_1_14};
  assign _zz_c0_norm_raw_3 = _zz_c0_norm_raw_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_5 = {1'd0, _zz_when_Fp16Ops_l125_3};
  assign _zz__zz_when_Fp16Ops_l125_5_2 = _zz_when_Fp16Ops_l125_4;
  assign _zz__zz_when_Fp16Ops_l125_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_5_2};
  assign _zz__zz_c1_mapped_1 = ($signed(_zz__zz_c1_mapped_1_1) + $signed(_zz__zz_c1_mapped_1_9));
  assign _zz__zz_c1_mapped_1_1 = ($signed(_zz__zz_c1_mapped_1_2) - $signed(8'h0f));
  assign _zz__zz_c1_mapped_1_2 = ($signed(_zz__zz_c1_mapped_1_3) + $signed(_zz__zz_c1_mapped_1_6));
  assign _zz__zz_c1_mapped_1_3 = _zz__zz_c1_mapped_1_4;
  assign _zz__zz_c1_mapped_1_5 = _zz_when_Fp16Ops_l80_2[14 : 10];
  assign _zz__zz_c1_mapped_1_4 = {3'd0, _zz__zz_c1_mapped_1_5};
  assign _zz__zz_c1_mapped_1_6 = _zz__zz_c1_mapped_1_7;
  assign _zz__zz_c1_mapped_1_8 = _zz_when_Fp16Ops_l80_3[14 : 10];
  assign _zz__zz_c1_mapped_1_7 = {3'd0, _zz__zz_c1_mapped_1_8};
  assign _zz__zz_c1_mapped_1_9 = _zz__zz_c1_mapped_1_10;
  assign _zz__zz_c1_mapped_1_11 = when_Fp16Ops_l112_1;
  assign _zz__zz_c1_mapped_1_10 = {7'd0, _zz__zz_c1_mapped_1_11};
  assign _zz__zz_c1_mapped_1_12 = _zz__zz_c1_mapped_1_13;
  assign _zz__zz_c1_mapped_1_14 = when_Fp16Ops_l125_1;
  assign _zz__zz_c1_mapped_1_13 = {7'd0, _zz__zz_c1_mapped_1_14};
  assign _zz_c1_mapped_3 = _zz_c1_mapped_1[4 : 0];
  assign _zz_c1_idx = c1_full[10 : 9];
  assign _zz_c1_idx_1 = c1_full[10 : 8];
  assign _zz_c1_idx_2 = c1_full[10 : 7];
  assign _zz_c1_idx_3 = c1_full[10 : 6];
  assign _zz_c1_idx_4 = c1_full[10 : 5];
  assign _zz_c1_idx_5 = c1_full[10 : 4];
  assign _zz_c1_next_addr = (c1_base_addr + 8'h01);
  assign _zz_c1_frac_fp_2 = (_zz_c1_frac_fp_3 + 5'h07);
  assign _zz_c1_frac_fp_3 = {2'd0, _zz_c1_frac_fp};
  assign _zz__zz_when_Fp16Ops_l236_5 = {1'd0, _zz_when_Fp16Ops_l236_3};
  assign _zz__zz_when_Fp16Ops_l236_5_1 = {1'd0, _zz_when_Fp16Ops_l236_4};
  assign _zz__zz_when_Fp16Ops_l236_5_2 = {1'd0, _zz_when_Fp16Ops_l236_3};
  assign _zz__zz_when_Fp16Ops_l236_5_3 = {1'd0, _zz_when_Fp16Ops_l236_4};
  assign _zz__zz_when_Fp16Ops_l302_3_1 = _zz_when_Fp16Ops_l302_2[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_3 = {1'd0, _zz__zz_when_Fp16Ops_l302_3_1};
  assign _zz__zz_when_Fp16Ops_l302_3_3 = _zz_when_Fp16Ops_l302_2[1];
  assign _zz__zz_when_Fp16Ops_l302_3_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_3_3};
  assign _zz__zz_c2_one_m_frac_5 = ($signed(_zz__zz_c2_one_m_frac_5_1) - $signed(8'h0c));
  assign _zz__zz_c2_one_m_frac_5_1 = ($signed(_zz__zz_c2_one_m_frac_5_2) + $signed(_zz__zz_c2_one_m_frac_5_4));
  assign _zz__zz_c2_one_m_frac_5_2 = _zz__zz_c2_one_m_frac_5_3;
  assign _zz__zz_c2_one_m_frac_5_3 = {3'd0, _zz_c2_one_m_frac_4};
  assign _zz__zz_c2_one_m_frac_5_4 = _zz__zz_c2_one_m_frac_5_5;
  assign _zz__zz_c2_one_m_frac_5_5 = {4'd0, switch_Fp16Ops_l276_1};
  assign _zz__zz_c2_one_m_frac_5_6 = _zz__zz_c2_one_m_frac_5_7;
  assign _zz__zz_c2_one_m_frac_5_8 = when_Fp16Ops_l302_1;
  assign _zz__zz_c2_one_m_frac_5_7 = {7'd0, _zz__zz_c2_one_m_frac_5_8};
  assign _zz_c2_one_m_frac_7 = _zz_c2_one_m_frac_5[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_8 = {1'd0, _zz_when_Fp16Ops_l125_6};
  assign _zz__zz_when_Fp16Ops_l125_8_2 = _zz_when_Fp16Ops_l125_7;
  assign _zz__zz_when_Fp16Ops_l125_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_8_2};
  assign _zz__zz_c2_term0_1 = ($signed(_zz__zz_c2_term0_1_1) + $signed(_zz__zz_c2_term0_1_9));
  assign _zz__zz_c2_term0_1_1 = ($signed(_zz__zz_c2_term0_1_2) - $signed(8'h0f));
  assign _zz__zz_c2_term0_1_2 = ($signed(_zz__zz_c2_term0_1_3) + $signed(_zz__zz_c2_term0_1_6));
  assign _zz__zz_c2_term0_1_3 = _zz__zz_c2_term0_1_4;
  assign _zz__zz_c2_term0_1_5 = _zz_when_Fp16Ops_l80_4[14 : 10];
  assign _zz__zz_c2_term0_1_4 = {3'd0, _zz__zz_c2_term0_1_5};
  assign _zz__zz_c2_term0_1_6 = _zz__zz_c2_term0_1_7;
  assign _zz__zz_c2_term0_1_8 = _zz_when_Fp16Ops_l80_5[14 : 10];
  assign _zz__zz_c2_term0_1_7 = {3'd0, _zz__zz_c2_term0_1_8};
  assign _zz__zz_c2_term0_1_9 = _zz__zz_c2_term0_1_10;
  assign _zz__zz_c2_term0_1_11 = when_Fp16Ops_l112_2;
  assign _zz__zz_c2_term0_1_10 = {7'd0, _zz__zz_c2_term0_1_11};
  assign _zz__zz_c2_term0_1_12 = _zz__zz_c2_term0_1_13;
  assign _zz__zz_c2_term0_1_14 = when_Fp16Ops_l125_2;
  assign _zz__zz_c2_term0_1_13 = {7'd0, _zz__zz_c2_term0_1_14};
  assign _zz_c2_term0_3 = _zz_c2_term0_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l125_11 = {1'd0, _zz_when_Fp16Ops_l125_9};
  assign _zz__zz_when_Fp16Ops_l125_11_2 = _zz_when_Fp16Ops_l125_10;
  assign _zz__zz_when_Fp16Ops_l125_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l125_11_2};
  assign _zz__zz_c2_term1_1 = ($signed(_zz__zz_c2_term1_1_1) + $signed(_zz__zz_c2_term1_1_9));
  assign _zz__zz_c2_term1_1_1 = ($signed(_zz__zz_c2_term1_1_2) - $signed(8'h0f));
  assign _zz__zz_c2_term1_1_2 = ($signed(_zz__zz_c2_term1_1_3) + $signed(_zz__zz_c2_term1_1_6));
  assign _zz__zz_c2_term1_1_3 = _zz__zz_c2_term1_1_4;
  assign _zz__zz_c2_term1_1_5 = _zz_when_Fp16Ops_l80_6[14 : 10];
  assign _zz__zz_c2_term1_1_4 = {3'd0, _zz__zz_c2_term1_1_5};
  assign _zz__zz_c2_term1_1_6 = _zz__zz_c2_term1_1_7;
  assign _zz__zz_c2_term1_1_8 = _zz_when_Fp16Ops_l80_7[14 : 10];
  assign _zz__zz_c2_term1_1_7 = {3'd0, _zz__zz_c2_term1_1_8};
  assign _zz__zz_c2_term1_1_9 = _zz__zz_c2_term1_1_10;
  assign _zz__zz_c2_term1_1_11 = when_Fp16Ops_l112_3;
  assign _zz__zz_c2_term1_1_10 = {7'd0, _zz__zz_c2_term1_1_11};
  assign _zz__zz_c2_term1_1_12 = _zz__zz_c2_term1_1_13;
  assign _zz__zz_c2_term1_1_14 = when_Fp16Ops_l125_3;
  assign _zz__zz_c2_term1_1_13 = {7'd0, _zz__zz_c2_term1_1_14};
  assign _zz_c2_term1_3 = _zz_c2_term1_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l236_8 = {1'd0, _zz_when_Fp16Ops_l236_6};
  assign _zz__zz_when_Fp16Ops_l236_8_1 = {1'd0, _zz_when_Fp16Ops_l236_7};
  assign _zz__zz_when_Fp16Ops_l236_8_2 = {1'd0, _zz_when_Fp16Ops_l236_6};
  assign _zz__zz_when_Fp16Ops_l236_8_3 = {1'd0, _zz_when_Fp16Ops_l236_7};
  assign _zz__zz_when_Fp16Ops_l302_5_1 = _zz_when_Fp16Ops_l302_4[11 : 2];
  assign _zz__zz_when_Fp16Ops_l302_5 = {1'd0, _zz__zz_when_Fp16Ops_l302_5_1};
  assign _zz__zz_when_Fp16Ops_l302_5_3 = _zz_when_Fp16Ops_l302_4[1];
  assign _zz__zz_when_Fp16Ops_l302_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l302_5_3};
  assign _zz__zz_c2_interp_4 = ($signed(_zz__zz_c2_interp_4_1) - $signed(8'h0c));
  assign _zz__zz_c2_interp_4_1 = ($signed(_zz__zz_c2_interp_4_2) + $signed(_zz__zz_c2_interp_4_4));
  assign _zz__zz_c2_interp_4_2 = _zz__zz_c2_interp_4_3;
  assign _zz__zz_c2_interp_4_3 = {3'd0, _zz_c2_interp_3};
  assign _zz__zz_c2_interp_4_4 = _zz__zz_c2_interp_4_5;
  assign _zz__zz_c2_interp_4_5 = {4'd0, switch_Fp16Ops_l276_2};
  assign _zz__zz_c2_interp_4_6 = _zz__zz_c2_interp_4_7;
  assign _zz__zz_c2_interp_4_8 = when_Fp16Ops_l302_2;
  assign _zz__zz_c2_interp_4_7 = {7'd0, _zz__zz_c2_interp_4_8};
  assign _zz_c2_interp_6 = _zz_c2_interp_4[4 : 0];
  assign _zz_r2_base = 1'b1;
  assign _zz_r2_next = 1'b1;
  assign _zz_c0_below_4 = reg_rmin[14 : 10];
  assign _zz_c0_below_5 = 5'h1f;
  assign _zz_c0_below_6 = reg_rmin[9 : 0];
  assign _zz_c0_below_7 = 10'h0;
  assign _zz_c0_below_8 = io_exec_in[14 : 10];
  assign _zz_c0_below_9 = 5'h1f;
  assign _zz_c0_below_10 = io_exec_in[9 : 0];
  assign _zz_c0_below_11 = 10'h0;
  assign _zz_c0_below_12 = ((! _zz_c0_below) && _zz_c0_below_1);
  assign _zz_c0_below_13 = (! ((reg_rmin[14 : 0] == 15'h0) && (io_exec_in[14 : 0] == 15'h0)));
  assign _zz_c0_below_14 = ((! _zz_c0_below) && (! _zz_c0_below_1));
  assign _zz_c0_below_15 = (_zz_c0_below_3 < _zz_c0_below_2);
  assign _zz_c0_above_4 = io_exec_in[14 : 10];
  assign _zz_c0_above_5 = 5'h1f;
  assign _zz_c0_above_6 = io_exec_in[9 : 0];
  assign _zz_c0_above_7 = 10'h0;
  assign _zz_c0_above_8 = reg_rmax[14 : 10];
  assign _zz_c0_above_9 = 5'h1f;
  assign _zz_c0_above_10 = reg_rmax[9 : 0];
  assign _zz_c0_above_11 = 10'h0;
  assign _zz_c0_above_12 = ((! _zz_c0_above) && _zz_c0_above_1);
  assign _zz_c0_above_13 = (! ((io_exec_in[14 : 0] == 15'h0) && (reg_rmax[14 : 0] == 15'h0)));
  assign _zz_c0_above_14 = ((! _zz_c0_above) && (! _zz_c0_above_1));
  assign _zz_c0_above_15 = (_zz_c0_above_3 < _zz_c0_above_2);
  always @(posedge clk) begin
    if(_zz_1) begin
      ramMem[io_load_addr] <= io_load_data;
    end
  end

  always @(posedge clk) begin
    if(_zz_r2_base) begin
      ramMem_spinal_port1 <= ramMem[c1_base_addr];
    end
  end

  always @(posedge clk) begin
    if(_zz_r2_next) begin
      ramMem_spinal_port2 <= ramMem[c1_next_addr];
    end
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(io_load_en) begin
      _zz_1 = 1'b1;
    end
  end

  assign when_LutUnit_l67 = (io_load_en && (io_load_addr == 8'h0));
  assign FP16_255 = 16'h5bf8;
  assign FP16_ONE = 16'h3c00;
  assign FP16_ZERO = 16'h0;
  assign _zz_c0_diff = {(! reg_rmin[15]),reg_rmin[14 : 0]};
  assign _zz_c0_diff_1 = (((io_exec_in[14 : 10] == 5'h0) && (io_exec_in[9 : 0] != 10'h0)) ? {io_exec_in[15],15'h0} : io_exec_in);
  assign _zz_c0_diff_2 = (((_zz_c0_diff[14 : 10] == 5'h0) && (_zz_c0_diff[9 : 0] != 10'h0)) ? {_zz_c0_diff[15],15'h0} : _zz_c0_diff);
  assign _zz_when_Fp16Ops_l177 = _zz_c0_diff_1[15];
  assign _zz_when_Fp16Ops_l177_1 = _zz_c0_diff_2[15];
  assign _zz_when_Fp16Ops_l217 = _zz_c0_diff_1[14 : 10];
  assign _zz_when_Fp16Ops_l217_1 = _zz_c0_diff_2[14 : 10];
  assign when_Fp16Ops_l188 = (_zz_c0_diff_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190 = (_zz_c0_diff_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182 = ((_zz_c0_diff_1[14 : 10] == 5'h1f) && (_zz_c0_diff_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184 = ((_zz_c0_diff_2[14 : 10] == 5'h1f) && (_zz_c0_diff_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174 = (((_zz_c0_diff_1[14 : 10] == 5'h1f) && (_zz_c0_diff_1[9 : 0] != 10'h0)) || ((_zz_c0_diff_2[14 : 10] == 5'h1f) && (_zz_c0_diff_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174) begin
      c0_diff = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176) begin
        if(when_Fp16Ops_l177) begin
          c0_diff = 16'h7e00;
        end else begin
          c0_diff = _zz_c0_diff_1;
        end
      end else begin
        if(when_Fp16Ops_l182) begin
          c0_diff = _zz_c0_diff_1;
        end else begin
          if(when_Fp16Ops_l184) begin
            c0_diff = _zz_c0_diff_2;
          end else begin
            if(when_Fp16Ops_l186) begin
              c0_diff = 16'h0;
            end else begin
              if(when_Fp16Ops_l188) begin
                c0_diff = _zz_c0_diff_2;
              end else begin
                if(when_Fp16Ops_l190) begin
                  c0_diff = _zz_c0_diff_1;
                end else begin
                  if(when_Fp16Ops_l236) begin
                    c0_diff = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308) begin
                      c0_diff = {{_zz_c0_diff_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310) begin
                        c0_diff = {_zz_c0_diff_3,15'h0};
                      end else begin
                        c0_diff = {{_zz_c0_diff_3,_zz_c0_diff_7},_zz_c0_diff_6};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228 = {1'b1,_zz_c0_diff_1[9 : 0]};
  assign _zz_when_Fp16Ops_l228_1 = {1'b1,_zz_c0_diff_2[9 : 0]};
  assign _zz_when_Fp16Ops_l228_2 = ((_zz_when_Fp16Ops_l217 < _zz_when_Fp16Ops_l217_1) || ((_zz_when_Fp16Ops_l217_1 == _zz_when_Fp16Ops_l217) && (_zz_when_Fp16Ops_l228 < _zz_when_Fp16Ops_l228_1)));
  assign _zz_c0_diff_3 = (_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l177_1 : _zz_when_Fp16Ops_l177);
  assign _zz_c0_diff_4 = (_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l217_1 : _zz_when_Fp16Ops_l217);
  assign _zz_when_Fp16Ops_l217_2 = (_zz_c0_diff_4 - (_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l217 : _zz_when_Fp16Ops_l217_1));
  assign _zz_when_Fp16Ops_l236 = {(_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l228_1 : _zz_when_Fp16Ops_l228),2'b00};
  assign when_Fp16Ops_l217 = (5'h0d <= _zz_when_Fp16Ops_l217_2);
  always @(*) begin
    if(when_Fp16Ops_l217) begin
      _zz_when_Fp16Ops_l236_1 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_1 = ({(_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l228 : _zz_when_Fp16Ops_l228_1),2'b00} >>> _zz_when_Fp16Ops_l217_2);
    end
  end

  assign when_Fp16Ops_l228 = (_zz_c0_diff_3 != (_zz_when_Fp16Ops_l228_2 ? _zz_when_Fp16Ops_l177 : _zz_when_Fp16Ops_l177_1));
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
  assign _zz_c0_diff_5 = ($signed(_zz__zz_c0_diff_5) + $signed(_zz__zz_c0_diff_5_6));
  always @(*) begin
    if(when_Fp16Ops_l302) begin
      _zz_c0_diff_6 = 10'h0;
    end else begin
      _zz_c0_diff_6 = _zz_when_Fp16Ops_l302_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l308 = ($signed(8'h1f) <= $signed(_zz_c0_diff_5));
  assign when_Fp16Ops_l310 = ($signed(_zz_c0_diff_5) <= $signed(8'h0));
  assign when_Fp16Ops_l176 = (when_Fp16Ops_l182 && when_Fp16Ops_l184);
  assign when_Fp16Ops_l186 = (when_Fp16Ops_l188 && when_Fp16Ops_l190);
  assign _zz_c0_below = reg_rmin[15];
  assign _zz_c0_below_1 = io_exec_in[15];
  assign _zz_c0_below_2 = reg_rmin[14 : 0];
  assign _zz_c0_below_3 = io_exec_in[14 : 0];
  assign c0_below = ((((_zz_c0_below_4 == _zz_c0_below_5) && (_zz_c0_below_6 != _zz_c0_below_7)) || ((_zz_c0_below_8 == _zz_c0_below_9) && (_zz_c0_below_10 != _zz_c0_below_11))) ? 1'b0 : (((_zz_c0_below_12 && _zz_c0_below_13) || (_zz_c0_below_14 && _zz_c0_below_15)) || ((_zz_c0_below && _zz_c0_below_1) && (_zz_c0_below_2 < _zz_c0_below_3))));
  assign _zz_c0_above = io_exec_in[15];
  assign _zz_c0_above_1 = reg_rmax[15];
  assign _zz_c0_above_2 = io_exec_in[14 : 0];
  assign _zz_c0_above_3 = reg_rmax[14 : 0];
  assign c0_above = ((((_zz_c0_above_4 == _zz_c0_above_5) && (_zz_c0_above_6 != _zz_c0_above_7)) || ((_zz_c0_above_8 == _zz_c0_above_9) && (_zz_c0_above_10 != _zz_c0_above_11))) ? 1'b0 : (((_zz_c0_above_12 && _zz_c0_above_13) || (_zz_c0_above_14 && _zz_c0_above_15)) || ((_zz_c0_above && _zz_c0_above_1) && (_zz_c0_above_2 < _zz_c0_above_3))));
  assign _zz_when_Fp16Ops_l80 = (((c0_diff[14 : 10] == 5'h0) && (c0_diff[9 : 0] != 10'h0)) ? {c0_diff[15],15'h0} : c0_diff);
  assign _zz_when_Fp16Ops_l80_1 = (((reg_rinv[14 : 10] == 5'h0) && (reg_rinv[9 : 0] != 10'h0)) ? {reg_rinv[15],15'h0} : reg_rinv);
  assign _zz_c0_norm_raw = (_zz_when_Fp16Ops_l80[15] ^ _zz_when_Fp16Ops_l80_1[15]);
  assign _zz_when_Fp16Ops_l82 = (_zz_when_Fp16Ops_l80[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_1 = (_zz_when_Fp16Ops_l80_1[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_2 = ((_zz_when_Fp16Ops_l80[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_3 = ((_zz_when_Fp16Ops_l80_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80 = (((_zz_when_Fp16Ops_l80[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_1[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80) begin
      c0_norm_raw = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82) begin
        c0_norm_raw = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84) begin
          c0_norm_raw = {{_zz_c0_norm_raw,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86) begin
            c0_norm_raw = {_zz_c0_norm_raw,15'h0};
          end else begin
            if(when_Fp16Ops_l132) begin
              c0_norm_raw = {{_zz_c0_norm_raw,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134) begin
                c0_norm_raw = {_zz_c0_norm_raw,15'h0};
              end else begin
                c0_norm_raw = {{_zz_c0_norm_raw,_zz_c0_norm_raw_3},_zz_c0_norm_raw_2};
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
  assign _zz_c0_norm_raw_1 = ($signed(_zz__zz_c0_norm_raw_1) + $signed(_zz__zz_c0_norm_raw_1_12));
  always @(*) begin
    if(when_Fp16Ops_l125) begin
      _zz_c0_norm_raw_2 = 10'h0;
    end else begin
      _zz_c0_norm_raw_2 = _zz_when_Fp16Ops_l125_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l132 = ($signed(8'h1f) <= $signed(_zz_c0_norm_raw_1));
  assign when_Fp16Ops_l134 = ($signed(_zz_c0_norm_raw_1) <= $signed(8'h0));
  assign when_Fp16Ops_l82 = ((_zz_when_Fp16Ops_l82_2 && _zz_when_Fp16Ops_l82_1) || (_zz_when_Fp16Ops_l82 && _zz_when_Fp16Ops_l82_3));
  assign when_Fp16Ops_l84 = (_zz_when_Fp16Ops_l82_2 || _zz_when_Fp16Ops_l82_3);
  assign when_Fp16Ops_l86 = (_zz_when_Fp16Ops_l82 || _zz_when_Fp16Ops_l82_1);
  always @(*) begin
    if(c0_below) begin
      c0_norm = FP16_ZERO;
    end else begin
      if(c0_above) begin
        c0_norm = FP16_ONE;
      end else begin
        c0_norm = c0_norm_raw;
      end
    end
  end

  assign _zz_when_Fp16Ops_l80_2 = (((p0_norm[14 : 10] == 5'h0) && (p0_norm[9 : 0] != 10'h0)) ? {p0_norm[15],15'h0} : p0_norm);
  assign _zz_when_Fp16Ops_l80_3 = (((FP16_255[14 : 10] == 5'h0) && (FP16_255[9 : 0] != 10'h0)) ? {FP16_255[15],15'h0} : FP16_255);
  assign _zz_c1_mapped = (_zz_when_Fp16Ops_l80_2[15] ^ _zz_when_Fp16Ops_l80_3[15]);
  assign _zz_when_Fp16Ops_l82_4 = (_zz_when_Fp16Ops_l80_2[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_5 = (_zz_when_Fp16Ops_l80_3[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_6 = ((_zz_when_Fp16Ops_l80_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_2[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_7 = ((_zz_when_Fp16Ops_l80_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_3[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_1 = (((_zz_when_Fp16Ops_l80_2[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_2[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_3[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_3[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_1) begin
      c1_mapped = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_1) begin
        c1_mapped = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_1) begin
          c1_mapped = {{_zz_c1_mapped,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_1) begin
            c1_mapped = {_zz_c1_mapped,15'h0};
          end else begin
            if(when_Fp16Ops_l132_1) begin
              c1_mapped = {{_zz_c1_mapped,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_1) begin
                c1_mapped = {_zz_c1_mapped,15'h0};
              end else begin
                c1_mapped = {{_zz_c1_mapped,_zz_c1_mapped_3},_zz_c1_mapped_2};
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
  assign _zz_c1_mapped_1 = ($signed(_zz__zz_c1_mapped_1) + $signed(_zz__zz_c1_mapped_1_12));
  always @(*) begin
    if(when_Fp16Ops_l125_1) begin
      _zz_c1_mapped_2 = 10'h0;
    end else begin
      _zz_c1_mapped_2 = _zz_when_Fp16Ops_l125_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_1 = ($signed(8'h1f) <= $signed(_zz_c1_mapped_1));
  assign when_Fp16Ops_l134_1 = ($signed(_zz_c1_mapped_1) <= $signed(8'h0));
  assign when_Fp16Ops_l82_1 = ((_zz_when_Fp16Ops_l82_6 && _zz_when_Fp16Ops_l82_5) || (_zz_when_Fp16Ops_l82_4 && _zz_when_Fp16Ops_l82_7));
  assign when_Fp16Ops_l84_1 = (_zz_when_Fp16Ops_l82_6 || _zz_when_Fp16Ops_l82_7);
  assign when_Fp16Ops_l86_1 = (_zz_when_Fp16Ops_l82_4 || _zz_when_Fp16Ops_l82_5);
  assign c1_exp_u = c1_mapped[14 : 10];
  assign c1_man_u = c1_mapped[9 : 0];
  assign c1_sign_b = c1_mapped[15];
  assign c1_full = {1'b1,c1_man_u};
  always @(*) begin
    c1_idx = 8'h0;
    if(when_LutUnit_l140) begin
      c1_idx = 8'h0;
    end else begin
      if(when_LutUnit_l143) begin
        c1_idx = 8'hff;
      end else begin
        if(when_LutUnit_l146) begin
          c1_idx = 8'h0;
        end else begin
          if(when_LutUnit_l160) begin
            c1_idx = 8'h01;
          end else begin
            if(when_LutUnit_l163) begin
              c1_idx = {6'd0, _zz_c1_idx};
            end else begin
              if(when_LutUnit_l166) begin
                c1_idx = {5'd0, _zz_c1_idx_1};
              end else begin
                if(when_LutUnit_l169) begin
                  c1_idx = {4'd0, _zz_c1_idx_2};
                end else begin
                  if(when_LutUnit_l172) begin
                    c1_idx = {3'd0, _zz_c1_idx_3};
                  end else begin
                    if(when_LutUnit_l175) begin
                      c1_idx = {2'd0, _zz_c1_idx_4};
                    end else begin
                      if(when_LutUnit_l178) begin
                        c1_idx = {1'd0, _zz_c1_idx_5};
                      end else begin
                        c1_idx = c1_full[10 : 3];
                      end
                    end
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
    c1_frac = 8'h0;
    if(when_LutUnit_l140) begin
      c1_frac = 8'h0;
    end else begin
      if(when_LutUnit_l143) begin
        c1_frac = 8'h0;
      end else begin
        if(when_LutUnit_l146) begin
          if(when_LutUnit_l149) begin
            c1_frac = c1_full[10 : 3];
          end else begin
            if(when_LutUnit_l150) begin
              c1_frac = {c1_full[10 : 4],1'b0};
            end else begin
              if(when_LutUnit_l151) begin
                c1_frac = {c1_full[10 : 5],2'b00};
              end else begin
                if(when_LutUnit_l152) begin
                  c1_frac = {c1_full[10 : 6],3'b000};
                end else begin
                  if(when_LutUnit_l153) begin
                    c1_frac = {c1_full[10 : 7],4'b0000};
                  end else begin
                    if(when_LutUnit_l154) begin
                      c1_frac = {c1_full[10 : 8],5'h0};
                    end else begin
                      if(when_LutUnit_l155) begin
                        c1_frac = {c1_full[10 : 9],6'h0};
                      end else begin
                        if(when_LutUnit_l156) begin
                          c1_frac = {c1_full[10 : 10],7'h0};
                        end else begin
                          c1_frac = 8'h0;
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end else begin
          if(when_LutUnit_l160) begin
            c1_frac = c1_full[9 : 2];
          end else begin
            if(when_LutUnit_l163) begin
              c1_frac = c1_full[8 : 1];
            end else begin
              if(when_LutUnit_l166) begin
                c1_frac = c1_full[7 : 0];
              end else begin
                if(when_LutUnit_l169) begin
                  c1_frac = {c1_full[6 : 0],1'b0};
                end else begin
                  if(when_LutUnit_l172) begin
                    c1_frac = {c1_full[5 : 0],2'b00};
                  end else begin
                    if(when_LutUnit_l175) begin
                      c1_frac = {c1_full[4 : 0],3'b000};
                    end else begin
                      if(when_LutUnit_l178) begin
                        c1_frac = {c1_full[3 : 0],4'b0000};
                      end else begin
                        c1_frac = {c1_full[2 : 0],5'h0};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_LutUnit_l140 = (c1_sign_b || (c1_exp_u == 5'h0));
  assign _zz_when_LutUnit_l149 = (5'h11 - c1_exp_u);
  assign when_LutUnit_l149 = (_zz_when_LutUnit_l149 <= 5'h03);
  assign when_LutUnit_l150 = (_zz_when_LutUnit_l149 == 5'h04);
  assign when_LutUnit_l151 = (_zz_when_LutUnit_l149 == 5'h05);
  assign when_LutUnit_l152 = (_zz_when_LutUnit_l149 == 5'h06);
  assign when_LutUnit_l153 = (_zz_when_LutUnit_l149 == 5'h07);
  assign when_LutUnit_l154 = (_zz_when_LutUnit_l149 == 5'h08);
  assign when_LutUnit_l155 = (_zz_when_LutUnit_l149 == 5'h09);
  assign when_LutUnit_l156 = (_zz_when_LutUnit_l149 == 5'h0a);
  assign _zz_when_LutUnit_l160 = (c1_exp_u - 5'h0f);
  assign when_LutUnit_l160 = (_zz_when_LutUnit_l160 == 5'h0);
  assign when_LutUnit_l163 = (_zz_when_LutUnit_l160 == 5'h01);
  assign when_LutUnit_l166 = (_zz_when_LutUnit_l160 == 5'h02);
  assign when_LutUnit_l169 = (_zz_when_LutUnit_l160 == 5'h03);
  assign when_LutUnit_l172 = (_zz_when_LutUnit_l160 == 5'h04);
  assign when_LutUnit_l175 = (_zz_when_LutUnit_l160 == 5'h05);
  assign when_LutUnit_l178 = (_zz_when_LutUnit_l160 == 5'h06);
  assign when_LutUnit_l143 = (5'h17 <= c1_exp_u);
  assign when_LutUnit_l146 = (c1_exp_u < 5'h0f);
  assign c1_base_addr = (p0_above ? 8'hff : ((8'hfe < c1_idx) ? 8'hfe : c1_idx));
  assign c1_next_addr = (p0_above ? 8'hff : _zz_c1_next_addr);
  assign when_LutUnit_l193 = (c1_frac == 8'h0);
  always @(*) begin
    if(when_LutUnit_l193) begin
      c1_frac_fp = FP16_ZERO;
    end else begin
      c1_frac_fp = {{1'b0,_zz_c1_frac_fp_2},_zz_c1_frac_fp_1};
    end
  end

  always @(*) begin
    _zz_c1_frac_fp = 3'b000;
    if(when_LutUnit_l198) begin
      _zz_c1_frac_fp = 3'b111;
    end else begin
      if(when_LutUnit_l199) begin
        _zz_c1_frac_fp = 3'b110;
      end else begin
        if(when_LutUnit_l200) begin
          _zz_c1_frac_fp = 3'b101;
        end else begin
          if(when_LutUnit_l201) begin
            _zz_c1_frac_fp = 3'b100;
          end else begin
            if(when_LutUnit_l202) begin
              _zz_c1_frac_fp = 3'b011;
            end else begin
              if(when_LutUnit_l203) begin
                _zz_c1_frac_fp = 3'b010;
              end else begin
                if(when_LutUnit_l204) begin
                  _zz_c1_frac_fp = 3'b001;
                end else begin
                  _zz_c1_frac_fp = 3'b000;
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_LutUnit_l198 = c1_frac[7];
  assign when_LutUnit_l199 = c1_frac[6];
  assign when_LutUnit_l200 = c1_frac[5];
  assign when_LutUnit_l201 = c1_frac[4];
  assign when_LutUnit_l202 = c1_frac[3];
  assign when_LutUnit_l203 = c1_frac[2];
  assign when_LutUnit_l204 = c1_frac[1];
  assign when_LutUnit_l209 = (_zz_c1_frac_fp == 3'b111);
  always @(*) begin
    if(when_LutUnit_l209) begin
      _zz_c1_frac_fp_1 = {c1_frac[6 : 0],3'b000};
    end else begin
      if(when_LutUnit_l210) begin
        _zz_c1_frac_fp_1 = {c1_frac[5 : 0],4'b0000};
      end else begin
        if(when_LutUnit_l211) begin
          _zz_c1_frac_fp_1 = {c1_frac[4 : 0],5'h0};
        end else begin
          if(when_LutUnit_l212) begin
            _zz_c1_frac_fp_1 = {c1_frac[3 : 0],6'h0};
          end else begin
            if(when_LutUnit_l213) begin
              _zz_c1_frac_fp_1 = {c1_frac[2 : 0],7'h0};
            end else begin
              if(when_LutUnit_l214) begin
                _zz_c1_frac_fp_1 = {c1_frac[1 : 0],8'h0};
              end else begin
                if(when_LutUnit_l215) begin
                  _zz_c1_frac_fp_1 = {c1_frac[0 : 0],9'h0};
                end else begin
                  _zz_c1_frac_fp_1 = 10'h0;
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_LutUnit_l210 = (_zz_c1_frac_fp == 3'b110);
  assign when_LutUnit_l211 = (_zz_c1_frac_fp == 3'b101);
  assign when_LutUnit_l212 = (_zz_c1_frac_fp == 3'b100);
  assign when_LutUnit_l213 = (_zz_c1_frac_fp == 3'b011);
  assign when_LutUnit_l214 = (_zz_c1_frac_fp == 3'b010);
  assign when_LutUnit_l215 = (_zz_c1_frac_fp == 3'b001);
  assign r2_base = ramMem_spinal_port1;
  assign r2_next = ramMem_spinal_port2;
  assign _zz_c2_one_m_frac = {(! p1_frac_fp[15]),p1_frac_fp[14 : 0]};
  assign _zz_c2_one_m_frac_1 = (((FP16_ONE[14 : 10] == 5'h0) && (FP16_ONE[9 : 0] != 10'h0)) ? {FP16_ONE[15],15'h0} : FP16_ONE);
  assign _zz_c2_one_m_frac_2 = (((_zz_c2_one_m_frac[14 : 10] == 5'h0) && (_zz_c2_one_m_frac[9 : 0] != 10'h0)) ? {_zz_c2_one_m_frac[15],15'h0} : _zz_c2_one_m_frac);
  assign _zz_when_Fp16Ops_l177_2 = _zz_c2_one_m_frac_1[15];
  assign _zz_when_Fp16Ops_l177_3 = _zz_c2_one_m_frac_2[15];
  assign _zz_when_Fp16Ops_l217_3 = _zz_c2_one_m_frac_1[14 : 10];
  assign _zz_when_Fp16Ops_l217_4 = _zz_c2_one_m_frac_2[14 : 10];
  assign when_Fp16Ops_l188_1 = (_zz_c2_one_m_frac_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_1 = (_zz_c2_one_m_frac_2[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_1 = ((_zz_c2_one_m_frac_1[14 : 10] == 5'h1f) && (_zz_c2_one_m_frac_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_1 = ((_zz_c2_one_m_frac_2[14 : 10] == 5'h1f) && (_zz_c2_one_m_frac_2[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_1 = (((_zz_c2_one_m_frac_1[14 : 10] == 5'h1f) && (_zz_c2_one_m_frac_1[9 : 0] != 10'h0)) || ((_zz_c2_one_m_frac_2[14 : 10] == 5'h1f) && (_zz_c2_one_m_frac_2[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_1) begin
      c2_one_m_frac = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_1) begin
        if(when_Fp16Ops_l177_1) begin
          c2_one_m_frac = 16'h7e00;
        end else begin
          c2_one_m_frac = _zz_c2_one_m_frac_1;
        end
      end else begin
        if(when_Fp16Ops_l182_1) begin
          c2_one_m_frac = _zz_c2_one_m_frac_1;
        end else begin
          if(when_Fp16Ops_l184_1) begin
            c2_one_m_frac = _zz_c2_one_m_frac_2;
          end else begin
            if(when_Fp16Ops_l186_1) begin
              c2_one_m_frac = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_1) begin
                c2_one_m_frac = _zz_c2_one_m_frac_2;
              end else begin
                if(when_Fp16Ops_l190_1) begin
                  c2_one_m_frac = _zz_c2_one_m_frac_1;
                end else begin
                  if(when_Fp16Ops_l236_1) begin
                    c2_one_m_frac = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_1) begin
                      c2_one_m_frac = {{_zz_c2_one_m_frac_3,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_1) begin
                        c2_one_m_frac = {_zz_c2_one_m_frac_3,15'h0};
                      end else begin
                        c2_one_m_frac = {{_zz_c2_one_m_frac_3,_zz_c2_one_m_frac_7},_zz_c2_one_m_frac_6};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_3 = {1'b1,_zz_c2_one_m_frac_1[9 : 0]};
  assign _zz_when_Fp16Ops_l228_4 = {1'b1,_zz_c2_one_m_frac_2[9 : 0]};
  assign _zz_when_Fp16Ops_l228_5 = ((_zz_when_Fp16Ops_l217_3 < _zz_when_Fp16Ops_l217_4) || ((_zz_when_Fp16Ops_l217_4 == _zz_when_Fp16Ops_l217_3) && (_zz_when_Fp16Ops_l228_3 < _zz_when_Fp16Ops_l228_4)));
  assign _zz_c2_one_m_frac_3 = (_zz_when_Fp16Ops_l228_5 ? _zz_when_Fp16Ops_l177_3 : _zz_when_Fp16Ops_l177_2);
  assign _zz_c2_one_m_frac_4 = (_zz_when_Fp16Ops_l228_5 ? _zz_when_Fp16Ops_l217_4 : _zz_when_Fp16Ops_l217_3);
  assign _zz_when_Fp16Ops_l217_5 = (_zz_c2_one_m_frac_4 - (_zz_when_Fp16Ops_l228_5 ? _zz_when_Fp16Ops_l217_3 : _zz_when_Fp16Ops_l217_4));
  assign _zz_when_Fp16Ops_l236_3 = {(_zz_when_Fp16Ops_l228_5 ? _zz_when_Fp16Ops_l228_4 : _zz_when_Fp16Ops_l228_3),2'b00};
  assign when_Fp16Ops_l217_1 = (5'h0d <= _zz_when_Fp16Ops_l217_5);
  always @(*) begin
    if(when_Fp16Ops_l217_1) begin
      _zz_when_Fp16Ops_l236_4 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_4 = ({(_zz_when_Fp16Ops_l228_5 ? _zz_when_Fp16Ops_l228_3 : _zz_when_Fp16Ops_l228_4),2'b00} >>> _zz_when_Fp16Ops_l217_5);
    end
  end

  assign when_Fp16Ops_l228_1 = (_zz_c2_one_m_frac_3 != (_zz_when_Fp16Ops_l228_5 ? _zz_when_Fp16Ops_l177_2 : _zz_when_Fp16Ops_l177_3));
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
  assign _zz_c2_one_m_frac_5 = ($signed(_zz__zz_c2_one_m_frac_5) + $signed(_zz__zz_c2_one_m_frac_5_6));
  always @(*) begin
    if(when_Fp16Ops_l302_1) begin
      _zz_c2_one_m_frac_6 = 10'h0;
    end else begin
      _zz_c2_one_m_frac_6 = _zz_when_Fp16Ops_l302_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_1 = ($signed(8'h1f) <= $signed(_zz_c2_one_m_frac_5));
  assign when_Fp16Ops_l310_1 = ($signed(_zz_c2_one_m_frac_5) <= $signed(8'h0));
  assign when_Fp16Ops_l176_1 = (when_Fp16Ops_l182_1 && when_Fp16Ops_l184_1);
  assign when_Fp16Ops_l186_1 = (when_Fp16Ops_l188_1 && when_Fp16Ops_l190_1);
  assign _zz_when_Fp16Ops_l80_4 = (((r2_base[14 : 10] == 5'h0) && (r2_base[9 : 0] != 10'h0)) ? {r2_base[15],15'h0} : r2_base);
  assign _zz_when_Fp16Ops_l80_5 = (((c2_one_m_frac[14 : 10] == 5'h0) && (c2_one_m_frac[9 : 0] != 10'h0)) ? {c2_one_m_frac[15],15'h0} : c2_one_m_frac);
  assign _zz_c2_term0 = (_zz_when_Fp16Ops_l80_4[15] ^ _zz_when_Fp16Ops_l80_5[15]);
  assign _zz_when_Fp16Ops_l82_8 = (_zz_when_Fp16Ops_l80_4[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_9 = (_zz_when_Fp16Ops_l80_5[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_10 = ((_zz_when_Fp16Ops_l80_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_4[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_11 = ((_zz_when_Fp16Ops_l80_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_5[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_2 = (((_zz_when_Fp16Ops_l80_4[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_4[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_5[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_5[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_2) begin
      c2_term0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_2) begin
        c2_term0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_2) begin
          c2_term0 = {{_zz_c2_term0,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_2) begin
            c2_term0 = {_zz_c2_term0,15'h0};
          end else begin
            if(when_Fp16Ops_l132_2) begin
              c2_term0 = {{_zz_c2_term0,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_2) begin
                c2_term0 = {_zz_c2_term0,15'h0};
              end else begin
                c2_term0 = {{_zz_c2_term0,_zz_c2_term0_3},_zz_c2_term0_2};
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
  assign _zz_c2_term0_1 = ($signed(_zz__zz_c2_term0_1) + $signed(_zz__zz_c2_term0_1_12));
  always @(*) begin
    if(when_Fp16Ops_l125_2) begin
      _zz_c2_term0_2 = 10'h0;
    end else begin
      _zz_c2_term0_2 = _zz_when_Fp16Ops_l125_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_2 = ($signed(8'h1f) <= $signed(_zz_c2_term0_1));
  assign when_Fp16Ops_l134_2 = ($signed(_zz_c2_term0_1) <= $signed(8'h0));
  assign when_Fp16Ops_l82_2 = ((_zz_when_Fp16Ops_l82_10 && _zz_when_Fp16Ops_l82_9) || (_zz_when_Fp16Ops_l82_8 && _zz_when_Fp16Ops_l82_11));
  assign when_Fp16Ops_l84_2 = (_zz_when_Fp16Ops_l82_10 || _zz_when_Fp16Ops_l82_11);
  assign when_Fp16Ops_l86_2 = (_zz_when_Fp16Ops_l82_8 || _zz_when_Fp16Ops_l82_9);
  assign _zz_when_Fp16Ops_l80_6 = (((r2_next[14 : 10] == 5'h0) && (r2_next[9 : 0] != 10'h0)) ? {r2_next[15],15'h0} : r2_next);
  assign _zz_when_Fp16Ops_l80_7 = (((p1_frac_fp[14 : 10] == 5'h0) && (p1_frac_fp[9 : 0] != 10'h0)) ? {p1_frac_fp[15],15'h0} : p1_frac_fp);
  assign _zz_c2_term1 = (_zz_when_Fp16Ops_l80_6[15] ^ _zz_when_Fp16Ops_l80_7[15]);
  assign _zz_when_Fp16Ops_l82_12 = (_zz_when_Fp16Ops_l80_6[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_13 = (_zz_when_Fp16Ops_l80_7[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l82_14 = ((_zz_when_Fp16Ops_l80_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_6[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l82_15 = ((_zz_when_Fp16Ops_l80_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_7[9 : 0] == 10'h0));
  assign when_Fp16Ops_l80_3 = (((_zz_when_Fp16Ops_l80_6[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_6[9 : 0] != 10'h0)) || ((_zz_when_Fp16Ops_l80_7[14 : 10] == 5'h1f) && (_zz_when_Fp16Ops_l80_7[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l80_3) begin
      c2_term1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l82_3) begin
        c2_term1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l84_3) begin
          c2_term1 = {{_zz_c2_term1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l86_3) begin
            c2_term1 = {_zz_c2_term1,15'h0};
          end else begin
            if(when_Fp16Ops_l132_3) begin
              c2_term1 = {{_zz_c2_term1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l134_3) begin
                c2_term1 = {_zz_c2_term1,15'h0};
              end else begin
                c2_term1 = {{_zz_c2_term1,_zz_c2_term1_3},_zz_c2_term1_2};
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
  assign _zz_c2_term1_1 = ($signed(_zz__zz_c2_term1_1) + $signed(_zz__zz_c2_term1_1_12));
  always @(*) begin
    if(when_Fp16Ops_l125_3) begin
      _zz_c2_term1_2 = 10'h0;
    end else begin
      _zz_c2_term1_2 = _zz_when_Fp16Ops_l125_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l132_3 = ($signed(8'h1f) <= $signed(_zz_c2_term1_1));
  assign when_Fp16Ops_l134_3 = ($signed(_zz_c2_term1_1) <= $signed(8'h0));
  assign when_Fp16Ops_l82_3 = ((_zz_when_Fp16Ops_l82_14 && _zz_when_Fp16Ops_l82_13) || (_zz_when_Fp16Ops_l82_12 && _zz_when_Fp16Ops_l82_15));
  assign when_Fp16Ops_l84_3 = (_zz_when_Fp16Ops_l82_14 || _zz_when_Fp16Ops_l82_15);
  assign when_Fp16Ops_l86_3 = (_zz_when_Fp16Ops_l82_12 || _zz_when_Fp16Ops_l82_13);
  assign _zz_c2_interp = (((c2_term0[14 : 10] == 5'h0) && (c2_term0[9 : 0] != 10'h0)) ? {c2_term0[15],15'h0} : c2_term0);
  assign _zz_c2_interp_1 = (((c2_term1[14 : 10] == 5'h0) && (c2_term1[9 : 0] != 10'h0)) ? {c2_term1[15],15'h0} : c2_term1);
  assign _zz_when_Fp16Ops_l177_4 = _zz_c2_interp[15];
  assign _zz_when_Fp16Ops_l177_5 = _zz_c2_interp_1[15];
  assign _zz_when_Fp16Ops_l217_6 = _zz_c2_interp[14 : 10];
  assign _zz_when_Fp16Ops_l217_7 = _zz_c2_interp_1[14 : 10];
  assign when_Fp16Ops_l188_2 = (_zz_c2_interp[14 : 0] == 15'h0);
  assign when_Fp16Ops_l190_2 = (_zz_c2_interp_1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l182_2 = ((_zz_c2_interp[14 : 10] == 5'h1f) && (_zz_c2_interp[9 : 0] == 10'h0));
  assign when_Fp16Ops_l184_2 = ((_zz_c2_interp_1[14 : 10] == 5'h1f) && (_zz_c2_interp_1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l174_2 = (((_zz_c2_interp[14 : 10] == 5'h1f) && (_zz_c2_interp[9 : 0] != 10'h0)) || ((_zz_c2_interp_1[14 : 10] == 5'h1f) && (_zz_c2_interp_1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l174_2) begin
      c2_interp = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l176_2) begin
        if(when_Fp16Ops_l177_2) begin
          c2_interp = 16'h7e00;
        end else begin
          c2_interp = _zz_c2_interp;
        end
      end else begin
        if(when_Fp16Ops_l182_2) begin
          c2_interp = _zz_c2_interp;
        end else begin
          if(when_Fp16Ops_l184_2) begin
            c2_interp = _zz_c2_interp_1;
          end else begin
            if(when_Fp16Ops_l186_2) begin
              c2_interp = 16'h0;
            end else begin
              if(when_Fp16Ops_l188_2) begin
                c2_interp = _zz_c2_interp_1;
              end else begin
                if(when_Fp16Ops_l190_2) begin
                  c2_interp = _zz_c2_interp;
                end else begin
                  if(when_Fp16Ops_l236_2) begin
                    c2_interp = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l308_2) begin
                      c2_interp = {{_zz_c2_interp_2,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l310_2) begin
                        c2_interp = {_zz_c2_interp_2,15'h0};
                      end else begin
                        c2_interp = {{_zz_c2_interp_2,_zz_c2_interp_6},_zz_c2_interp_5};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l228_6 = {1'b1,_zz_c2_interp[9 : 0]};
  assign _zz_when_Fp16Ops_l228_7 = {1'b1,_zz_c2_interp_1[9 : 0]};
  assign _zz_when_Fp16Ops_l228_8 = ((_zz_when_Fp16Ops_l217_6 < _zz_when_Fp16Ops_l217_7) || ((_zz_when_Fp16Ops_l217_7 == _zz_when_Fp16Ops_l217_6) && (_zz_when_Fp16Ops_l228_6 < _zz_when_Fp16Ops_l228_7)));
  assign _zz_c2_interp_2 = (_zz_when_Fp16Ops_l228_8 ? _zz_when_Fp16Ops_l177_5 : _zz_when_Fp16Ops_l177_4);
  assign _zz_c2_interp_3 = (_zz_when_Fp16Ops_l228_8 ? _zz_when_Fp16Ops_l217_7 : _zz_when_Fp16Ops_l217_6);
  assign _zz_when_Fp16Ops_l217_8 = (_zz_c2_interp_3 - (_zz_when_Fp16Ops_l228_8 ? _zz_when_Fp16Ops_l217_6 : _zz_when_Fp16Ops_l217_7));
  assign _zz_when_Fp16Ops_l236_6 = {(_zz_when_Fp16Ops_l228_8 ? _zz_when_Fp16Ops_l228_7 : _zz_when_Fp16Ops_l228_6),2'b00};
  assign when_Fp16Ops_l217_2 = (5'h0d <= _zz_when_Fp16Ops_l217_8);
  always @(*) begin
    if(when_Fp16Ops_l217_2) begin
      _zz_when_Fp16Ops_l236_7 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l236_7 = ({(_zz_when_Fp16Ops_l228_8 ? _zz_when_Fp16Ops_l228_6 : _zz_when_Fp16Ops_l228_7),2'b00} >>> _zz_when_Fp16Ops_l217_8);
    end
  end

  assign when_Fp16Ops_l228_2 = (_zz_c2_interp_2 != (_zz_when_Fp16Ops_l228_8 ? _zz_when_Fp16Ops_l177_4 : _zz_when_Fp16Ops_l177_5));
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
  assign _zz_c2_interp_4 = ($signed(_zz__zz_c2_interp_4) + $signed(_zz__zz_c2_interp_4_6));
  always @(*) begin
    if(when_Fp16Ops_l302_2) begin
      _zz_c2_interp_5 = 10'h0;
    end else begin
      _zz_c2_interp_5 = _zz_when_Fp16Ops_l302_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l308_2 = ($signed(8'h1f) <= $signed(_zz_c2_interp_4));
  assign when_Fp16Ops_l310_2 = ($signed(_zz_c2_interp_4) <= $signed(8'h0));
  assign when_Fp16Ops_l176_2 = (when_Fp16Ops_l182_2 && when_Fp16Ops_l184_2);
  assign when_Fp16Ops_l186_2 = (when_Fp16Ops_l188_2 && when_Fp16Ops_l190_2);
  assign c2_out = (p1_clamped ? r2_base : c2_interp);
  assign io_exec_done = p1_valid;
  assign io_exec_out = c2_out;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      reg_rmin <= 16'hc800;
      reg_rmax <= 16'h4800;
      reg_rinv <= 16'h2c00;
      p0_valid <= 1'b0;
      p0_norm <= 16'h0;
      p0_above <= 1'b0;
      p0_clamped <= 1'b0;
      p1_valid <= 1'b0;
      p1_frac_fp <= 16'h0;
      p1_clamped <= 1'b0;
    end else begin
      if(when_LutUnit_l67) begin
        reg_rmin <= io_range_min;
        reg_rmax <= io_range_max;
        reg_rinv <= io_range_inv;
      end
      p0_valid <= io_exec_en;
      if(io_exec_en) begin
        p0_norm <= c0_norm;
        p0_above <= c0_above;
        p0_clamped <= (c0_below || c0_above);
      end
      p1_valid <= p0_valid;
      p1_frac_fp <= c1_frac_fp;
      p1_clamped <= p0_clamped;
    end
  end


endmodule
