// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : LutUnit
// Git hash  : 4ad90228ab436704b4b1e15c0c068edf8fbed810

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
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_2_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_2_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_2_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_1_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_1_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_1_3;
  wire       [7:0]    _zz__zz_c0_diff_3;
  wire       [7:0]    _zz__zz_c0_diff_3_1;
  wire       [7:0]    _zz__zz_c0_diff_3_2;
  wire       [7:0]    _zz__zz_c0_diff_3_3;
  wire       [7:0]    _zz__zz_c0_diff_3_4;
  wire       [7:0]    _zz__zz_c0_diff_3_5;
  wire       [7:0]    _zz__zz_c0_diff_3_6;
  wire       [7:0]    _zz__zz_c0_diff_3_7;
  wire       [0:0]    _zz__zz_c0_diff_3_8;
  wire       [4:0]    _zz_c0_diff_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_2;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_2_2;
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
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_5_2;
  wire       [7:0]    _zz__zz_c0_mapped_1;
  wire       [7:0]    _zz__zz_c0_mapped_1_1;
  wire       [7:0]    _zz__zz_c0_mapped_1_2;
  wire       [7:0]    _zz__zz_c0_mapped_1_3;
  wire       [7:0]    _zz__zz_c0_mapped_1_4;
  wire       [4:0]    _zz__zz_c0_mapped_1_5;
  wire       [7:0]    _zz__zz_c0_mapped_1_6;
  wire       [7:0]    _zz__zz_c0_mapped_1_7;
  wire       [4:0]    _zz__zz_c0_mapped_1_8;
  wire       [7:0]    _zz__zz_c0_mapped_1_9;
  wire       [7:0]    _zz__zz_c0_mapped_1_10;
  wire       [0:0]    _zz__zz_c0_mapped_1_11;
  wire       [7:0]    _zz__zz_c0_mapped_1_12;
  wire       [7:0]    _zz__zz_c0_mapped_1_13;
  wire       [0:0]    _zz__zz_c0_mapped_1_14;
  wire       [4:0]    _zz_c0_mapped_3;
  wire       [1:0]    _zz_c0_idx;
  wire       [2:0]    _zz_c0_idx_1;
  wire       [3:0]    _zz_c0_idx_2;
  wire       [4:0]    _zz_c0_idx_3;
  wire       [5:0]    _zz_c0_idx_4;
  wire       [6:0]    _zz_c0_idx_5;
  wire       [7:0]    _zz_c0_next_addr;
  wire       [4:0]    _zz_c0_frac_fp_2;
  wire       [4:0]    _zz_c0_frac_fp_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_5;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_5_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_5_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_5_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_3_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_3_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_3_3;
  wire       [7:0]    _zz__zz_c1_one_m_frac_3;
  wire       [7:0]    _zz__zz_c1_one_m_frac_3_1;
  wire       [7:0]    _zz__zz_c1_one_m_frac_3_2;
  wire       [7:0]    _zz__zz_c1_one_m_frac_3_3;
  wire       [7:0]    _zz__zz_c1_one_m_frac_3_4;
  wire       [7:0]    _zz__zz_c1_one_m_frac_3_5;
  wire       [7:0]    _zz__zz_c1_one_m_frac_3_6;
  wire       [7:0]    _zz__zz_c1_one_m_frac_3_7;
  wire       [0:0]    _zz__zz_c1_one_m_frac_3_8;
  wire       [4:0]    _zz_c1_one_m_frac_5;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_8;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_8_2;
  wire       [7:0]    _zz__zz_c1_term0_1;
  wire       [7:0]    _zz__zz_c1_term0_1_1;
  wire       [7:0]    _zz__zz_c1_term0_1_2;
  wire       [7:0]    _zz__zz_c1_term0_1_3;
  wire       [7:0]    _zz__zz_c1_term0_1_4;
  wire       [4:0]    _zz__zz_c1_term0_1_5;
  wire       [7:0]    _zz__zz_c1_term0_1_6;
  wire       [7:0]    _zz__zz_c1_term0_1_7;
  wire       [4:0]    _zz__zz_c1_term0_1_8;
  wire       [7:0]    _zz__zz_c1_term0_1_9;
  wire       [7:0]    _zz__zz_c1_term0_1_10;
  wire       [0:0]    _zz__zz_c1_term0_1_11;
  wire       [7:0]    _zz__zz_c1_term0_1_12;
  wire       [7:0]    _zz__zz_c1_term0_1_13;
  wire       [0:0]    _zz__zz_c1_term0_1_14;
  wire       [4:0]    _zz_c1_term0_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_11;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l113_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l113_11_2;
  wire       [7:0]    _zz__zz_c1_term1_1;
  wire       [7:0]    _zz__zz_c1_term1_1_1;
  wire       [7:0]    _zz__zz_c1_term1_1_2;
  wire       [7:0]    _zz__zz_c1_term1_1_3;
  wire       [7:0]    _zz__zz_c1_term1_1_4;
  wire       [4:0]    _zz__zz_c1_term1_1_5;
  wire       [7:0]    _zz__zz_c1_term1_1_6;
  wire       [7:0]    _zz__zz_c1_term1_1_7;
  wire       [4:0]    _zz__zz_c1_term1_1_8;
  wire       [7:0]    _zz__zz_c1_term1_1_9;
  wire       [7:0]    _zz__zz_c1_term1_1_10;
  wire       [0:0]    _zz__zz_c1_term1_1_11;
  wire       [7:0]    _zz__zz_c1_term1_1_12;
  wire       [7:0]    _zz__zz_c1_term1_1_13;
  wire       [0:0]    _zz__zz_c1_term1_1_14;
  wire       [4:0]    _zz_c1_term1_3;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_8;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_8_1;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_8_2;
  wire       [13:0]   _zz__zz_when_Fp16Ops_l222_8_3;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_5;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l288_5_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l288_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l288_5_3;
  wire       [7:0]    _zz__zz_c1_interp_2;
  wire       [7:0]    _zz__zz_c1_interp_2_1;
  wire       [7:0]    _zz__zz_c1_interp_2_2;
  wire       [7:0]    _zz__zz_c1_interp_2_3;
  wire       [7:0]    _zz__zz_c1_interp_2_4;
  wire       [7:0]    _zz__zz_c1_interp_2_5;
  wire       [7:0]    _zz__zz_c1_interp_2_6;
  wire       [7:0]    _zz__zz_c1_interp_2_7;
  wire       [0:0]    _zz__zz_c1_interp_2_8;
  wire       [4:0]    _zz_c1_interp_4;
  reg                 _zz_1;
  reg        [15:0]   reg_rmin;
  reg        [15:0]   reg_rmax;
  reg        [15:0]   reg_rinv;
  wire                when_LutUnit_l59;
  wire       [15:0]   FP16_255;
  wire       [15:0]   FP16_ONE;
  wire       [15:0]   FP16_ZERO;
  wire       [15:0]   _zz_c0_diff;
  reg        [15:0]   c0_diff;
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
  wire                _zz_c0_diff_1;
  wire       [4:0]    _zz_c0_diff_2;
  wire       [4:0]    _zz_when_Fp16Ops_l203_2;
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
  wire       [7:0]    _zz_c0_diff_3;
  reg        [9:0]    _zz_c0_diff_4;
  wire                when_Fp16Ops_l294;
  wire                when_Fp16Ops_l296;
  wire                when_Fp16Ops_l162;
  wire                when_Fp16Ops_l172;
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
  reg        [15:0]   c0_norm_raw;
  wire                _zz_c0_norm_raw;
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
  wire       [7:0]    _zz_c0_norm_raw_1;
  reg        [9:0]    _zz_c0_norm_raw_2;
  wire                when_Fp16Ops_l120;
  wire                when_Fp16Ops_l122;
  wire                when_Fp16Ops_l70;
  wire                when_Fp16Ops_l72;
  wire                when_Fp16Ops_l74;
  reg        [15:0]   c0_norm;
  reg        [15:0]   c0_mapped;
  wire                _zz_c0_mapped;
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
  wire       [7:0]    _zz_c0_mapped_1;
  reg        [9:0]    _zz_c0_mapped_2;
  wire                when_Fp16Ops_l120_1;
  wire                when_Fp16Ops_l122_1;
  wire                when_Fp16Ops_l70_1;
  wire                when_Fp16Ops_l72_1;
  wire                when_Fp16Ops_l74_1;
  wire       [4:0]    c0_exp_u;
  wire       [9:0]    c0_man_u;
  wire                c0_sign_b;
  wire       [10:0]   c0_full;
  reg        [7:0]    c0_idx;
  reg        [7:0]    c0_frac;
  wire                when_LutUnit_l137;
  wire       [4:0]    _zz_when_LutUnit_l151;
  wire                when_LutUnit_l151;
  wire                when_LutUnit_l152;
  wire                when_LutUnit_l153;
  wire                when_LutUnit_l154;
  wire                when_LutUnit_l155;
  wire                when_LutUnit_l156;
  wire                when_LutUnit_l157;
  wire                when_LutUnit_l158;
  wire       [4:0]    _zz_when_LutUnit_l163;
  wire                when_LutUnit_l163;
  wire                when_LutUnit_l167;
  wire                when_LutUnit_l170;
  wire                when_LutUnit_l173;
  wire                when_LutUnit_l176;
  wire                when_LutUnit_l179;
  wire                when_LutUnit_l182;
  wire                when_LutUnit_l140;
  wire                when_LutUnit_l144;
  wire       [7:0]    c0_base_addr;
  wire       [7:0]    c0_next_addr;
  reg        [15:0]   c0_frac_fp;
  wire                when_LutUnit_l204;
  reg        [2:0]    _zz_c0_frac_fp;
  wire                when_LutUnit_l210;
  wire                when_LutUnit_l211;
  wire                when_LutUnit_l212;
  wire                when_LutUnit_l213;
  wire                when_LutUnit_l214;
  wire                when_LutUnit_l215;
  wire                when_LutUnit_l216;
  reg        [9:0]    _zz_c0_frac_fp_1;
  wire                when_LutUnit_l222;
  wire                when_LutUnit_l223;
  wire                when_LutUnit_l224;
  wire                when_LutUnit_l225;
  wire                when_LutUnit_l226;
  wire                when_LutUnit_l227;
  wire                when_LutUnit_l228;
  wire       [15:0]   r1_base;
  wire       [15:0]   r1_next;
  reg                 r1_valid;
  reg        [15:0]   r1_frac_fp;
  reg                 r1_clamped;
  wire       [15:0]   _zz_c1_one_m_frac;
  reg        [15:0]   c1_one_m_frac;
  wire                _zz_when_Fp16Ops_l163_2;
  wire                _zz_when_Fp16Ops_l163_3;
  wire       [4:0]    _zz_when_Fp16Ops_l203_3;
  wire       [4:0]    _zz_when_Fp16Ops_l203_4;
  wire                when_Fp16Ops_l174_1;
  wire                when_Fp16Ops_l176_1;
  wire                when_Fp16Ops_l168_1;
  wire                when_Fp16Ops_l170_1;
  wire                when_Fp16Ops_l160_1;
  wire                when_Fp16Ops_l163_1;
  wire       [10:0]   _zz_when_Fp16Ops_l214_3;
  wire       [10:0]   _zz_when_Fp16Ops_l214_4;
  wire                _zz_when_Fp16Ops_l214_5;
  wire                _zz_c1_one_m_frac_1;
  wire       [4:0]    _zz_c1_one_m_frac_2;
  wire       [4:0]    _zz_when_Fp16Ops_l203_5;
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
  wire       [7:0]    _zz_c1_one_m_frac_3;
  reg        [9:0]    _zz_c1_one_m_frac_4;
  wire                when_Fp16Ops_l294_1;
  wire                when_Fp16Ops_l296_1;
  wire                when_Fp16Ops_l162_1;
  wire                when_Fp16Ops_l172_1;
  reg        [15:0]   c1_term0;
  wire                _zz_c1_term0;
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
  wire       [7:0]    _zz_c1_term0_1;
  reg        [9:0]    _zz_c1_term0_2;
  wire                when_Fp16Ops_l120_2;
  wire                when_Fp16Ops_l122_2;
  wire                when_Fp16Ops_l70_2;
  wire                when_Fp16Ops_l72_2;
  wire                when_Fp16Ops_l74_2;
  reg        [15:0]   c1_term1;
  wire                _zz_c1_term1;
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
  wire       [7:0]    _zz_c1_term1_1;
  reg        [9:0]    _zz_c1_term1_2;
  wire                when_Fp16Ops_l120_3;
  wire                when_Fp16Ops_l122_3;
  wire                when_Fp16Ops_l70_3;
  wire                when_Fp16Ops_l72_3;
  wire                when_Fp16Ops_l74_3;
  reg        [15:0]   c1_interp;
  wire                _zz_when_Fp16Ops_l163_4;
  wire                _zz_when_Fp16Ops_l163_5;
  wire       [4:0]    _zz_when_Fp16Ops_l203_6;
  wire       [4:0]    _zz_when_Fp16Ops_l203_7;
  wire                when_Fp16Ops_l174_2;
  wire                when_Fp16Ops_l176_2;
  wire                when_Fp16Ops_l168_2;
  wire                when_Fp16Ops_l170_2;
  wire                when_Fp16Ops_l160_2;
  wire                when_Fp16Ops_l163_2;
  wire       [10:0]   _zz_when_Fp16Ops_l214_6;
  wire       [10:0]   _zz_when_Fp16Ops_l214_7;
  wire                _zz_when_Fp16Ops_l214_8;
  wire                _zz_c1_interp;
  wire       [4:0]    _zz_c1_interp_1;
  wire       [4:0]    _zz_when_Fp16Ops_l203_8;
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
  wire       [7:0]    _zz_c1_interp_2;
  reg        [9:0]    _zz_c1_interp_3;
  wire                when_Fp16Ops_l294_2;
  wire                when_Fp16Ops_l296_2;
  wire                when_Fp16Ops_l162_2;
  wire                when_Fp16Ops_l172_2;
  wire       [15:0]   c1_out;
  reg [15:0] ramMem [0:255];

  assign _zz__zz_when_Fp16Ops_l222_2 = {1'd0, _zz_when_Fp16Ops_l222};
  assign _zz__zz_when_Fp16Ops_l222_2_1 = {1'd0, _zz_when_Fp16Ops_l222_1};
  assign _zz__zz_when_Fp16Ops_l222_2_2 = {1'd0, _zz_when_Fp16Ops_l222};
  assign _zz__zz_when_Fp16Ops_l222_2_3 = {1'd0, _zz_when_Fp16Ops_l222_1};
  assign _zz__zz_when_Fp16Ops_l288_1_1 = _zz_when_Fp16Ops_l288[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_1 = {1'd0, _zz__zz_when_Fp16Ops_l288_1_1};
  assign _zz__zz_when_Fp16Ops_l288_1_3 = _zz_when_Fp16Ops_l288[1];
  assign _zz__zz_when_Fp16Ops_l288_1_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_1_3};
  assign _zz__zz_c0_diff_3 = ($signed(_zz__zz_c0_diff_3_1) - $signed(8'h0c));
  assign _zz__zz_c0_diff_3_1 = ($signed(_zz__zz_c0_diff_3_2) + $signed(_zz__zz_c0_diff_3_4));
  assign _zz__zz_c0_diff_3_2 = _zz__zz_c0_diff_3_3;
  assign _zz__zz_c0_diff_3_3 = {3'd0, _zz_c0_diff_2};
  assign _zz__zz_c0_diff_3_4 = _zz__zz_c0_diff_3_5;
  assign _zz__zz_c0_diff_3_5 = {4'd0, switch_Fp16Ops_l262};
  assign _zz__zz_c0_diff_3_6 = _zz__zz_c0_diff_3_7;
  assign _zz__zz_c0_diff_3_8 = when_Fp16Ops_l288;
  assign _zz__zz_c0_diff_3_7 = {7'd0, _zz__zz_c0_diff_3_8};
  assign _zz_c0_diff_5 = _zz_c0_diff_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_2 = {1'd0, _zz_when_Fp16Ops_l113};
  assign _zz__zz_when_Fp16Ops_l113_2_2 = _zz_when_Fp16Ops_l113_1;
  assign _zz__zz_when_Fp16Ops_l113_2_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_2_2};
  assign _zz__zz_c0_norm_raw_1 = ($signed(_zz__zz_c0_norm_raw_1_1) + $signed(_zz__zz_c0_norm_raw_1_9));
  assign _zz__zz_c0_norm_raw_1_1 = ($signed(_zz__zz_c0_norm_raw_1_2) - $signed(8'h0f));
  assign _zz__zz_c0_norm_raw_1_2 = ($signed(_zz__zz_c0_norm_raw_1_3) + $signed(_zz__zz_c0_norm_raw_1_6));
  assign _zz__zz_c0_norm_raw_1_3 = _zz__zz_c0_norm_raw_1_4;
  assign _zz__zz_c0_norm_raw_1_5 = c0_diff[14 : 10];
  assign _zz__zz_c0_norm_raw_1_4 = {3'd0, _zz__zz_c0_norm_raw_1_5};
  assign _zz__zz_c0_norm_raw_1_6 = _zz__zz_c0_norm_raw_1_7;
  assign _zz__zz_c0_norm_raw_1_8 = reg_rinv[14 : 10];
  assign _zz__zz_c0_norm_raw_1_7 = {3'd0, _zz__zz_c0_norm_raw_1_8};
  assign _zz__zz_c0_norm_raw_1_9 = _zz__zz_c0_norm_raw_1_10;
  assign _zz__zz_c0_norm_raw_1_11 = when_Fp16Ops_l100;
  assign _zz__zz_c0_norm_raw_1_10 = {7'd0, _zz__zz_c0_norm_raw_1_11};
  assign _zz__zz_c0_norm_raw_1_12 = _zz__zz_c0_norm_raw_1_13;
  assign _zz__zz_c0_norm_raw_1_14 = when_Fp16Ops_l113;
  assign _zz__zz_c0_norm_raw_1_13 = {7'd0, _zz__zz_c0_norm_raw_1_14};
  assign _zz_c0_norm_raw_3 = _zz_c0_norm_raw_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_5 = {1'd0, _zz_when_Fp16Ops_l113_3};
  assign _zz__zz_when_Fp16Ops_l113_5_2 = _zz_when_Fp16Ops_l113_4;
  assign _zz__zz_when_Fp16Ops_l113_5_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_5_2};
  assign _zz__zz_c0_mapped_1 = ($signed(_zz__zz_c0_mapped_1_1) + $signed(_zz__zz_c0_mapped_1_9));
  assign _zz__zz_c0_mapped_1_1 = ($signed(_zz__zz_c0_mapped_1_2) - $signed(8'h0f));
  assign _zz__zz_c0_mapped_1_2 = ($signed(_zz__zz_c0_mapped_1_3) + $signed(_zz__zz_c0_mapped_1_6));
  assign _zz__zz_c0_mapped_1_3 = _zz__zz_c0_mapped_1_4;
  assign _zz__zz_c0_mapped_1_5 = c0_norm[14 : 10];
  assign _zz__zz_c0_mapped_1_4 = {3'd0, _zz__zz_c0_mapped_1_5};
  assign _zz__zz_c0_mapped_1_6 = _zz__zz_c0_mapped_1_7;
  assign _zz__zz_c0_mapped_1_8 = FP16_255[14 : 10];
  assign _zz__zz_c0_mapped_1_7 = {3'd0, _zz__zz_c0_mapped_1_8};
  assign _zz__zz_c0_mapped_1_9 = _zz__zz_c0_mapped_1_10;
  assign _zz__zz_c0_mapped_1_11 = when_Fp16Ops_l100_1;
  assign _zz__zz_c0_mapped_1_10 = {7'd0, _zz__zz_c0_mapped_1_11};
  assign _zz__zz_c0_mapped_1_12 = _zz__zz_c0_mapped_1_13;
  assign _zz__zz_c0_mapped_1_14 = when_Fp16Ops_l113_1;
  assign _zz__zz_c0_mapped_1_13 = {7'd0, _zz__zz_c0_mapped_1_14};
  assign _zz_c0_mapped_3 = _zz_c0_mapped_1[4 : 0];
  assign _zz_c0_idx = c0_full[10 : 9];
  assign _zz_c0_idx_1 = c0_full[10 : 8];
  assign _zz_c0_idx_2 = c0_full[10 : 7];
  assign _zz_c0_idx_3 = c0_full[10 : 6];
  assign _zz_c0_idx_4 = c0_full[10 : 5];
  assign _zz_c0_idx_5 = c0_full[10 : 4];
  assign _zz_c0_next_addr = (c0_base_addr + 8'h01);
  assign _zz_c0_frac_fp_2 = (_zz_c0_frac_fp_3 + 5'h07);
  assign _zz_c0_frac_fp_3 = {2'd0, _zz_c0_frac_fp};
  assign _zz__zz_when_Fp16Ops_l222_5 = {1'd0, _zz_when_Fp16Ops_l222_3};
  assign _zz__zz_when_Fp16Ops_l222_5_1 = {1'd0, _zz_when_Fp16Ops_l222_4};
  assign _zz__zz_when_Fp16Ops_l222_5_2 = {1'd0, _zz_when_Fp16Ops_l222_3};
  assign _zz__zz_when_Fp16Ops_l222_5_3 = {1'd0, _zz_when_Fp16Ops_l222_4};
  assign _zz__zz_when_Fp16Ops_l288_3_1 = _zz_when_Fp16Ops_l288_2[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_3 = {1'd0, _zz__zz_when_Fp16Ops_l288_3_1};
  assign _zz__zz_when_Fp16Ops_l288_3_3 = _zz_when_Fp16Ops_l288_2[1];
  assign _zz__zz_when_Fp16Ops_l288_3_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_3_3};
  assign _zz__zz_c1_one_m_frac_3 = ($signed(_zz__zz_c1_one_m_frac_3_1) - $signed(8'h0c));
  assign _zz__zz_c1_one_m_frac_3_1 = ($signed(_zz__zz_c1_one_m_frac_3_2) + $signed(_zz__zz_c1_one_m_frac_3_4));
  assign _zz__zz_c1_one_m_frac_3_2 = _zz__zz_c1_one_m_frac_3_3;
  assign _zz__zz_c1_one_m_frac_3_3 = {3'd0, _zz_c1_one_m_frac_2};
  assign _zz__zz_c1_one_m_frac_3_4 = _zz__zz_c1_one_m_frac_3_5;
  assign _zz__zz_c1_one_m_frac_3_5 = {4'd0, switch_Fp16Ops_l262_1};
  assign _zz__zz_c1_one_m_frac_3_6 = _zz__zz_c1_one_m_frac_3_7;
  assign _zz__zz_c1_one_m_frac_3_8 = when_Fp16Ops_l288_1;
  assign _zz__zz_c1_one_m_frac_3_7 = {7'd0, _zz__zz_c1_one_m_frac_3_8};
  assign _zz_c1_one_m_frac_5 = _zz_c1_one_m_frac_3[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_8 = {1'd0, _zz_when_Fp16Ops_l113_6};
  assign _zz__zz_when_Fp16Ops_l113_8_2 = _zz_when_Fp16Ops_l113_7;
  assign _zz__zz_when_Fp16Ops_l113_8_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_8_2};
  assign _zz__zz_c1_term0_1 = ($signed(_zz__zz_c1_term0_1_1) + $signed(_zz__zz_c1_term0_1_9));
  assign _zz__zz_c1_term0_1_1 = ($signed(_zz__zz_c1_term0_1_2) - $signed(8'h0f));
  assign _zz__zz_c1_term0_1_2 = ($signed(_zz__zz_c1_term0_1_3) + $signed(_zz__zz_c1_term0_1_6));
  assign _zz__zz_c1_term0_1_3 = _zz__zz_c1_term0_1_4;
  assign _zz__zz_c1_term0_1_5 = r1_base[14 : 10];
  assign _zz__zz_c1_term0_1_4 = {3'd0, _zz__zz_c1_term0_1_5};
  assign _zz__zz_c1_term0_1_6 = _zz__zz_c1_term0_1_7;
  assign _zz__zz_c1_term0_1_8 = c1_one_m_frac[14 : 10];
  assign _zz__zz_c1_term0_1_7 = {3'd0, _zz__zz_c1_term0_1_8};
  assign _zz__zz_c1_term0_1_9 = _zz__zz_c1_term0_1_10;
  assign _zz__zz_c1_term0_1_11 = when_Fp16Ops_l100_2;
  assign _zz__zz_c1_term0_1_10 = {7'd0, _zz__zz_c1_term0_1_11};
  assign _zz__zz_c1_term0_1_12 = _zz__zz_c1_term0_1_13;
  assign _zz__zz_c1_term0_1_14 = when_Fp16Ops_l113_2;
  assign _zz__zz_c1_term0_1_13 = {7'd0, _zz__zz_c1_term0_1_14};
  assign _zz_c1_term0_3 = _zz_c1_term0_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l113_11 = {1'd0, _zz_when_Fp16Ops_l113_9};
  assign _zz__zz_when_Fp16Ops_l113_11_2 = _zz_when_Fp16Ops_l113_10;
  assign _zz__zz_when_Fp16Ops_l113_11_1 = {10'd0, _zz__zz_when_Fp16Ops_l113_11_2};
  assign _zz__zz_c1_term1_1 = ($signed(_zz__zz_c1_term1_1_1) + $signed(_zz__zz_c1_term1_1_9));
  assign _zz__zz_c1_term1_1_1 = ($signed(_zz__zz_c1_term1_1_2) - $signed(8'h0f));
  assign _zz__zz_c1_term1_1_2 = ($signed(_zz__zz_c1_term1_1_3) + $signed(_zz__zz_c1_term1_1_6));
  assign _zz__zz_c1_term1_1_3 = _zz__zz_c1_term1_1_4;
  assign _zz__zz_c1_term1_1_5 = r1_next[14 : 10];
  assign _zz__zz_c1_term1_1_4 = {3'd0, _zz__zz_c1_term1_1_5};
  assign _zz__zz_c1_term1_1_6 = _zz__zz_c1_term1_1_7;
  assign _zz__zz_c1_term1_1_8 = r1_frac_fp[14 : 10];
  assign _zz__zz_c1_term1_1_7 = {3'd0, _zz__zz_c1_term1_1_8};
  assign _zz__zz_c1_term1_1_9 = _zz__zz_c1_term1_1_10;
  assign _zz__zz_c1_term1_1_11 = when_Fp16Ops_l100_3;
  assign _zz__zz_c1_term1_1_10 = {7'd0, _zz__zz_c1_term1_1_11};
  assign _zz__zz_c1_term1_1_12 = _zz__zz_c1_term1_1_13;
  assign _zz__zz_c1_term1_1_14 = when_Fp16Ops_l113_3;
  assign _zz__zz_c1_term1_1_13 = {7'd0, _zz__zz_c1_term1_1_14};
  assign _zz_c1_term1_3 = _zz_c1_term1_1[4 : 0];
  assign _zz__zz_when_Fp16Ops_l222_8 = {1'd0, _zz_when_Fp16Ops_l222_6};
  assign _zz__zz_when_Fp16Ops_l222_8_1 = {1'd0, _zz_when_Fp16Ops_l222_7};
  assign _zz__zz_when_Fp16Ops_l222_8_2 = {1'd0, _zz_when_Fp16Ops_l222_6};
  assign _zz__zz_when_Fp16Ops_l222_8_3 = {1'd0, _zz_when_Fp16Ops_l222_7};
  assign _zz__zz_when_Fp16Ops_l288_5_1 = _zz_when_Fp16Ops_l288_4[11 : 2];
  assign _zz__zz_when_Fp16Ops_l288_5 = {1'd0, _zz__zz_when_Fp16Ops_l288_5_1};
  assign _zz__zz_when_Fp16Ops_l288_5_3 = _zz_when_Fp16Ops_l288_4[1];
  assign _zz__zz_when_Fp16Ops_l288_5_2 = {10'd0, _zz__zz_when_Fp16Ops_l288_5_3};
  assign _zz__zz_c1_interp_2 = ($signed(_zz__zz_c1_interp_2_1) - $signed(8'h0c));
  assign _zz__zz_c1_interp_2_1 = ($signed(_zz__zz_c1_interp_2_2) + $signed(_zz__zz_c1_interp_2_4));
  assign _zz__zz_c1_interp_2_2 = _zz__zz_c1_interp_2_3;
  assign _zz__zz_c1_interp_2_3 = {3'd0, _zz_c1_interp_1};
  assign _zz__zz_c1_interp_2_4 = _zz__zz_c1_interp_2_5;
  assign _zz__zz_c1_interp_2_5 = {4'd0, switch_Fp16Ops_l262_2};
  assign _zz__zz_c1_interp_2_6 = _zz__zz_c1_interp_2_7;
  assign _zz__zz_c1_interp_2_8 = when_Fp16Ops_l288_2;
  assign _zz__zz_c1_interp_2_7 = {7'd0, _zz__zz_c1_interp_2_8};
  assign _zz_c1_interp_4 = _zz_c1_interp_2[4 : 0];
  always @(posedge clk) begin
    if(_zz_1) begin
      ramMem[io_load_addr] <= io_load_data;
    end
  end

  always @(posedge clk) begin
    if(io_exec_en) begin
      ramMem_spinal_port1 <= ramMem[c0_base_addr];
    end
  end

  always @(posedge clk) begin
    if(io_exec_en) begin
      ramMem_spinal_port2 <= ramMem[c0_next_addr];
    end
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(io_load_en) begin
      _zz_1 = 1'b1;
    end
  end

  assign when_LutUnit_l59 = (io_load_en && (io_load_addr == 8'h0));
  assign FP16_255 = 16'h5bf8;
  assign FP16_ONE = 16'h3c00;
  assign FP16_ZERO = 16'h0;
  assign _zz_c0_diff = {(! reg_rmin[15]),reg_rmin[14 : 0]};
  assign _zz_when_Fp16Ops_l163 = io_exec_in[15];
  assign _zz_when_Fp16Ops_l163_1 = _zz_c0_diff[15];
  assign _zz_when_Fp16Ops_l203 = io_exec_in[14 : 10];
  assign _zz_when_Fp16Ops_l203_1 = _zz_c0_diff[14 : 10];
  assign when_Fp16Ops_l174 = (io_exec_in[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176 = (_zz_c0_diff[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168 = ((io_exec_in[14 : 10] == 5'h1f) && (io_exec_in[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170 = ((_zz_c0_diff[14 : 10] == 5'h1f) && (_zz_c0_diff[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160 = (((io_exec_in[14 : 10] == 5'h1f) && (io_exec_in[9 : 0] != 10'h0)) || ((_zz_c0_diff[14 : 10] == 5'h1f) && (_zz_c0_diff[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160) begin
      c0_diff = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162) begin
        if(when_Fp16Ops_l163) begin
          c0_diff = 16'h7e00;
        end else begin
          c0_diff = io_exec_in;
        end
      end else begin
        if(when_Fp16Ops_l168) begin
          c0_diff = io_exec_in;
        end else begin
          if(when_Fp16Ops_l170) begin
            c0_diff = _zz_c0_diff;
          end else begin
            if(when_Fp16Ops_l172) begin
              c0_diff = 16'h0;
            end else begin
              if(when_Fp16Ops_l174) begin
                c0_diff = _zz_c0_diff;
              end else begin
                if(when_Fp16Ops_l176) begin
                  c0_diff = io_exec_in;
                end else begin
                  if(when_Fp16Ops_l222) begin
                    c0_diff = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294) begin
                      c0_diff = {{_zz_c0_diff_1,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296) begin
                        c0_diff = {_zz_c0_diff_1,15'h0};
                      end else begin
                        c0_diff = {{_zz_c0_diff_1,_zz_c0_diff_5},_zz_c0_diff_4};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214 = {1'b1,io_exec_in[9 : 0]};
  assign _zz_when_Fp16Ops_l214_1 = {1'b1,_zz_c0_diff[9 : 0]};
  assign _zz_when_Fp16Ops_l214_2 = ((_zz_when_Fp16Ops_l203 < _zz_when_Fp16Ops_l203_1) || ((_zz_when_Fp16Ops_l203_1 == _zz_when_Fp16Ops_l203) && (_zz_when_Fp16Ops_l214 < _zz_when_Fp16Ops_l214_1)));
  assign _zz_c0_diff_1 = (_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l163_1 : _zz_when_Fp16Ops_l163);
  assign _zz_c0_diff_2 = (_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l203_1 : _zz_when_Fp16Ops_l203);
  assign _zz_when_Fp16Ops_l203_2 = (_zz_c0_diff_2 - (_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l203 : _zz_when_Fp16Ops_l203_1));
  assign _zz_when_Fp16Ops_l222 = {(_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l214_1 : _zz_when_Fp16Ops_l214),2'b00};
  assign when_Fp16Ops_l203 = (5'h0d <= _zz_when_Fp16Ops_l203_2);
  always @(*) begin
    if(when_Fp16Ops_l203) begin
      _zz_when_Fp16Ops_l222_1 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_1 = ({(_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l214 : _zz_when_Fp16Ops_l214_1),2'b00} >>> _zz_when_Fp16Ops_l203_2);
    end
  end

  assign when_Fp16Ops_l214 = (_zz_c0_diff_1 != (_zz_when_Fp16Ops_l214_2 ? _zz_when_Fp16Ops_l163 : _zz_when_Fp16Ops_l163_1));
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
  assign _zz_c0_diff_3 = ($signed(_zz__zz_c0_diff_3) + $signed(_zz__zz_c0_diff_3_6));
  always @(*) begin
    if(when_Fp16Ops_l288) begin
      _zz_c0_diff_4 = 10'h0;
    end else begin
      _zz_c0_diff_4 = _zz_when_Fp16Ops_l288_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l294 = ($signed(8'h1f) <= $signed(_zz_c0_diff_3));
  assign when_Fp16Ops_l296 = ($signed(_zz_c0_diff_3) <= $signed(8'h0));
  assign when_Fp16Ops_l162 = (when_Fp16Ops_l168 && when_Fp16Ops_l170);
  assign when_Fp16Ops_l172 = (when_Fp16Ops_l174 && when_Fp16Ops_l176);
  assign _zz_c0_below = reg_rmin[15];
  assign _zz_c0_below_1 = io_exec_in[15];
  assign _zz_c0_below_2 = reg_rmin[14 : 0];
  assign _zz_c0_below_3 = io_exec_in[14 : 0];
  assign c0_below = (((((! _zz_c0_below) && _zz_c0_below_1) && (! ((reg_rmin[14 : 0] == 15'h0) && (io_exec_in[14 : 0] == 15'h0)))) || (((! _zz_c0_below) && (! _zz_c0_below_1)) && (_zz_c0_below_3 < _zz_c0_below_2))) || ((_zz_c0_below && _zz_c0_below_1) && (_zz_c0_below_2 < _zz_c0_below_3)));
  assign _zz_c0_above = io_exec_in[15];
  assign _zz_c0_above_1 = reg_rmax[15];
  assign _zz_c0_above_2 = io_exec_in[14 : 0];
  assign _zz_c0_above_3 = reg_rmax[14 : 0];
  assign c0_above = (((((! _zz_c0_above) && _zz_c0_above_1) && (! ((io_exec_in[14 : 0] == 15'h0) && (reg_rmax[14 : 0] == 15'h0)))) || (((! _zz_c0_above) && (! _zz_c0_above_1)) && (_zz_c0_above_3 < _zz_c0_above_2))) || ((_zz_c0_above && _zz_c0_above_1) && (_zz_c0_above_2 < _zz_c0_above_3)));
  assign _zz_c0_norm_raw = (c0_diff[15] ^ reg_rinv[15]);
  assign _zz_when_Fp16Ops_l70 = (c0_diff[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_1 = (reg_rinv[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_2 = ((c0_diff[14 : 10] == 5'h1f) && (c0_diff[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_3 = ((reg_rinv[14 : 10] == 5'h1f) && (reg_rinv[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68 = (((c0_diff[14 : 10] == 5'h1f) && (c0_diff[9 : 0] != 10'h0)) || ((reg_rinv[14 : 10] == 5'h1f) && (reg_rinv[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68) begin
      c0_norm_raw = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70) begin
        c0_norm_raw = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72) begin
          c0_norm_raw = {{_zz_c0_norm_raw,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74) begin
            c0_norm_raw = {_zz_c0_norm_raw,15'h0};
          end else begin
            if(when_Fp16Ops_l120) begin
              c0_norm_raw = {{_zz_c0_norm_raw,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122) begin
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

  assign _zz_when_Fp16Ops_l100 = ({1'b1,c0_diff[9 : 0]} * {1'b1,reg_rinv[9 : 0]});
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
  assign _zz_c0_norm_raw_1 = ($signed(_zz__zz_c0_norm_raw_1) + $signed(_zz__zz_c0_norm_raw_1_12));
  always @(*) begin
    if(when_Fp16Ops_l113) begin
      _zz_c0_norm_raw_2 = 10'h0;
    end else begin
      _zz_c0_norm_raw_2 = _zz_when_Fp16Ops_l113_2[9 : 0];
    end
  end

  assign when_Fp16Ops_l120 = ($signed(8'h1f) <= $signed(_zz_c0_norm_raw_1));
  assign when_Fp16Ops_l122 = ($signed(_zz_c0_norm_raw_1) <= $signed(8'h0));
  assign when_Fp16Ops_l70 = ((_zz_when_Fp16Ops_l70_2 && _zz_when_Fp16Ops_l70_1) || (_zz_when_Fp16Ops_l70 && _zz_when_Fp16Ops_l70_3));
  assign when_Fp16Ops_l72 = (_zz_when_Fp16Ops_l70_2 || _zz_when_Fp16Ops_l70_3);
  assign when_Fp16Ops_l74 = (_zz_when_Fp16Ops_l70 || _zz_when_Fp16Ops_l70_1);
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

  assign _zz_c0_mapped = (c0_norm[15] ^ FP16_255[15]);
  assign _zz_when_Fp16Ops_l70_4 = (c0_norm[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_5 = (FP16_255[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_6 = ((c0_norm[14 : 10] == 5'h1f) && (c0_norm[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_7 = ((FP16_255[14 : 10] == 5'h1f) && (FP16_255[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_1 = (((c0_norm[14 : 10] == 5'h1f) && (c0_norm[9 : 0] != 10'h0)) || ((FP16_255[14 : 10] == 5'h1f) && (FP16_255[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_1) begin
      c0_mapped = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_1) begin
        c0_mapped = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_1) begin
          c0_mapped = {{_zz_c0_mapped,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_1) begin
            c0_mapped = {_zz_c0_mapped,15'h0};
          end else begin
            if(when_Fp16Ops_l120_1) begin
              c0_mapped = {{_zz_c0_mapped,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_1) begin
                c0_mapped = {_zz_c0_mapped,15'h0};
              end else begin
                c0_mapped = {{_zz_c0_mapped,_zz_c0_mapped_3},_zz_c0_mapped_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_1 = ({1'b1,c0_norm[9 : 0]} * {1'b1,FP16_255[9 : 0]});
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
  assign _zz_c0_mapped_1 = ($signed(_zz__zz_c0_mapped_1) + $signed(_zz__zz_c0_mapped_1_12));
  always @(*) begin
    if(when_Fp16Ops_l113_1) begin
      _zz_c0_mapped_2 = 10'h0;
    end else begin
      _zz_c0_mapped_2 = _zz_when_Fp16Ops_l113_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_1 = ($signed(8'h1f) <= $signed(_zz_c0_mapped_1));
  assign when_Fp16Ops_l122_1 = ($signed(_zz_c0_mapped_1) <= $signed(8'h0));
  assign when_Fp16Ops_l70_1 = ((_zz_when_Fp16Ops_l70_6 && _zz_when_Fp16Ops_l70_5) || (_zz_when_Fp16Ops_l70_4 && _zz_when_Fp16Ops_l70_7));
  assign when_Fp16Ops_l72_1 = (_zz_when_Fp16Ops_l70_6 || _zz_when_Fp16Ops_l70_7);
  assign when_Fp16Ops_l74_1 = (_zz_when_Fp16Ops_l70_4 || _zz_when_Fp16Ops_l70_5);
  assign c0_exp_u = c0_mapped[14 : 10];
  assign c0_man_u = c0_mapped[9 : 0];
  assign c0_sign_b = c0_mapped[15];
  assign c0_full = {1'b1,c0_man_u};
  always @(*) begin
    c0_idx = 8'h0;
    if(when_LutUnit_l137) begin
      c0_idx = 8'h0;
    end else begin
      if(when_LutUnit_l140) begin
        c0_idx = 8'hff;
      end else begin
        if(when_LutUnit_l144) begin
          c0_idx = 8'h0;
        end else begin
          if(when_LutUnit_l163) begin
            c0_idx = 8'h01;
          end else begin
            if(when_LutUnit_l167) begin
              c0_idx = {6'd0, _zz_c0_idx};
            end else begin
              if(when_LutUnit_l170) begin
                c0_idx = {5'd0, _zz_c0_idx_1};
              end else begin
                if(when_LutUnit_l173) begin
                  c0_idx = {4'd0, _zz_c0_idx_2};
                end else begin
                  if(when_LutUnit_l176) begin
                    c0_idx = {3'd0, _zz_c0_idx_3};
                  end else begin
                    if(when_LutUnit_l179) begin
                      c0_idx = {2'd0, _zz_c0_idx_4};
                    end else begin
                      if(when_LutUnit_l182) begin
                        c0_idx = {1'd0, _zz_c0_idx_5};
                      end else begin
                        c0_idx = c0_full[10 : 3];
                      end
                    end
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
    c0_frac = 8'h0;
    if(when_LutUnit_l137) begin
      c0_frac = 8'h0;
    end else begin
      if(when_LutUnit_l140) begin
        c0_frac = 8'h0;
      end else begin
        if(when_LutUnit_l144) begin
          if(when_LutUnit_l151) begin
            c0_frac = c0_full[10 : 3];
          end else begin
            if(when_LutUnit_l152) begin
              c0_frac = {c0_full[10 : 4],1'b0};
            end else begin
              if(when_LutUnit_l153) begin
                c0_frac = {c0_full[10 : 5],2'b00};
              end else begin
                if(when_LutUnit_l154) begin
                  c0_frac = {c0_full[10 : 6],3'b000};
                end else begin
                  if(when_LutUnit_l155) begin
                    c0_frac = {c0_full[10 : 7],4'b0000};
                  end else begin
                    if(when_LutUnit_l156) begin
                      c0_frac = {c0_full[10 : 8],5'h0};
                    end else begin
                      if(when_LutUnit_l157) begin
                        c0_frac = {c0_full[10 : 9],6'h0};
                      end else begin
                        if(when_LutUnit_l158) begin
                          c0_frac = {c0_full[10 : 10],7'h0};
                        end else begin
                          c0_frac = 8'h0;
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end else begin
          if(when_LutUnit_l163) begin
            c0_frac = c0_full[9 : 2];
          end else begin
            if(when_LutUnit_l167) begin
              c0_frac = c0_full[8 : 1];
            end else begin
              if(when_LutUnit_l170) begin
                c0_frac = c0_full[7 : 0];
              end else begin
                if(when_LutUnit_l173) begin
                  c0_frac = {c0_full[6 : 0],1'b0};
                end else begin
                  if(when_LutUnit_l176) begin
                    c0_frac = {c0_full[5 : 0],2'b00};
                  end else begin
                    if(when_LutUnit_l179) begin
                      c0_frac = {c0_full[4 : 0],3'b000};
                    end else begin
                      if(when_LutUnit_l182) begin
                        c0_frac = {c0_full[3 : 0],4'b0000};
                      end else begin
                        c0_frac = {c0_full[2 : 0],5'h0};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_LutUnit_l137 = (c0_sign_b || (c0_exp_u == 5'h0));
  assign _zz_when_LutUnit_l151 = (5'h11 - c0_exp_u);
  assign when_LutUnit_l151 = (_zz_when_LutUnit_l151 <= 5'h03);
  assign when_LutUnit_l152 = (_zz_when_LutUnit_l151 == 5'h04);
  assign when_LutUnit_l153 = (_zz_when_LutUnit_l151 == 5'h05);
  assign when_LutUnit_l154 = (_zz_when_LutUnit_l151 == 5'h06);
  assign when_LutUnit_l155 = (_zz_when_LutUnit_l151 == 5'h07);
  assign when_LutUnit_l156 = (_zz_when_LutUnit_l151 == 5'h08);
  assign when_LutUnit_l157 = (_zz_when_LutUnit_l151 == 5'h09);
  assign when_LutUnit_l158 = (_zz_when_LutUnit_l151 == 5'h0a);
  assign _zz_when_LutUnit_l163 = (c0_exp_u - 5'h0f);
  assign when_LutUnit_l163 = (_zz_when_LutUnit_l163 == 5'h0);
  assign when_LutUnit_l167 = (_zz_when_LutUnit_l163 == 5'h01);
  assign when_LutUnit_l170 = (_zz_when_LutUnit_l163 == 5'h02);
  assign when_LutUnit_l173 = (_zz_when_LutUnit_l163 == 5'h03);
  assign when_LutUnit_l176 = (_zz_when_LutUnit_l163 == 5'h04);
  assign when_LutUnit_l179 = (_zz_when_LutUnit_l163 == 5'h05);
  assign when_LutUnit_l182 = (_zz_when_LutUnit_l163 == 5'h06);
  assign when_LutUnit_l140 = (5'h17 <= c0_exp_u);
  assign when_LutUnit_l144 = (c0_exp_u < 5'h0f);
  assign c0_base_addr = (c0_above ? 8'hff : ((8'hfe < c0_idx) ? 8'hfe : c0_idx));
  assign c0_next_addr = (c0_above ? 8'hff : _zz_c0_next_addr);
  assign when_LutUnit_l204 = (c0_frac == 8'h0);
  always @(*) begin
    if(when_LutUnit_l204) begin
      c0_frac_fp = FP16_ZERO;
    end else begin
      c0_frac_fp = {{1'b0,_zz_c0_frac_fp_2},_zz_c0_frac_fp_1};
    end
  end

  always @(*) begin
    _zz_c0_frac_fp = 3'b000;
    if(when_LutUnit_l210) begin
      _zz_c0_frac_fp = 3'b111;
    end else begin
      if(when_LutUnit_l211) begin
        _zz_c0_frac_fp = 3'b110;
      end else begin
        if(when_LutUnit_l212) begin
          _zz_c0_frac_fp = 3'b101;
        end else begin
          if(when_LutUnit_l213) begin
            _zz_c0_frac_fp = 3'b100;
          end else begin
            if(when_LutUnit_l214) begin
              _zz_c0_frac_fp = 3'b011;
            end else begin
              if(when_LutUnit_l215) begin
                _zz_c0_frac_fp = 3'b010;
              end else begin
                if(when_LutUnit_l216) begin
                  _zz_c0_frac_fp = 3'b001;
                end else begin
                  _zz_c0_frac_fp = 3'b000;
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_LutUnit_l210 = c0_frac[7];
  assign when_LutUnit_l211 = c0_frac[6];
  assign when_LutUnit_l212 = c0_frac[5];
  assign when_LutUnit_l213 = c0_frac[4];
  assign when_LutUnit_l214 = c0_frac[3];
  assign when_LutUnit_l215 = c0_frac[2];
  assign when_LutUnit_l216 = c0_frac[1];
  assign when_LutUnit_l222 = (_zz_c0_frac_fp == 3'b111);
  always @(*) begin
    if(when_LutUnit_l222) begin
      _zz_c0_frac_fp_1 = {c0_frac[6 : 0],3'b000};
    end else begin
      if(when_LutUnit_l223) begin
        _zz_c0_frac_fp_1 = {c0_frac[5 : 0],4'b0000};
      end else begin
        if(when_LutUnit_l224) begin
          _zz_c0_frac_fp_1 = {c0_frac[4 : 0],5'h0};
        end else begin
          if(when_LutUnit_l225) begin
            _zz_c0_frac_fp_1 = {c0_frac[3 : 0],6'h0};
          end else begin
            if(when_LutUnit_l226) begin
              _zz_c0_frac_fp_1 = {c0_frac[2 : 0],7'h0};
            end else begin
              if(when_LutUnit_l227) begin
                _zz_c0_frac_fp_1 = {c0_frac[1 : 0],8'h0};
              end else begin
                if(when_LutUnit_l228) begin
                  _zz_c0_frac_fp_1 = {c0_frac[0 : 0],9'h0};
                end else begin
                  _zz_c0_frac_fp_1 = 10'h0;
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_LutUnit_l223 = (_zz_c0_frac_fp == 3'b110);
  assign when_LutUnit_l224 = (_zz_c0_frac_fp == 3'b101);
  assign when_LutUnit_l225 = (_zz_c0_frac_fp == 3'b100);
  assign when_LutUnit_l226 = (_zz_c0_frac_fp == 3'b011);
  assign when_LutUnit_l227 = (_zz_c0_frac_fp == 3'b010);
  assign when_LutUnit_l228 = (_zz_c0_frac_fp == 3'b001);
  assign r1_base = ramMem_spinal_port1;
  assign r1_next = ramMem_spinal_port2;
  assign _zz_c1_one_m_frac = {(! r1_frac_fp[15]),r1_frac_fp[14 : 0]};
  assign _zz_when_Fp16Ops_l163_2 = FP16_ONE[15];
  assign _zz_when_Fp16Ops_l163_3 = _zz_c1_one_m_frac[15];
  assign _zz_when_Fp16Ops_l203_3 = FP16_ONE[14 : 10];
  assign _zz_when_Fp16Ops_l203_4 = _zz_c1_one_m_frac[14 : 10];
  assign when_Fp16Ops_l174_1 = (FP16_ONE[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_1 = (_zz_c1_one_m_frac[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_1 = ((FP16_ONE[14 : 10] == 5'h1f) && (FP16_ONE[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_1 = ((_zz_c1_one_m_frac[14 : 10] == 5'h1f) && (_zz_c1_one_m_frac[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_1 = (((FP16_ONE[14 : 10] == 5'h1f) && (FP16_ONE[9 : 0] != 10'h0)) || ((_zz_c1_one_m_frac[14 : 10] == 5'h1f) && (_zz_c1_one_m_frac[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_1) begin
      c1_one_m_frac = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_1) begin
        if(when_Fp16Ops_l163_1) begin
          c1_one_m_frac = 16'h7e00;
        end else begin
          c1_one_m_frac = FP16_ONE;
        end
      end else begin
        if(when_Fp16Ops_l168_1) begin
          c1_one_m_frac = FP16_ONE;
        end else begin
          if(when_Fp16Ops_l170_1) begin
            c1_one_m_frac = _zz_c1_one_m_frac;
          end else begin
            if(when_Fp16Ops_l172_1) begin
              c1_one_m_frac = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_1) begin
                c1_one_m_frac = _zz_c1_one_m_frac;
              end else begin
                if(when_Fp16Ops_l176_1) begin
                  c1_one_m_frac = FP16_ONE;
                end else begin
                  if(when_Fp16Ops_l222_1) begin
                    c1_one_m_frac = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_1) begin
                      c1_one_m_frac = {{_zz_c1_one_m_frac_1,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_1) begin
                        c1_one_m_frac = {_zz_c1_one_m_frac_1,15'h0};
                      end else begin
                        c1_one_m_frac = {{_zz_c1_one_m_frac_1,_zz_c1_one_m_frac_5},_zz_c1_one_m_frac_4};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_3 = {1'b1,FP16_ONE[9 : 0]};
  assign _zz_when_Fp16Ops_l214_4 = {1'b1,_zz_c1_one_m_frac[9 : 0]};
  assign _zz_when_Fp16Ops_l214_5 = ((_zz_when_Fp16Ops_l203_3 < _zz_when_Fp16Ops_l203_4) || ((_zz_when_Fp16Ops_l203_4 == _zz_when_Fp16Ops_l203_3) && (_zz_when_Fp16Ops_l214_3 < _zz_when_Fp16Ops_l214_4)));
  assign _zz_c1_one_m_frac_1 = (_zz_when_Fp16Ops_l214_5 ? _zz_when_Fp16Ops_l163_3 : _zz_when_Fp16Ops_l163_2);
  assign _zz_c1_one_m_frac_2 = (_zz_when_Fp16Ops_l214_5 ? _zz_when_Fp16Ops_l203_4 : _zz_when_Fp16Ops_l203_3);
  assign _zz_when_Fp16Ops_l203_5 = (_zz_c1_one_m_frac_2 - (_zz_when_Fp16Ops_l214_5 ? _zz_when_Fp16Ops_l203_3 : _zz_when_Fp16Ops_l203_4));
  assign _zz_when_Fp16Ops_l222_3 = {(_zz_when_Fp16Ops_l214_5 ? _zz_when_Fp16Ops_l214_4 : _zz_when_Fp16Ops_l214_3),2'b00};
  assign when_Fp16Ops_l203_1 = (5'h0d <= _zz_when_Fp16Ops_l203_5);
  always @(*) begin
    if(when_Fp16Ops_l203_1) begin
      _zz_when_Fp16Ops_l222_4 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_4 = ({(_zz_when_Fp16Ops_l214_5 ? _zz_when_Fp16Ops_l214_3 : _zz_when_Fp16Ops_l214_4),2'b00} >>> _zz_when_Fp16Ops_l203_5);
    end
  end

  assign when_Fp16Ops_l214_1 = (_zz_c1_one_m_frac_1 != (_zz_when_Fp16Ops_l214_5 ? _zz_when_Fp16Ops_l163_2 : _zz_when_Fp16Ops_l163_3));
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
  assign _zz_c1_one_m_frac_3 = ($signed(_zz__zz_c1_one_m_frac_3) + $signed(_zz__zz_c1_one_m_frac_3_6));
  always @(*) begin
    if(when_Fp16Ops_l288_1) begin
      _zz_c1_one_m_frac_4 = 10'h0;
    end else begin
      _zz_c1_one_m_frac_4 = _zz_when_Fp16Ops_l288_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_1 = ($signed(8'h1f) <= $signed(_zz_c1_one_m_frac_3));
  assign when_Fp16Ops_l296_1 = ($signed(_zz_c1_one_m_frac_3) <= $signed(8'h0));
  assign when_Fp16Ops_l162_1 = (when_Fp16Ops_l168_1 && when_Fp16Ops_l170_1);
  assign when_Fp16Ops_l172_1 = (when_Fp16Ops_l174_1 && when_Fp16Ops_l176_1);
  assign _zz_c1_term0 = (r1_base[15] ^ c1_one_m_frac[15]);
  assign _zz_when_Fp16Ops_l70_8 = (r1_base[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_9 = (c1_one_m_frac[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_10 = ((r1_base[14 : 10] == 5'h1f) && (r1_base[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_11 = ((c1_one_m_frac[14 : 10] == 5'h1f) && (c1_one_m_frac[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_2 = (((r1_base[14 : 10] == 5'h1f) && (r1_base[9 : 0] != 10'h0)) || ((c1_one_m_frac[14 : 10] == 5'h1f) && (c1_one_m_frac[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_2) begin
      c1_term0 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_2) begin
        c1_term0 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_2) begin
          c1_term0 = {{_zz_c1_term0,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_2) begin
            c1_term0 = {_zz_c1_term0,15'h0};
          end else begin
            if(when_Fp16Ops_l120_2) begin
              c1_term0 = {{_zz_c1_term0,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_2) begin
                c1_term0 = {_zz_c1_term0,15'h0};
              end else begin
                c1_term0 = {{_zz_c1_term0,_zz_c1_term0_3},_zz_c1_term0_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_2 = ({1'b1,r1_base[9 : 0]} * {1'b1,c1_one_m_frac[9 : 0]});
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
  assign _zz_c1_term0_1 = ($signed(_zz__zz_c1_term0_1) + $signed(_zz__zz_c1_term0_1_12));
  always @(*) begin
    if(when_Fp16Ops_l113_2) begin
      _zz_c1_term0_2 = 10'h0;
    end else begin
      _zz_c1_term0_2 = _zz_when_Fp16Ops_l113_8[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_2 = ($signed(8'h1f) <= $signed(_zz_c1_term0_1));
  assign when_Fp16Ops_l122_2 = ($signed(_zz_c1_term0_1) <= $signed(8'h0));
  assign when_Fp16Ops_l70_2 = ((_zz_when_Fp16Ops_l70_10 && _zz_when_Fp16Ops_l70_9) || (_zz_when_Fp16Ops_l70_8 && _zz_when_Fp16Ops_l70_11));
  assign when_Fp16Ops_l72_2 = (_zz_when_Fp16Ops_l70_10 || _zz_when_Fp16Ops_l70_11);
  assign when_Fp16Ops_l74_2 = (_zz_when_Fp16Ops_l70_8 || _zz_when_Fp16Ops_l70_9);
  assign _zz_c1_term1 = (r1_next[15] ^ r1_frac_fp[15]);
  assign _zz_when_Fp16Ops_l70_12 = (r1_next[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_13 = (r1_frac_fp[14 : 0] == 15'h0);
  assign _zz_when_Fp16Ops_l70_14 = ((r1_next[14 : 10] == 5'h1f) && (r1_next[9 : 0] == 10'h0));
  assign _zz_when_Fp16Ops_l70_15 = ((r1_frac_fp[14 : 10] == 5'h1f) && (r1_frac_fp[9 : 0] == 10'h0));
  assign when_Fp16Ops_l68_3 = (((r1_next[14 : 10] == 5'h1f) && (r1_next[9 : 0] != 10'h0)) || ((r1_frac_fp[14 : 10] == 5'h1f) && (r1_frac_fp[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l68_3) begin
      c1_term1 = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l70_3) begin
        c1_term1 = 16'h7e00;
      end else begin
        if(when_Fp16Ops_l72_3) begin
          c1_term1 = {{_zz_c1_term1,5'h1f},10'h0};
        end else begin
          if(when_Fp16Ops_l74_3) begin
            c1_term1 = {_zz_c1_term1,15'h0};
          end else begin
            if(when_Fp16Ops_l120_3) begin
              c1_term1 = {{_zz_c1_term1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l122_3) begin
                c1_term1 = {_zz_c1_term1,15'h0};
              end else begin
                c1_term1 = {{_zz_c1_term1,_zz_c1_term1_3},_zz_c1_term1_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l100_3 = ({1'b1,r1_next[9 : 0]} * {1'b1,r1_frac_fp[9 : 0]});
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
  assign _zz_c1_term1_1 = ($signed(_zz__zz_c1_term1_1) + $signed(_zz__zz_c1_term1_1_12));
  always @(*) begin
    if(when_Fp16Ops_l113_3) begin
      _zz_c1_term1_2 = 10'h0;
    end else begin
      _zz_c1_term1_2 = _zz_when_Fp16Ops_l113_11[9 : 0];
    end
  end

  assign when_Fp16Ops_l120_3 = ($signed(8'h1f) <= $signed(_zz_c1_term1_1));
  assign when_Fp16Ops_l122_3 = ($signed(_zz_c1_term1_1) <= $signed(8'h0));
  assign when_Fp16Ops_l70_3 = ((_zz_when_Fp16Ops_l70_14 && _zz_when_Fp16Ops_l70_13) || (_zz_when_Fp16Ops_l70_12 && _zz_when_Fp16Ops_l70_15));
  assign when_Fp16Ops_l72_3 = (_zz_when_Fp16Ops_l70_14 || _zz_when_Fp16Ops_l70_15);
  assign when_Fp16Ops_l74_3 = (_zz_when_Fp16Ops_l70_12 || _zz_when_Fp16Ops_l70_13);
  assign _zz_when_Fp16Ops_l163_4 = c1_term0[15];
  assign _zz_when_Fp16Ops_l163_5 = c1_term1[15];
  assign _zz_when_Fp16Ops_l203_6 = c1_term0[14 : 10];
  assign _zz_when_Fp16Ops_l203_7 = c1_term1[14 : 10];
  assign when_Fp16Ops_l174_2 = (c1_term0[14 : 0] == 15'h0);
  assign when_Fp16Ops_l176_2 = (c1_term1[14 : 0] == 15'h0);
  assign when_Fp16Ops_l168_2 = ((c1_term0[14 : 10] == 5'h1f) && (c1_term0[9 : 0] == 10'h0));
  assign when_Fp16Ops_l170_2 = ((c1_term1[14 : 10] == 5'h1f) && (c1_term1[9 : 0] == 10'h0));
  assign when_Fp16Ops_l160_2 = (((c1_term0[14 : 10] == 5'h1f) && (c1_term0[9 : 0] != 10'h0)) || ((c1_term1[14 : 10] == 5'h1f) && (c1_term1[9 : 0] != 10'h0)));
  always @(*) begin
    if(when_Fp16Ops_l160_2) begin
      c1_interp = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l162_2) begin
        if(when_Fp16Ops_l163_2) begin
          c1_interp = 16'h7e00;
        end else begin
          c1_interp = c1_term0;
        end
      end else begin
        if(when_Fp16Ops_l168_2) begin
          c1_interp = c1_term0;
        end else begin
          if(when_Fp16Ops_l170_2) begin
            c1_interp = c1_term1;
          end else begin
            if(when_Fp16Ops_l172_2) begin
              c1_interp = 16'h0;
            end else begin
              if(when_Fp16Ops_l174_2) begin
                c1_interp = c1_term1;
              end else begin
                if(when_Fp16Ops_l176_2) begin
                  c1_interp = c1_term0;
                end else begin
                  if(when_Fp16Ops_l222_2) begin
                    c1_interp = 16'h0;
                  end else begin
                    if(when_Fp16Ops_l294_2) begin
                      c1_interp = {{_zz_c1_interp,5'h1f},10'h0};
                    end else begin
                      if(when_Fp16Ops_l296_2) begin
                        c1_interp = {_zz_c1_interp,15'h0};
                      end else begin
                        c1_interp = {{_zz_c1_interp,_zz_c1_interp_4},_zz_c1_interp_3};
                      end
                    end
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
  assign _zz_when_Fp16Ops_l214_6 = {1'b1,c1_term0[9 : 0]};
  assign _zz_when_Fp16Ops_l214_7 = {1'b1,c1_term1[9 : 0]};
  assign _zz_when_Fp16Ops_l214_8 = ((_zz_when_Fp16Ops_l203_6 < _zz_when_Fp16Ops_l203_7) || ((_zz_when_Fp16Ops_l203_7 == _zz_when_Fp16Ops_l203_6) && (_zz_when_Fp16Ops_l214_6 < _zz_when_Fp16Ops_l214_7)));
  assign _zz_c1_interp = (_zz_when_Fp16Ops_l214_8 ? _zz_when_Fp16Ops_l163_5 : _zz_when_Fp16Ops_l163_4);
  assign _zz_c1_interp_1 = (_zz_when_Fp16Ops_l214_8 ? _zz_when_Fp16Ops_l203_7 : _zz_when_Fp16Ops_l203_6);
  assign _zz_when_Fp16Ops_l203_8 = (_zz_c1_interp_1 - (_zz_when_Fp16Ops_l214_8 ? _zz_when_Fp16Ops_l203_6 : _zz_when_Fp16Ops_l203_7));
  assign _zz_when_Fp16Ops_l222_6 = {(_zz_when_Fp16Ops_l214_8 ? _zz_when_Fp16Ops_l214_7 : _zz_when_Fp16Ops_l214_6),2'b00};
  assign when_Fp16Ops_l203_2 = (5'h0d <= _zz_when_Fp16Ops_l203_8);
  always @(*) begin
    if(when_Fp16Ops_l203_2) begin
      _zz_when_Fp16Ops_l222_7 = 13'h0;
    end else begin
      _zz_when_Fp16Ops_l222_7 = ({(_zz_when_Fp16Ops_l214_8 ? _zz_when_Fp16Ops_l214_6 : _zz_when_Fp16Ops_l214_7),2'b00} >>> _zz_when_Fp16Ops_l203_8);
    end
  end

  assign when_Fp16Ops_l214_2 = (_zz_c1_interp != (_zz_when_Fp16Ops_l214_8 ? _zz_when_Fp16Ops_l163_4 : _zz_when_Fp16Ops_l163_5));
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
  assign _zz_c1_interp_2 = ($signed(_zz__zz_c1_interp_2) + $signed(_zz__zz_c1_interp_2_6));
  always @(*) begin
    if(when_Fp16Ops_l288_2) begin
      _zz_c1_interp_3 = 10'h0;
    end else begin
      _zz_c1_interp_3 = _zz_when_Fp16Ops_l288_5[9 : 0];
    end
  end

  assign when_Fp16Ops_l294_2 = ($signed(8'h1f) <= $signed(_zz_c1_interp_2));
  assign when_Fp16Ops_l296_2 = ($signed(_zz_c1_interp_2) <= $signed(8'h0));
  assign when_Fp16Ops_l162_2 = (when_Fp16Ops_l168_2 && when_Fp16Ops_l170_2);
  assign when_Fp16Ops_l172_2 = (when_Fp16Ops_l174_2 && when_Fp16Ops_l176_2);
  assign c1_out = (r1_clamped ? r1_base : c1_interp);
  assign io_exec_done = r1_valid;
  assign io_exec_out = c1_out;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      reg_rmin <= 16'hc800;
      reg_rmax <= 16'h4800;
      reg_rinv <= 16'h2c00;
      r1_valid <= 1'b0;
      r1_frac_fp <= 16'h0;
      r1_clamped <= 1'b0;
    end else begin
      if(when_LutUnit_l59) begin
        reg_rmin <= io_range_min;
        reg_rmax <= io_range_max;
        reg_rinv <= io_range_inv;
      end
      if(io_exec_en) begin
        r1_valid <= 1'b1;
        r1_frac_fp <= c0_frac_fp;
        r1_clamped <= (c0_below || c0_above);
      end else begin
        r1_valid <= 1'b0;
      end
    end
  end


endmodule
