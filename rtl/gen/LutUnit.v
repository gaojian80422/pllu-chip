// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : LutUnit
// Git hash  : 88bb3a91a05eee176d8f6cd8ce4cd40cfcd3c2e3

`timescale 1ns/1ps

module LutUnit (
  input  wire          io_load_en,
  input  wire [7:0]    io_load_addr,
  input  wire [15:0]   io_load_data,
  input  wire [31:0]   io_range_min,
  input  wire [31:0]   io_range_max,
  input  wire [31:0]   io_range_inv,
  input  wire          io_exec_en,
  input  wire [15:0]   io_exec_in,
  input  wire          io_output_fp32,
  output wire          io_exec_done,
  output wire [15:0]   io_exec_out,
  output wire [31:0]   io_exec_out_fp32,
  input  wire          clk,
  input  wire          reset
);

  reg        [15:0]   ramMem_spinal_port1;
  reg        [15:0]   ramMem_spinal_port2;
  wire       [3:0]    _zz__zz_c0_in_fp32_6;
  wire       [3:0]    _zz__zz_c0_in_fp32_6_1;
  wire       [3:0]    _zz__zz_c0_in_fp32_6_2;
  wire       [4:0]    _zz__zz_c0_in_fp32_7;
  wire       [4:0]    _zz__zz_c0_in_fp32_7_1;
  wire       [4:0]    _zz__zz_c0_in_fp32_7_2;
  wire       [4:0]    _zz__zz_c0_in_fp32_7_3;
  wire       [7:0]    _zz_c0_in_fp32_8;
  wire       [7:0]    _zz_c0_in_fp32_9;
  wire       [10:0]   _zz_c0_in_fp32_10;
  wire       [10:0]   _zz_c0_in_fp32_11;
  wire       [7:0]    _zz_c0_in_fp32_12;
  wire       [7:0]    _zz_c0_in_fp32_13;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_2_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_2_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_2_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_5;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_5_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_5_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_6;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_6_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_6_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_9;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_9_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_9_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_10;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_10_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_10_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_10_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_10_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_10_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_10_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_10_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_10_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_1_1;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_1_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_1_3;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_1_4;
  wire       [9:0]    _zz__zz_c0_diff_3;
  wire       [9:0]    _zz__zz_c0_diff_3_1;
  wire       [9:0]    _zz__zz_c0_diff_3_2;
  wire       [9:0]    _zz__zz_c0_diff_3_3;
  wire       [9:0]    _zz__zz_c0_diff_3_4;
  wire       [9:0]    _zz__zz_c0_diff_3_5;
  wire       [9:0]    _zz__zz_c0_diff_3_6;
  wire       [9:0]    _zz__zz_c0_diff_3_7;
  wire       [0:0]    _zz__zz_c0_diff_3_8;
  wire       [7:0]    _zz_c0_diff_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_2_2;
  wire       [9:0]    _zz__zz_c0_norm_raw_1;
  wire       [9:0]    _zz__zz_c0_norm_raw_1_1;
  wire       [9:0]    _zz__zz_c0_norm_raw_1_2;
  wire       [9:0]    _zz__zz_c0_norm_raw_1_3;
  wire       [9:0]    _zz__zz_c0_norm_raw_1_4;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_5;
  wire       [9:0]    _zz__zz_c0_norm_raw_1_6;
  wire       [9:0]    _zz__zz_c0_norm_raw_1_7;
  wire       [7:0]    _zz__zz_c0_norm_raw_1_8;
  wire       [9:0]    _zz__zz_c0_norm_raw_1_9;
  wire       [9:0]    _zz__zz_c0_norm_raw_1_10;
  wire       [0:0]    _zz__zz_c0_norm_raw_1_11;
  wire       [9:0]    _zz__zz_c0_norm_raw_1_12;
  wire       [9:0]    _zz__zz_c0_norm_raw_1_13;
  wire       [0:0]    _zz__zz_c0_norm_raw_1_14;
  wire       [7:0]    _zz_c0_norm_raw_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_5_2;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1_1;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1_2;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1_3;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1_4;
  wire       [7:0]    _zz__zz_c1_mapped_fp32_1_5;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1_6;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1_7;
  wire       [7:0]    _zz__zz_c1_mapped_fp32_1_8;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1_9;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1_10;
  wire       [0:0]    _zz__zz_c1_mapped_fp32_1_11;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1_12;
  wire       [9:0]    _zz__zz_c1_mapped_fp32_1_13;
  wire       [0:0]    _zz__zz_c1_mapped_fp32_1_14;
  wire       [7:0]    _zz_c1_mapped_fp32_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_1;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_2;
  wire       [4:0]    _zz__zz_c1_mapped_3;
  wire       [5:0]    _zz__zz_c1_mapped_3_1;
  wire       [5:0]    _zz__zz_c1_mapped_3_2;
  wire       [5:0]    _zz__zz_c1_mapped_3_3;
  wire       [32:0]   _zz__zz_c1_mapped_8;
  wire       [32:0]   _zz__zz_c1_mapped_8_1;
  wire       [10:0]   _zz__zz_c1_mapped_10;
  wire       [10:0]   _zz__zz_c1_mapped_10_1;
  wire       [0:0]    _zz__zz_c1_mapped_10_2;
  wire       [9:0]    _zz__zz_c1_mapped_12;
  wire       [9:0]    _zz__zz_c1_mapped_12_1;
  wire       [0:0]    _zz__zz_c1_mapped_12_2;
  wire       [4:0]    _zz_c1_mapped_14;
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
  wire       [3:0]    _zz__zz_p1_frac_fp32_4;
  wire       [3:0]    _zz__zz_p1_frac_fp32_4_1;
  wire       [3:0]    _zz__zz_p1_frac_fp32_4_2;
  wire       [4:0]    _zz__zz_p1_frac_fp32_5;
  wire       [4:0]    _zz__zz_p1_frac_fp32_5_1;
  wire       [4:0]    _zz__zz_p1_frac_fp32_5_2;
  wire       [4:0]    _zz__zz_p1_frac_fp32_5_3;
  wire       [7:0]    _zz__zz_p1_frac_fp32;
  wire       [7:0]    _zz__zz_p1_frac_fp32_1;
  wire       [10:0]   _zz__zz_p1_frac_fp32_2;
  wire       [10:0]   _zz__zz_p1_frac_fp32_3;
  wire       [7:0]    _zz__zz_p1_frac_fp32_6;
  wire       [7:0]    _zz__zz_p1_frac_fp32_7;
  wire       [3:0]    _zz__zz_r2_base_fp32_6;
  wire       [3:0]    _zz__zz_r2_base_fp32_6_1;
  wire       [3:0]    _zz__zz_r2_base_fp32_6_2;
  wire       [4:0]    _zz__zz_r2_base_fp32_7;
  wire       [4:0]    _zz__zz_r2_base_fp32_7_1;
  wire       [4:0]    _zz__zz_r2_base_fp32_7_2;
  wire       [4:0]    _zz__zz_r2_base_fp32_7_3;
  wire       [7:0]    _zz_r2_base_fp32_8;
  wire       [7:0]    _zz_r2_base_fp32_9;
  wire       [10:0]   _zz_r2_base_fp32_10;
  wire       [10:0]   _zz_r2_base_fp32_11;
  wire       [7:0]    _zz_r2_base_fp32_12;
  wire       [7:0]    _zz_r2_base_fp32_13;
  wire       [3:0]    _zz__zz_r2_next_fp32_6;
  wire       [3:0]    _zz__zz_r2_next_fp32_6_1;
  wire       [3:0]    _zz__zz_r2_next_fp32_6_2;
  wire       [4:0]    _zz__zz_r2_next_fp32_7;
  wire       [4:0]    _zz__zz_r2_next_fp32_7_1;
  wire       [4:0]    _zz__zz_r2_next_fp32_7_2;
  wire       [4:0]    _zz__zz_r2_next_fp32_7_3;
  wire       [7:0]    _zz_r2_next_fp32_8;
  wire       [7:0]    _zz_r2_next_fp32_9;
  wire       [10:0]   _zz_r2_next_fp32_10;
  wire       [10:0]   _zz_r2_next_fp32_11;
  wire       [7:0]    _zz_r2_next_fp32_12;
  wire       [7:0]    _zz_r2_next_fp32_13;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_5;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_5_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_5_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_5_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_16;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_16_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_16_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_17;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_17_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_17_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_20;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_20_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_20_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_21;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_21_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_21_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_21_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_21_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_21_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_21_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_21_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_21_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_2_1;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_2_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_2_3;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_2_4;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_3_1;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_3_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_3_3;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_3_4;
  wire       [9:0]    _zz__zz_c2_one_m_frac_fp32_3;
  wire       [9:0]    _zz__zz_c2_one_m_frac_fp32_3_1;
  wire       [9:0]    _zz__zz_c2_one_m_frac_fp32_3_2;
  wire       [9:0]    _zz__zz_c2_one_m_frac_fp32_3_3;
  wire       [9:0]    _zz__zz_c2_one_m_frac_fp32_3_4;
  wire       [9:0]    _zz__zz_c2_one_m_frac_fp32_3_5;
  wire       [9:0]    _zz__zz_c2_one_m_frac_fp32_3_6;
  wire       [9:0]    _zz__zz_c2_one_m_frac_fp32_3_7;
  wire       [0:0]    _zz__zz_c2_one_m_frac_fp32_3_8;
  wire       [7:0]    _zz_c2_one_m_frac_fp32_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_8;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_8_2;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1_1;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1_2;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1_3;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1_4;
  wire       [7:0]    _zz__zz_c2_term0_fp32_1_5;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1_6;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1_7;
  wire       [7:0]    _zz__zz_c2_term0_fp32_1_8;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1_9;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1_10;
  wire       [0:0]    _zz__zz_c2_term0_fp32_1_11;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1_12;
  wire       [9:0]    _zz__zz_c2_term0_fp32_1_13;
  wire       [0:0]    _zz__zz_c2_term0_fp32_1_14;
  wire       [7:0]    _zz_c2_term0_fp32_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_11;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l581_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l581_11_2;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1_1;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1_2;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1_3;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1_4;
  wire       [7:0]    _zz__zz_c2_term1_fp32_1_5;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1_6;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1_7;
  wire       [7:0]    _zz__zz_c2_term1_fp32_1_8;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1_9;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1_10;
  wire       [0:0]    _zz__zz_c2_term1_fp32_1_11;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1_12;
  wire       [9:0]    _zz__zz_c2_term1_fp32_1_13;
  wire       [0:0]    _zz__zz_c2_term1_fp32_1_14;
  wire       [7:0]    _zz_c2_term1_fp32_3;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_8;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_8_1;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_8_2;
  wire       [26:0]   _zz__zz_when_Fp16Ops_l342_8_3;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_27;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_27_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_27_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_28;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_28_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_28_2;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_31;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_31_1;
  wire       [3:0]    _zz__zz_when_Fp16Ops_l372_31_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_32;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_32_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_32_2;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_32_3;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_32_4;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l372_32_5;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_32_6;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_32_7;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l372_32_8;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_4;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_4_1;
  wire       [4:0]    _zz__zz_when_Fp16Ops_l389_4_2;
  wire       [5:0]    _zz__zz_when_Fp16Ops_l389_4_3;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_5;
  wire       [22:0]   _zz__zz_when_Fp16Ops_l389_5_1;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l389_5_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l389_5_3;
  wire       [9:0]    _zz__zz_c2_interp_fp32_2;
  wire       [9:0]    _zz__zz_c2_interp_fp32_2_1;
  wire       [9:0]    _zz__zz_c2_interp_fp32_2_2;
  wire       [9:0]    _zz__zz_c2_interp_fp32_2_3;
  wire       [9:0]    _zz__zz_c2_interp_fp32_2_4;
  wire       [9:0]    _zz__zz_c2_interp_fp32_2_5;
  wire       [9:0]    _zz__zz_c2_interp_fp32_2_6;
  wire       [9:0]    _zz__zz_c2_interp_fp32_2_7;
  wire       [0:0]    _zz__zz_c2_interp_fp32_2_8;
  wire       [7:0]    _zz_c2_interp_fp32_4;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_1_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l473_1_2;
  wire       [7:0]    _zz__zz_when_Fp16Ops_l473_1_3;
  wire       [4:0]    _zz__zz_io_exec_out_4;
  wire       [5:0]    _zz__zz_io_exec_out_4_1;
  wire       [5:0]    _zz__zz_io_exec_out_4_2;
  wire       [5:0]    _zz__zz_io_exec_out_4_3;
  wire       [32:0]   _zz__zz_io_exec_out_9;
  wire       [32:0]   _zz__zz_io_exec_out_9_1;
  wire       [10:0]   _zz__zz_io_exec_out_10;
  wire       [10:0]   _zz__zz_io_exec_out_10_1;
  wire       [0:0]    _zz__zz_io_exec_out_10_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l499_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l499_2_2;
  wire       [4:0]    _zz__zz_io_exec_out;
  reg                 _zz_1;
  reg        [31:0]   reg_rmin;
  reg        [31:0]   reg_rmax;
  reg        [31:0]   reg_rinv;
  wire                when_LutUnit_l70;
  wire       [15:0]   FP16_ZERO;
  wire       [31:0]   FP32_255;
  wire       [31:0]   FP32_ONE;
  wire       [31:0]   FP32_ZERO;
  reg        [31:0]   c0_in_fp32;
  wire                _zz_c0_in_fp32;
  wire       [4:0]    _zz_c0_in_fp32_1;
  wire       [9:0]    _zz_c0_in_fp32_2;
  wire                when_Fp16Ops_l230;
  wire                when_Fp16Ops_l231;
  wire       [15:0]   _zz_when_Fp16Ops_l90;
  wire       [7:0]    _zz_c0_in_fp32_3;
  wire                _zz_c0_in_fp32_4;
  wire       [7:0]    _zz_when_Fp16Ops_l90_1;
  wire       [3:0]    _zz_when_Fp16Ops_l90_2;
  wire                _zz_when_Fp16Ops_l90_3;
  wire       [3:0]    _zz_when_Fp16Ops_l90_4;
  reg        [2:0]    _zz_c0_in_fp32_5;
  wire                when_Fp16Ops_l90;
  wire                when_Fp16Ops_l92;
  wire                when_Fp16Ops_l94;
  wire                when_Fp16Ops_l96;
  wire       [3:0]    _zz_c0_in_fp32_6;
  wire       [4:0]    _zz_c0_in_fp32_7;
  wire                when_Fp16Ops_l243;
  wire       [31:0]   _zz_c0_diff;
  reg        [31:0]   c0_diff;
  wire                _zz_when_Fp16Ops_l284;
  wire                _zz_when_Fp16Ops_l284_1;
  wire       [7:0]    _zz_when_Fp16Ops_l323;
  wire       [7:0]    _zz_when_Fp16Ops_l323_1;
  wire                when_Fp16Ops_l295;
  wire                when_Fp16Ops_l297;
  wire                when_Fp16Ops_l289;
  wire                when_Fp16Ops_l291;
  wire                when_Fp16Ops_l280;
  wire                when_Fp16Ops_l284;
  wire       [23:0]   _zz_when_Fp16Ops_l334;
  wire       [23:0]   _zz_when_Fp16Ops_l334_1;
  wire                _zz_when_Fp16Ops_l334_2;
  wire                _zz_c0_diff_1;
  wire       [7:0]    _zz_c0_diff_2;
  wire       [7:0]    _zz_when_Fp16Ops_l323_2;
  wire       [25:0]   _zz_when_Fp16Ops_l342;
  reg        [25:0]   _zz_when_Fp16Ops_l342_1;
  wire                when_Fp16Ops_l323;
  wire                when_Fp16Ops_l334;
  reg        [26:0]   _zz_when_Fp16Ops_l342_2;
  wire                when_Fp16Ops_l342;
  wire       [47:0]   _zz_when_Fp16Ops_l372;
  wire       [31:0]   _zz_when_Fp16Ops_l372_1;
  wire       [15:0]   _zz_when_Fp16Ops_l372_2;
  wire                _zz_when_Fp16Ops_l372_3;
  wire       [15:0]   _zz_when_Fp16Ops_l90_5;
  wire       [7:0]    _zz_when_Fp16Ops_l90_6;
  wire                _zz_when_Fp16Ops_l90_7;
  wire       [7:0]    _zz_when_Fp16Ops_l90_8;
  wire       [3:0]    _zz_when_Fp16Ops_l90_9;
  wire                _zz_when_Fp16Ops_l90_10;
  wire       [3:0]    _zz_when_Fp16Ops_l90_11;
  reg        [2:0]    _zz_when_Fp16Ops_l372_4;
  wire                when_Fp16Ops_l90_1;
  wire                when_Fp16Ops_l92_1;
  wire                when_Fp16Ops_l94_1;
  wire                when_Fp16Ops_l96_1;
  wire       [3:0]    _zz_when_Fp16Ops_l372_5;
  wire       [4:0]    _zz_when_Fp16Ops_l372_6;
  wire       [15:0]   _zz_when_Fp16Ops_l90_12;
  wire       [7:0]    _zz_when_Fp16Ops_l90_13;
  wire                _zz_when_Fp16Ops_l372_7;
  wire       [7:0]    _zz_when_Fp16Ops_l90_14;
  wire       [3:0]    _zz_when_Fp16Ops_l90_15;
  wire                _zz_when_Fp16Ops_l90_16;
  wire       [3:0]    _zz_when_Fp16Ops_l90_17;
  reg        [2:0]    _zz_when_Fp16Ops_l372_8;
  wire                when_Fp16Ops_l90_2;
  wire                when_Fp16Ops_l92_2;
  wire                when_Fp16Ops_l94_2;
  wire                when_Fp16Ops_l96_2;
  wire       [3:0]    _zz_when_Fp16Ops_l372_9;
  wire       [5:0]    _zz_when_Fp16Ops_l372_10;
  reg        [26:0]   _zz_when_Fp16Ops_l389;
  wire                when_Fp16Ops_l372;
  wire                when_Fp16Ops_l374;
  wire       [23:0]   _zz_when_Fp16Ops_l389_1;
  wire                when_Fp16Ops_l389;
  wire       [9:0]    _zz_c0_diff_3;
  reg        [22:0]   _zz_c0_diff_4;
  wire                when_Fp16Ops_l395;
  wire                when_Fp16Ops_l397;
  wire                when_Fp16Ops_l283;
  wire                when_Fp16Ops_l293;
  wire                _zz_when_Fp16Ops_l525;
  wire                _zz_when_Fp16Ops_l525_1;
  wire       [30:0]   _zz_c0_below;
  wire       [30:0]   _zz_c0_below_1;
  wire                _zz_c0_below_2;
  wire                _zz_c0_below_3;
  reg                 c0_below;
  wire                when_Fp16Ops_l521;
  wire                when_Fp16Ops_l523;
  wire                when_Fp16Ops_l525;
  wire                when_Fp16Ops_l528;
  wire                when_Fp16Ops_l530;
  wire                _zz_when_Fp16Ops_l525_2;
  wire                _zz_when_Fp16Ops_l525_3;
  wire       [30:0]   _zz_c0_above;
  wire       [30:0]   _zz_c0_above_1;
  wire                _zz_c0_above_2;
  wire                _zz_c0_above_3;
  reg                 c0_above;
  wire                when_Fp16Ops_l521_1;
  wire                when_Fp16Ops_l523_1;
  wire                when_Fp16Ops_l525_1;
  wire                when_Fp16Ops_l528_1;
  wire                when_Fp16Ops_l530_1;
  reg        [31:0]   c0_norm_raw;
  wire                _zz_c0_norm_raw;
  wire                when_Fp16Ops_l546;
  wire       [47:0]   _zz_when_Fp16Ops_l568;
  wire                when_Fp16Ops_l568;
  reg        [22:0]   _zz_when_Fp16Ops_l581;
  reg                 _zz_when_Fp16Ops_l581_1;
  wire       [23:0]   _zz_when_Fp16Ops_l581_2;
  wire                when_Fp16Ops_l581;
  wire       [9:0]    _zz_c0_norm_raw_1;
  reg        [22:0]   _zz_c0_norm_raw_2;
  wire                when_Fp16Ops_l584;
  wire                when_Fp16Ops_l586;
  wire                when_Fp16Ops_l548;
  wire                when_Fp16Ops_l550;
  wire                when_Fp16Ops_l552;
  reg        [31:0]   c0_norm;
  reg                 p0_valid;
  reg        [31:0]   p0_norm;
  reg                 p0_above;
  reg                 p0_clamped;
  reg                 p0_output_fp32;
  reg        [31:0]   c1_mapped_fp32;
  wire                _zz_c1_mapped_fp32;
  wire                when_Fp16Ops_l546_1;
  wire       [47:0]   _zz_when_Fp16Ops_l568_1;
  wire                when_Fp16Ops_l568_1;
  reg        [22:0]   _zz_when_Fp16Ops_l581_3;
  reg                 _zz_when_Fp16Ops_l581_4;
  wire       [23:0]   _zz_when_Fp16Ops_l581_5;
  wire                when_Fp16Ops_l581_1;
  wire       [9:0]    _zz_c1_mapped_fp32_1;
  reg        [22:0]   _zz_c1_mapped_fp32_2;
  wire                when_Fp16Ops_l584_1;
  wire                when_Fp16Ops_l586_1;
  wire                when_Fp16Ops_l548_1;
  wire                when_Fp16Ops_l550_1;
  wire                when_Fp16Ops_l552_1;
  reg        [15:0]   c1_mapped;
  wire                _zz_c1_mapped;
  wire       [23:0]   _zz_c1_mapped_1;
  wire       [9:0]    _zz_when_Fp16Ops_l473;
  wire                when_Fp16Ops_l473;
  wire                when_Fp16Ops_l461;
  wire                when_Fp16Ops_l467;
  wire       [31:0]   _zz_c1_mapped_2;
  wire       [4:0]    _zz_c1_mapped_3;
  wire       [31:0]   _zz_c1_mapped_4;
  reg        [9:0]    _zz_c1_mapped_5;
  reg                 _zz_c1_mapped_6;
  reg                 _zz_c1_mapped_7;
  reg                 _zz_c1_mapped_8;
  reg        [9:0]    _zz_c1_mapped_9;
  wire       [10:0]   _zz_c1_mapped_10;
  wire                _zz_c1_mapped_11;
  wire       [9:0]    _zz_c1_mapped_12;
  wire       [9:0]    _zz_c1_mapped_13;
  wire                when_Fp16Ops_l496;
  wire                when_Fp16Ops_l497;
  wire                when_Fp16Ops_l498;
  wire                when_Fp16Ops_l499;
  wire                when_Fp16Ops_l500;
  wire                when_Fp16Ops_l501;
  wire       [4:0]    c1_exp_u;
  wire       [9:0]    c1_man_u;
  wire                c1_sign_b;
  wire       [10:0]   c1_full;
  reg        [7:0]    c1_idx;
  reg        [7:0]    c1_frac;
  wire                when_LutUnit_l155;
  wire       [4:0]    _zz_when_LutUnit_l164;
  wire                when_LutUnit_l164;
  wire                when_LutUnit_l165;
  wire                when_LutUnit_l166;
  wire                when_LutUnit_l167;
  wire                when_LutUnit_l168;
  wire                when_LutUnit_l169;
  wire                when_LutUnit_l170;
  wire                when_LutUnit_l171;
  wire       [4:0]    _zz_when_LutUnit_l175;
  wire                when_LutUnit_l175;
  wire                when_LutUnit_l178;
  wire                when_LutUnit_l181;
  wire                when_LutUnit_l184;
  wire                when_LutUnit_l187;
  wire                when_LutUnit_l190;
  wire                when_LutUnit_l193;
  wire                when_LutUnit_l158;
  wire                when_LutUnit_l161;
  wire       [7:0]    c1_base_addr;
  wire       [7:0]    c1_next_addr;
  reg        [15:0]   c1_frac_fp;
  wire                when_LutUnit_l208;
  reg        [2:0]    _zz_c1_frac_fp;
  wire                when_LutUnit_l213;
  wire                when_LutUnit_l214;
  wire                when_LutUnit_l215;
  wire                when_LutUnit_l216;
  wire                when_LutUnit_l217;
  wire                when_LutUnit_l218;
  wire                when_LutUnit_l219;
  reg        [9:0]    _zz_c1_frac_fp_1;
  wire                when_LutUnit_l224;
  wire                when_LutUnit_l225;
  wire                when_LutUnit_l226;
  wire                when_LutUnit_l227;
  wire                when_LutUnit_l228;
  wire                when_LutUnit_l229;
  wire                when_LutUnit_l230;
  wire       [15:0]   r2_base;
  wire       [15:0]   r2_next;
  reg                 p1_valid;
  reg        [15:0]   p1_frac_fp;
  reg        [31:0]   p1_frac_fp32;
  reg                 p1_clamped;
  reg                 p1_output_fp32;
  reg        [31:0]   _zz_p1_frac_fp32;
  wire                _zz_p1_frac_fp32_1;
  wire       [4:0]    _zz_when_Fp16Ops_l230;
  wire       [9:0]    _zz_when_Fp16Ops_l231;
  wire                when_Fp16Ops_l230_1;
  wire                when_Fp16Ops_l231_1;
  wire       [15:0]   _zz_when_Fp16Ops_l90_18;
  wire       [7:0]    _zz_when_Fp16Ops_l90_19;
  wire                _zz_p1_frac_fp32_2;
  wire       [7:0]    _zz_when_Fp16Ops_l90_20;
  wire       [3:0]    _zz_when_Fp16Ops_l90_21;
  wire                _zz_when_Fp16Ops_l90_22;
  wire       [3:0]    _zz_when_Fp16Ops_l90_23;
  reg        [2:0]    _zz_p1_frac_fp32_3;
  wire                when_Fp16Ops_l90_3;
  wire                when_Fp16Ops_l92_3;
  wire                when_Fp16Ops_l94_3;
  wire                when_Fp16Ops_l96_3;
  wire       [3:0]    _zz_p1_frac_fp32_4;
  wire       [4:0]    _zz_p1_frac_fp32_5;
  wire                when_Fp16Ops_l243_1;
  reg        [31:0]   r2_base_fp32;
  wire                _zz_r2_base_fp32;
  wire       [4:0]    _zz_r2_base_fp32_1;
  wire       [9:0]    _zz_r2_base_fp32_2;
  wire                when_Fp16Ops_l230_2;
  wire                when_Fp16Ops_l231_2;
  wire       [15:0]   _zz_when_Fp16Ops_l90_24;
  wire       [7:0]    _zz_r2_base_fp32_3;
  wire                _zz_r2_base_fp32_4;
  wire       [7:0]    _zz_when_Fp16Ops_l90_25;
  wire       [3:0]    _zz_when_Fp16Ops_l90_26;
  wire                _zz_when_Fp16Ops_l90_27;
  wire       [3:0]    _zz_when_Fp16Ops_l90_28;
  reg        [2:0]    _zz_r2_base_fp32_5;
  wire                when_Fp16Ops_l90_4;
  wire                when_Fp16Ops_l92_4;
  wire                when_Fp16Ops_l94_4;
  wire                when_Fp16Ops_l96_4;
  wire       [3:0]    _zz_r2_base_fp32_6;
  wire       [4:0]    _zz_r2_base_fp32_7;
  wire                when_Fp16Ops_l243_2;
  reg        [31:0]   r2_next_fp32;
  wire                _zz_r2_next_fp32;
  wire       [4:0]    _zz_r2_next_fp32_1;
  wire       [9:0]    _zz_r2_next_fp32_2;
  wire                when_Fp16Ops_l230_3;
  wire                when_Fp16Ops_l231_3;
  wire       [15:0]   _zz_when_Fp16Ops_l90_29;
  wire       [7:0]    _zz_r2_next_fp32_3;
  wire                _zz_r2_next_fp32_4;
  wire       [7:0]    _zz_when_Fp16Ops_l90_30;
  wire       [3:0]    _zz_when_Fp16Ops_l90_31;
  wire                _zz_when_Fp16Ops_l90_32;
  wire       [3:0]    _zz_when_Fp16Ops_l90_33;
  reg        [2:0]    _zz_r2_next_fp32_5;
  wire                when_Fp16Ops_l90_5;
  wire                when_Fp16Ops_l92_5;
  wire                when_Fp16Ops_l94_5;
  wire                when_Fp16Ops_l96_5;
  wire       [3:0]    _zz_r2_next_fp32_6;
  wire       [4:0]    _zz_r2_next_fp32_7;
  wire                when_Fp16Ops_l243_3;
  wire       [31:0]   _zz_c2_one_m_frac_fp32;
  reg        [31:0]   c2_one_m_frac_fp32;
  wire                _zz_when_Fp16Ops_l284_2;
  wire                _zz_when_Fp16Ops_l284_3;
  wire       [7:0]    _zz_when_Fp16Ops_l323_3;
  wire       [7:0]    _zz_when_Fp16Ops_l323_4;
  wire                when_Fp16Ops_l295_1;
  wire                when_Fp16Ops_l297_1;
  wire                when_Fp16Ops_l289_1;
  wire                when_Fp16Ops_l291_1;
  wire                when_Fp16Ops_l280_1;
  wire                when_Fp16Ops_l284_1;
  wire       [23:0]   _zz_when_Fp16Ops_l334_3;
  wire       [23:0]   _zz_when_Fp16Ops_l334_4;
  wire                _zz_when_Fp16Ops_l334_5;
  wire                _zz_c2_one_m_frac_fp32_1;
  wire       [7:0]    _zz_c2_one_m_frac_fp32_2;
  wire       [7:0]    _zz_when_Fp16Ops_l323_5;
  wire       [25:0]   _zz_when_Fp16Ops_l342_3;
  reg        [25:0]   _zz_when_Fp16Ops_l342_4;
  wire                when_Fp16Ops_l323_1;
  wire                when_Fp16Ops_l334_1;
  reg        [26:0]   _zz_when_Fp16Ops_l342_5;
  wire                when_Fp16Ops_l342_1;
  wire       [47:0]   _zz_when_Fp16Ops_l372_11;
  wire       [31:0]   _zz_when_Fp16Ops_l372_12;
  wire       [15:0]   _zz_when_Fp16Ops_l372_13;
  wire                _zz_when_Fp16Ops_l372_14;
  wire       [15:0]   _zz_when_Fp16Ops_l90_34;
  wire       [7:0]    _zz_when_Fp16Ops_l90_35;
  wire                _zz_when_Fp16Ops_l90_36;
  wire       [7:0]    _zz_when_Fp16Ops_l90_37;
  wire       [3:0]    _zz_when_Fp16Ops_l90_38;
  wire                _zz_when_Fp16Ops_l90_39;
  wire       [3:0]    _zz_when_Fp16Ops_l90_40;
  reg        [2:0]    _zz_when_Fp16Ops_l372_15;
  wire                when_Fp16Ops_l90_6;
  wire                when_Fp16Ops_l92_6;
  wire                when_Fp16Ops_l94_6;
  wire                when_Fp16Ops_l96_6;
  wire       [3:0]    _zz_when_Fp16Ops_l372_16;
  wire       [4:0]    _zz_when_Fp16Ops_l372_17;
  wire       [15:0]   _zz_when_Fp16Ops_l90_41;
  wire       [7:0]    _zz_when_Fp16Ops_l90_42;
  wire                _zz_when_Fp16Ops_l372_18;
  wire       [7:0]    _zz_when_Fp16Ops_l90_43;
  wire       [3:0]    _zz_when_Fp16Ops_l90_44;
  wire                _zz_when_Fp16Ops_l90_45;
  wire       [3:0]    _zz_when_Fp16Ops_l90_46;
  reg        [2:0]    _zz_when_Fp16Ops_l372_19;
  wire                when_Fp16Ops_l90_7;
  wire                when_Fp16Ops_l92_7;
  wire                when_Fp16Ops_l94_7;
  wire                when_Fp16Ops_l96_7;
  wire       [3:0]    _zz_when_Fp16Ops_l372_20;
  wire       [5:0]    _zz_when_Fp16Ops_l372_21;
  reg        [26:0]   _zz_when_Fp16Ops_l389_2;
  wire                when_Fp16Ops_l372_1;
  wire                when_Fp16Ops_l374_1;
  wire       [23:0]   _zz_when_Fp16Ops_l389_3;
  wire                when_Fp16Ops_l389_1;
  wire       [9:0]    _zz_c2_one_m_frac_fp32_3;
  reg        [22:0]   _zz_c2_one_m_frac_fp32_4;
  wire                when_Fp16Ops_l395_1;
  wire                when_Fp16Ops_l397_1;
  wire                when_Fp16Ops_l283_1;
  wire                when_Fp16Ops_l293_1;
  reg        [31:0]   c2_term0_fp32;
  wire                _zz_c2_term0_fp32;
  wire                when_Fp16Ops_l546_2;
  wire       [47:0]   _zz_when_Fp16Ops_l568_2;
  wire                when_Fp16Ops_l568_2;
  reg        [22:0]   _zz_when_Fp16Ops_l581_6;
  reg                 _zz_when_Fp16Ops_l581_7;
  wire       [23:0]   _zz_when_Fp16Ops_l581_8;
  wire                when_Fp16Ops_l581_2;
  wire       [9:0]    _zz_c2_term0_fp32_1;
  reg        [22:0]   _zz_c2_term0_fp32_2;
  wire                when_Fp16Ops_l584_2;
  wire                when_Fp16Ops_l586_2;
  wire                when_Fp16Ops_l548_2;
  wire                when_Fp16Ops_l550_2;
  wire                when_Fp16Ops_l552_2;
  reg        [31:0]   c2_term1_fp32;
  wire                _zz_c2_term1_fp32;
  wire                when_Fp16Ops_l546_3;
  wire       [47:0]   _zz_when_Fp16Ops_l568_3;
  wire                when_Fp16Ops_l568_3;
  reg        [22:0]   _zz_when_Fp16Ops_l581_9;
  reg                 _zz_when_Fp16Ops_l581_10;
  wire       [23:0]   _zz_when_Fp16Ops_l581_11;
  wire                when_Fp16Ops_l581_3;
  wire       [9:0]    _zz_c2_term1_fp32_1;
  reg        [22:0]   _zz_c2_term1_fp32_2;
  wire                when_Fp16Ops_l584_3;
  wire                when_Fp16Ops_l586_3;
  wire                when_Fp16Ops_l548_3;
  wire                when_Fp16Ops_l550_3;
  wire                when_Fp16Ops_l552_3;
  reg        [31:0]   c2_interp_fp32;
  wire                _zz_when_Fp16Ops_l284_4;
  wire                _zz_when_Fp16Ops_l284_5;
  wire       [7:0]    _zz_when_Fp16Ops_l323_6;
  wire       [7:0]    _zz_when_Fp16Ops_l323_7;
  wire                when_Fp16Ops_l295_2;
  wire                when_Fp16Ops_l297_2;
  wire                when_Fp16Ops_l289_2;
  wire                when_Fp16Ops_l291_2;
  wire                when_Fp16Ops_l280_2;
  wire                when_Fp16Ops_l284_2;
  wire       [23:0]   _zz_when_Fp16Ops_l334_6;
  wire       [23:0]   _zz_when_Fp16Ops_l334_7;
  wire                _zz_when_Fp16Ops_l334_8;
  wire                _zz_c2_interp_fp32;
  wire       [7:0]    _zz_c2_interp_fp32_1;
  wire       [7:0]    _zz_when_Fp16Ops_l323_8;
  wire       [25:0]   _zz_when_Fp16Ops_l342_6;
  reg        [25:0]   _zz_when_Fp16Ops_l342_7;
  wire                when_Fp16Ops_l323_2;
  wire                when_Fp16Ops_l334_2;
  reg        [26:0]   _zz_when_Fp16Ops_l342_8;
  wire                when_Fp16Ops_l342_2;
  wire       [47:0]   _zz_when_Fp16Ops_l372_22;
  wire       [31:0]   _zz_when_Fp16Ops_l372_23;
  wire       [15:0]   _zz_when_Fp16Ops_l372_24;
  wire                _zz_when_Fp16Ops_l372_25;
  wire       [15:0]   _zz_when_Fp16Ops_l90_47;
  wire       [7:0]    _zz_when_Fp16Ops_l90_48;
  wire                _zz_when_Fp16Ops_l90_49;
  wire       [7:0]    _zz_when_Fp16Ops_l90_50;
  wire       [3:0]    _zz_when_Fp16Ops_l90_51;
  wire                _zz_when_Fp16Ops_l90_52;
  wire       [3:0]    _zz_when_Fp16Ops_l90_53;
  reg        [2:0]    _zz_when_Fp16Ops_l372_26;
  wire                when_Fp16Ops_l90_8;
  wire                when_Fp16Ops_l92_8;
  wire                when_Fp16Ops_l94_8;
  wire                when_Fp16Ops_l96_8;
  wire       [3:0]    _zz_when_Fp16Ops_l372_27;
  wire       [4:0]    _zz_when_Fp16Ops_l372_28;
  wire       [15:0]   _zz_when_Fp16Ops_l90_54;
  wire       [7:0]    _zz_when_Fp16Ops_l90_55;
  wire                _zz_when_Fp16Ops_l372_29;
  wire       [7:0]    _zz_when_Fp16Ops_l90_56;
  wire       [3:0]    _zz_when_Fp16Ops_l90_57;
  wire                _zz_when_Fp16Ops_l90_58;
  wire       [3:0]    _zz_when_Fp16Ops_l90_59;
  reg        [2:0]    _zz_when_Fp16Ops_l372_30;
  wire                when_Fp16Ops_l90_9;
  wire                when_Fp16Ops_l92_9;
  wire                when_Fp16Ops_l94_9;
  wire                when_Fp16Ops_l96_9;
  wire       [3:0]    _zz_when_Fp16Ops_l372_31;
  wire       [5:0]    _zz_when_Fp16Ops_l372_32;
  reg        [26:0]   _zz_when_Fp16Ops_l389_4;
  wire                when_Fp16Ops_l372_2;
  wire                when_Fp16Ops_l374_2;
  wire       [23:0]   _zz_when_Fp16Ops_l389_5;
  wire                when_Fp16Ops_l389_2;
  wire       [9:0]    _zz_c2_interp_fp32_2;
  reg        [22:0]   _zz_c2_interp_fp32_3;
  wire                when_Fp16Ops_l395_2;
  wire                when_Fp16Ops_l397_2;
  wire                when_Fp16Ops_l283_2;
  wire                when_Fp16Ops_l293_2;
  wire       [31:0]   c2_out_fp32;
  reg        [15:0]   _zz_io_exec_out;
  wire                _zz_io_exec_out_1;
  wire       [23:0]   _zz_io_exec_out_2;
  wire       [9:0]    _zz_when_Fp16Ops_l473_1;
  wire                when_Fp16Ops_l473_1;
  wire                when_Fp16Ops_l461_1;
  wire                when_Fp16Ops_l467_1;
  wire       [31:0]   _zz_io_exec_out_3;
  wire       [4:0]    _zz_io_exec_out_4;
  wire       [31:0]   _zz_io_exec_out_5;
  reg        [9:0]    _zz_io_exec_out_6;
  reg                 _zz_io_exec_out_7;
  reg                 _zz_io_exec_out_8;
  reg                 _zz_io_exec_out_9;
  reg        [9:0]    _zz_when_Fp16Ops_l499;
  wire       [10:0]   _zz_io_exec_out_10;
  wire                _zz_when_Fp16Ops_l499_1;
  wire       [9:0]    _zz_when_Fp16Ops_l499_2;
  wire       [9:0]    _zz_io_exec_out_11;
  wire                when_Fp16Ops_l496_1;
  wire                when_Fp16Ops_l497_1;
  wire                when_Fp16Ops_l498_1;
  wire                when_Fp16Ops_l499_1;
  wire                when_Fp16Ops_l500_1;
  wire                when_Fp16Ops_l501_1;
  reg [15:0] ramMem [0:255];

  assign _zz__zz_c0_in_fp32_6 = (4'b0100 + _zz__zz_c0_in_fp32_6_1);
  assign _zz__zz_c0_in_fp32_6_1 = {1'd0, _zz_c0_in_fp32_5};
  assign _zz__zz_c0_in_fp32_6_2 = {1'd0, _zz_c0_in_fp32_5};
  assign _zz__zz_c0_in_fp32_7 = ((_zz_c0_in_fp32_4 ? _zz__zz_c0_in_fp32_7_1 : _zz__zz_c0_in_fp32_7_3) - 5'h06);
  assign _zz__zz_c0_in_fp32_7_1 = (5'h08 + _zz__zz_c0_in_fp32_7_2);
  assign _zz__zz_c0_in_fp32_7_2 = {1'd0, _zz_c0_in_fp32_6};
  assign _zz__zz_c0_in_fp32_7_3 = {1'd0, _zz_c0_in_fp32_6};
  assign _zz_c0_in_fp32_8 = (8'h71 - _zz_c0_in_fp32_9);
  assign _zz_c0_in_fp32_9 = {3'd0, _zz_c0_in_fp32_7};
  assign _zz_c0_in_fp32_10 = (_zz_c0_in_fp32_11 <<< _zz_c0_in_fp32_7);
  assign _zz_c0_in_fp32_11 = {1'd0, _zz_c0_in_fp32_2};
  assign _zz_c0_in_fp32_12 = (_zz_c0_in_fp32_13 + 8'h70);
  assign _zz_c0_in_fp32_13 = {3'd0, _zz_c0_in_fp32_1};
  assign _zz__zz_when_Fp16Ops_l342_2 = {1'd0, _zz_when_Fp16Ops_l342};
  assign _zz__zz_when_Fp16Ops_l342_2_1 = {1'd0, _zz_when_Fp16Ops_l342_1};
  assign _zz__zz_when_Fp16Ops_l342_2_2 = {1'd0, _zz_when_Fp16Ops_l342};
  assign _zz__zz_when_Fp16Ops_l342_2_3 = {1'd0, _zz_when_Fp16Ops_l342_1};
  assign _zz__zz_when_Fp16Ops_l372_5 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_5_1);
  assign _zz__zz_when_Fp16Ops_l372_5_1 = {1'd0, _zz_when_Fp16Ops_l372_4};
  assign _zz__zz_when_Fp16Ops_l372_5_2 = {1'd0, _zz_when_Fp16Ops_l372_4};
  assign _zz__zz_when_Fp16Ops_l372_6 = (5'h08 + _zz__zz_when_Fp16Ops_l372_6_1);
  assign _zz__zz_when_Fp16Ops_l372_6_1 = {1'd0, _zz_when_Fp16Ops_l372_5};
  assign _zz__zz_when_Fp16Ops_l372_6_2 = {1'd0, _zz_when_Fp16Ops_l372_5};
  assign _zz__zz_when_Fp16Ops_l372_9 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_9_1);
  assign _zz__zz_when_Fp16Ops_l372_9_1 = {1'd0, _zz_when_Fp16Ops_l372_8};
  assign _zz__zz_when_Fp16Ops_l372_9_2 = {1'd0, _zz_when_Fp16Ops_l372_8};
  assign _zz__zz_when_Fp16Ops_l372_10 = (6'h20 + _zz__zz_when_Fp16Ops_l372_10_1);
  assign _zz__zz_when_Fp16Ops_l372_10_2 = (_zz_when_Fp16Ops_l372_7 ? _zz__zz_when_Fp16Ops_l372_10_3 : _zz__zz_when_Fp16Ops_l372_10_5);
  assign _zz__zz_when_Fp16Ops_l372_10_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_10_2};
  assign _zz__zz_when_Fp16Ops_l372_10_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_10_4);
  assign _zz__zz_when_Fp16Ops_l372_10_4 = {1'd0, _zz_when_Fp16Ops_l372_9};
  assign _zz__zz_when_Fp16Ops_l372_10_5 = {1'd0, _zz_when_Fp16Ops_l372_9};
  assign _zz__zz_when_Fp16Ops_l372_10_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_10_7);
  assign _zz__zz_when_Fp16Ops_l372_10_7 = {1'd0, _zz_when_Fp16Ops_l372_6};
  assign _zz__zz_when_Fp16Ops_l372_10_8 = {1'd0, _zz_when_Fp16Ops_l372_6};
  assign _zz__zz_when_Fp16Ops_l389_1 = (_zz_when_Fp16Ops_l372_10 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389 = _zz__zz_when_Fp16Ops_l389_1[4:0];
  assign _zz__zz_when_Fp16Ops_l389_3 = (6'h19 - _zz_when_Fp16Ops_l372_10);
  assign _zz__zz_when_Fp16Ops_l389_2 = _zz__zz_when_Fp16Ops_l389_3[4:0];
  assign _zz__zz_when_Fp16Ops_l389_1_2 = _zz_when_Fp16Ops_l389[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_1_1 = {1'd0, _zz__zz_when_Fp16Ops_l389_1_2};
  assign _zz__zz_when_Fp16Ops_l389_1_4 = _zz_when_Fp16Ops_l389[1];
  assign _zz__zz_when_Fp16Ops_l389_1_3 = {23'd0, _zz__zz_when_Fp16Ops_l389_1_4};
  assign _zz__zz_c0_diff_3 = ($signed(_zz__zz_c0_diff_3_1) - $signed(10'h019));
  assign _zz__zz_c0_diff_3_1 = ($signed(_zz__zz_c0_diff_3_2) + $signed(_zz__zz_c0_diff_3_4));
  assign _zz__zz_c0_diff_3_2 = _zz__zz_c0_diff_3_3;
  assign _zz__zz_c0_diff_3_3 = {2'd0, _zz_c0_diff_2};
  assign _zz__zz_c0_diff_3_4 = _zz__zz_c0_diff_3_5;
  assign _zz__zz_c0_diff_3_5 = {4'd0, _zz_when_Fp16Ops_l372_10};
  assign _zz__zz_c0_diff_3_6 = _zz__zz_c0_diff_3_7;
  assign _zz__zz_c0_diff_3_8 = when_Fp16Ops_l389;
  assign _zz__zz_c0_diff_3_7 = {9'd0, _zz__zz_c0_diff_3_8};
  assign _zz_c0_diff_5 = _zz_c0_diff_3[7 : 0];
  assign _zz__zz_when_Fp16Ops_l581_2 = {1'd0, _zz_when_Fp16Ops_l581};
  assign _zz__zz_when_Fp16Ops_l581_2_2 = _zz_when_Fp16Ops_l581_1;
  assign _zz__zz_when_Fp16Ops_l581_2_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_2_2};
  assign _zz__zz_c0_norm_raw_1 = ($signed(_zz__zz_c0_norm_raw_1_1) + $signed(_zz__zz_c0_norm_raw_1_9));
  assign _zz__zz_c0_norm_raw_1_1 = ($signed(_zz__zz_c0_norm_raw_1_2) - $signed(10'h07f));
  assign _zz__zz_c0_norm_raw_1_2 = ($signed(_zz__zz_c0_norm_raw_1_3) + $signed(_zz__zz_c0_norm_raw_1_6));
  assign _zz__zz_c0_norm_raw_1_3 = _zz__zz_c0_norm_raw_1_4;
  assign _zz__zz_c0_norm_raw_1_5 = c0_diff[30 : 23];
  assign _zz__zz_c0_norm_raw_1_4 = {2'd0, _zz__zz_c0_norm_raw_1_5};
  assign _zz__zz_c0_norm_raw_1_6 = _zz__zz_c0_norm_raw_1_7;
  assign _zz__zz_c0_norm_raw_1_8 = reg_rinv[30 : 23];
  assign _zz__zz_c0_norm_raw_1_7 = {2'd0, _zz__zz_c0_norm_raw_1_8};
  assign _zz__zz_c0_norm_raw_1_9 = _zz__zz_c0_norm_raw_1_10;
  assign _zz__zz_c0_norm_raw_1_11 = when_Fp16Ops_l568;
  assign _zz__zz_c0_norm_raw_1_10 = {9'd0, _zz__zz_c0_norm_raw_1_11};
  assign _zz__zz_c0_norm_raw_1_12 = _zz__zz_c0_norm_raw_1_13;
  assign _zz__zz_c0_norm_raw_1_14 = when_Fp16Ops_l581;
  assign _zz__zz_c0_norm_raw_1_13 = {9'd0, _zz__zz_c0_norm_raw_1_14};
  assign _zz_c0_norm_raw_3 = _zz_c0_norm_raw_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l581_5 = {1'd0, _zz_when_Fp16Ops_l581_3};
  assign _zz__zz_when_Fp16Ops_l581_5_2 = _zz_when_Fp16Ops_l581_4;
  assign _zz__zz_when_Fp16Ops_l581_5_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_5_2};
  assign _zz__zz_c1_mapped_fp32_1 = ($signed(_zz__zz_c1_mapped_fp32_1_1) + $signed(_zz__zz_c1_mapped_fp32_1_9));
  assign _zz__zz_c1_mapped_fp32_1_1 = ($signed(_zz__zz_c1_mapped_fp32_1_2) - $signed(10'h07f));
  assign _zz__zz_c1_mapped_fp32_1_2 = ($signed(_zz__zz_c1_mapped_fp32_1_3) + $signed(_zz__zz_c1_mapped_fp32_1_6));
  assign _zz__zz_c1_mapped_fp32_1_3 = _zz__zz_c1_mapped_fp32_1_4;
  assign _zz__zz_c1_mapped_fp32_1_5 = p0_norm[30 : 23];
  assign _zz__zz_c1_mapped_fp32_1_4 = {2'd0, _zz__zz_c1_mapped_fp32_1_5};
  assign _zz__zz_c1_mapped_fp32_1_6 = _zz__zz_c1_mapped_fp32_1_7;
  assign _zz__zz_c1_mapped_fp32_1_8 = FP32_255[30 : 23];
  assign _zz__zz_c1_mapped_fp32_1_7 = {2'd0, _zz__zz_c1_mapped_fp32_1_8};
  assign _zz__zz_c1_mapped_fp32_1_9 = _zz__zz_c1_mapped_fp32_1_10;
  assign _zz__zz_c1_mapped_fp32_1_11 = when_Fp16Ops_l568_1;
  assign _zz__zz_c1_mapped_fp32_1_10 = {9'd0, _zz__zz_c1_mapped_fp32_1_11};
  assign _zz__zz_c1_mapped_fp32_1_12 = _zz__zz_c1_mapped_fp32_1_13;
  assign _zz__zz_c1_mapped_fp32_1_14 = when_Fp16Ops_l581_1;
  assign _zz__zz_c1_mapped_fp32_1_13 = {9'd0, _zz__zz_c1_mapped_fp32_1_14};
  assign _zz_c1_mapped_fp32_3 = _zz_c1_mapped_fp32_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473 = _zz__zz_when_Fp16Ops_l473_1;
  assign _zz__zz_when_Fp16Ops_l473_2 = c1_mapped_fp32[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_1 = {2'd0, _zz__zz_when_Fp16Ops_l473_2};
  assign _zz__zz_c1_mapped_3_1 = _zz__zz_c1_mapped_3_2;
  assign _zz__zz_c1_mapped_3 = _zz__zz_c1_mapped_3_1[4:0];
  assign _zz__zz_c1_mapped_3_2 = ($signed(6'h0e) - $signed(_zz__zz_c1_mapped_3_3));
  assign _zz__zz_c1_mapped_3_3 = _zz_when_Fp16Ops_l473[5:0];
  assign _zz__zz_c1_mapped_8 = (_zz__zz_c1_mapped_8_1 - 33'h000000001);
  assign _zz__zz_c1_mapped_8_1 = (33'h000000001 <<< _zz_c1_mapped_3);
  assign _zz__zz_c1_mapped_10 = {1'd0, _zz_c1_mapped_5};
  assign _zz__zz_c1_mapped_10_2 = (_zz_c1_mapped_6 && ((_zz_c1_mapped_7 || _zz_c1_mapped_8) || _zz_c1_mapped_5[0]));
  assign _zz__zz_c1_mapped_10_1 = {10'd0, _zz__zz_c1_mapped_10_2};
  assign _zz__zz_c1_mapped_12 = _zz__zz_c1_mapped_12_1;
  assign _zz__zz_c1_mapped_12_2 = _zz_c1_mapped_11;
  assign _zz__zz_c1_mapped_12_1 = {9'd0, _zz__zz_c1_mapped_12_2};
  assign _zz_c1_mapped_14 = _zz_c1_mapped_12[4 : 0];
  assign _zz_c1_idx = c1_full[10 : 9];
  assign _zz_c1_idx_1 = c1_full[10 : 8];
  assign _zz_c1_idx_2 = c1_full[10 : 7];
  assign _zz_c1_idx_3 = c1_full[10 : 6];
  assign _zz_c1_idx_4 = c1_full[10 : 5];
  assign _zz_c1_idx_5 = c1_full[10 : 4];
  assign _zz_c1_next_addr = (c1_base_addr + 8'h01);
  assign _zz_c1_frac_fp_2 = (_zz_c1_frac_fp_3 + 5'h07);
  assign _zz_c1_frac_fp_3 = {2'd0, _zz_c1_frac_fp};
  assign _zz__zz_p1_frac_fp32_4 = (4'b0100 + _zz__zz_p1_frac_fp32_4_1);
  assign _zz__zz_p1_frac_fp32_4_1 = {1'd0, _zz_p1_frac_fp32_3};
  assign _zz__zz_p1_frac_fp32_4_2 = {1'd0, _zz_p1_frac_fp32_3};
  assign _zz__zz_p1_frac_fp32_5 = ((_zz_p1_frac_fp32_2 ? _zz__zz_p1_frac_fp32_5_1 : _zz__zz_p1_frac_fp32_5_3) - 5'h06);
  assign _zz__zz_p1_frac_fp32_5_1 = (5'h08 + _zz__zz_p1_frac_fp32_5_2);
  assign _zz__zz_p1_frac_fp32_5_2 = {1'd0, _zz_p1_frac_fp32_4};
  assign _zz__zz_p1_frac_fp32_5_3 = {1'd0, _zz_p1_frac_fp32_4};
  assign _zz__zz_p1_frac_fp32 = (8'h71 - _zz__zz_p1_frac_fp32_1);
  assign _zz__zz_p1_frac_fp32_1 = {3'd0, _zz_p1_frac_fp32_5};
  assign _zz__zz_p1_frac_fp32_2 = (_zz__zz_p1_frac_fp32_3 <<< _zz_p1_frac_fp32_5);
  assign _zz__zz_p1_frac_fp32_3 = {1'd0, _zz_when_Fp16Ops_l231};
  assign _zz__zz_p1_frac_fp32_6 = (_zz__zz_p1_frac_fp32_7 + 8'h70);
  assign _zz__zz_p1_frac_fp32_7 = {3'd0, _zz_when_Fp16Ops_l230};
  assign _zz__zz_r2_base_fp32_6 = (4'b0100 + _zz__zz_r2_base_fp32_6_1);
  assign _zz__zz_r2_base_fp32_6_1 = {1'd0, _zz_r2_base_fp32_5};
  assign _zz__zz_r2_base_fp32_6_2 = {1'd0, _zz_r2_base_fp32_5};
  assign _zz__zz_r2_base_fp32_7 = ((_zz_r2_base_fp32_4 ? _zz__zz_r2_base_fp32_7_1 : _zz__zz_r2_base_fp32_7_3) - 5'h06);
  assign _zz__zz_r2_base_fp32_7_1 = (5'h08 + _zz__zz_r2_base_fp32_7_2);
  assign _zz__zz_r2_base_fp32_7_2 = {1'd0, _zz_r2_base_fp32_6};
  assign _zz__zz_r2_base_fp32_7_3 = {1'd0, _zz_r2_base_fp32_6};
  assign _zz_r2_base_fp32_8 = (8'h71 - _zz_r2_base_fp32_9);
  assign _zz_r2_base_fp32_9 = {3'd0, _zz_r2_base_fp32_7};
  assign _zz_r2_base_fp32_10 = (_zz_r2_base_fp32_11 <<< _zz_r2_base_fp32_7);
  assign _zz_r2_base_fp32_11 = {1'd0, _zz_r2_base_fp32_2};
  assign _zz_r2_base_fp32_12 = (_zz_r2_base_fp32_13 + 8'h70);
  assign _zz_r2_base_fp32_13 = {3'd0, _zz_r2_base_fp32_1};
  assign _zz__zz_r2_next_fp32_6 = (4'b0100 + _zz__zz_r2_next_fp32_6_1);
  assign _zz__zz_r2_next_fp32_6_1 = {1'd0, _zz_r2_next_fp32_5};
  assign _zz__zz_r2_next_fp32_6_2 = {1'd0, _zz_r2_next_fp32_5};
  assign _zz__zz_r2_next_fp32_7 = ((_zz_r2_next_fp32_4 ? _zz__zz_r2_next_fp32_7_1 : _zz__zz_r2_next_fp32_7_3) - 5'h06);
  assign _zz__zz_r2_next_fp32_7_1 = (5'h08 + _zz__zz_r2_next_fp32_7_2);
  assign _zz__zz_r2_next_fp32_7_2 = {1'd0, _zz_r2_next_fp32_6};
  assign _zz__zz_r2_next_fp32_7_3 = {1'd0, _zz_r2_next_fp32_6};
  assign _zz_r2_next_fp32_8 = (8'h71 - _zz_r2_next_fp32_9);
  assign _zz_r2_next_fp32_9 = {3'd0, _zz_r2_next_fp32_7};
  assign _zz_r2_next_fp32_10 = (_zz_r2_next_fp32_11 <<< _zz_r2_next_fp32_7);
  assign _zz_r2_next_fp32_11 = {1'd0, _zz_r2_next_fp32_2};
  assign _zz_r2_next_fp32_12 = (_zz_r2_next_fp32_13 + 8'h70);
  assign _zz_r2_next_fp32_13 = {3'd0, _zz_r2_next_fp32_1};
  assign _zz__zz_when_Fp16Ops_l342_5 = {1'd0, _zz_when_Fp16Ops_l342_3};
  assign _zz__zz_when_Fp16Ops_l342_5_1 = {1'd0, _zz_when_Fp16Ops_l342_4};
  assign _zz__zz_when_Fp16Ops_l342_5_2 = {1'd0, _zz_when_Fp16Ops_l342_3};
  assign _zz__zz_when_Fp16Ops_l342_5_3 = {1'd0, _zz_when_Fp16Ops_l342_4};
  assign _zz__zz_when_Fp16Ops_l372_16 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_16_1);
  assign _zz__zz_when_Fp16Ops_l372_16_1 = {1'd0, _zz_when_Fp16Ops_l372_15};
  assign _zz__zz_when_Fp16Ops_l372_16_2 = {1'd0, _zz_when_Fp16Ops_l372_15};
  assign _zz__zz_when_Fp16Ops_l372_17 = (5'h08 + _zz__zz_when_Fp16Ops_l372_17_1);
  assign _zz__zz_when_Fp16Ops_l372_17_1 = {1'd0, _zz_when_Fp16Ops_l372_16};
  assign _zz__zz_when_Fp16Ops_l372_17_2 = {1'd0, _zz_when_Fp16Ops_l372_16};
  assign _zz__zz_when_Fp16Ops_l372_20 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_20_1);
  assign _zz__zz_when_Fp16Ops_l372_20_1 = {1'd0, _zz_when_Fp16Ops_l372_19};
  assign _zz__zz_when_Fp16Ops_l372_20_2 = {1'd0, _zz_when_Fp16Ops_l372_19};
  assign _zz__zz_when_Fp16Ops_l372_21 = (6'h20 + _zz__zz_when_Fp16Ops_l372_21_1);
  assign _zz__zz_when_Fp16Ops_l372_21_2 = (_zz_when_Fp16Ops_l372_18 ? _zz__zz_when_Fp16Ops_l372_21_3 : _zz__zz_when_Fp16Ops_l372_21_5);
  assign _zz__zz_when_Fp16Ops_l372_21_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_21_2};
  assign _zz__zz_when_Fp16Ops_l372_21_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_21_4);
  assign _zz__zz_when_Fp16Ops_l372_21_4 = {1'd0, _zz_when_Fp16Ops_l372_20};
  assign _zz__zz_when_Fp16Ops_l372_21_5 = {1'd0, _zz_when_Fp16Ops_l372_20};
  assign _zz__zz_when_Fp16Ops_l372_21_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_21_7);
  assign _zz__zz_when_Fp16Ops_l372_21_7 = {1'd0, _zz_when_Fp16Ops_l372_17};
  assign _zz__zz_when_Fp16Ops_l372_21_8 = {1'd0, _zz_when_Fp16Ops_l372_17};
  assign _zz__zz_when_Fp16Ops_l389_2_2 = (_zz_when_Fp16Ops_l372_21 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389_2_1 = _zz__zz_when_Fp16Ops_l389_2_2[4:0];
  assign _zz__zz_when_Fp16Ops_l389_2_4 = (6'h19 - _zz_when_Fp16Ops_l372_21);
  assign _zz__zz_when_Fp16Ops_l389_2_3 = _zz__zz_when_Fp16Ops_l389_2_4[4:0];
  assign _zz__zz_when_Fp16Ops_l389_3_2 = _zz_when_Fp16Ops_l389_2[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_3_1 = {1'd0, _zz__zz_when_Fp16Ops_l389_3_2};
  assign _zz__zz_when_Fp16Ops_l389_3_4 = _zz_when_Fp16Ops_l389_2[1];
  assign _zz__zz_when_Fp16Ops_l389_3_3 = {23'd0, _zz__zz_when_Fp16Ops_l389_3_4};
  assign _zz__zz_c2_one_m_frac_fp32_3 = ($signed(_zz__zz_c2_one_m_frac_fp32_3_1) - $signed(10'h019));
  assign _zz__zz_c2_one_m_frac_fp32_3_1 = ($signed(_zz__zz_c2_one_m_frac_fp32_3_2) + $signed(_zz__zz_c2_one_m_frac_fp32_3_4));
  assign _zz__zz_c2_one_m_frac_fp32_3_2 = _zz__zz_c2_one_m_frac_fp32_3_3;
  assign _zz__zz_c2_one_m_frac_fp32_3_3 = {2'd0, _zz_c2_one_m_frac_fp32_2};
  assign _zz__zz_c2_one_m_frac_fp32_3_4 = _zz__zz_c2_one_m_frac_fp32_3_5;
  assign _zz__zz_c2_one_m_frac_fp32_3_5 = {4'd0, _zz_when_Fp16Ops_l372_21};
  assign _zz__zz_c2_one_m_frac_fp32_3_6 = _zz__zz_c2_one_m_frac_fp32_3_7;
  assign _zz__zz_c2_one_m_frac_fp32_3_8 = when_Fp16Ops_l389_1;
  assign _zz__zz_c2_one_m_frac_fp32_3_7 = {9'd0, _zz__zz_c2_one_m_frac_fp32_3_8};
  assign _zz_c2_one_m_frac_fp32_5 = _zz_c2_one_m_frac_fp32_3[7 : 0];
  assign _zz__zz_when_Fp16Ops_l581_8 = {1'd0, _zz_when_Fp16Ops_l581_6};
  assign _zz__zz_when_Fp16Ops_l581_8_2 = _zz_when_Fp16Ops_l581_7;
  assign _zz__zz_when_Fp16Ops_l581_8_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_8_2};
  assign _zz__zz_c2_term0_fp32_1 = ($signed(_zz__zz_c2_term0_fp32_1_1) + $signed(_zz__zz_c2_term0_fp32_1_9));
  assign _zz__zz_c2_term0_fp32_1_1 = ($signed(_zz__zz_c2_term0_fp32_1_2) - $signed(10'h07f));
  assign _zz__zz_c2_term0_fp32_1_2 = ($signed(_zz__zz_c2_term0_fp32_1_3) + $signed(_zz__zz_c2_term0_fp32_1_6));
  assign _zz__zz_c2_term0_fp32_1_3 = _zz__zz_c2_term0_fp32_1_4;
  assign _zz__zz_c2_term0_fp32_1_5 = r2_base_fp32[30 : 23];
  assign _zz__zz_c2_term0_fp32_1_4 = {2'd0, _zz__zz_c2_term0_fp32_1_5};
  assign _zz__zz_c2_term0_fp32_1_6 = _zz__zz_c2_term0_fp32_1_7;
  assign _zz__zz_c2_term0_fp32_1_8 = c2_one_m_frac_fp32[30 : 23];
  assign _zz__zz_c2_term0_fp32_1_7 = {2'd0, _zz__zz_c2_term0_fp32_1_8};
  assign _zz__zz_c2_term0_fp32_1_9 = _zz__zz_c2_term0_fp32_1_10;
  assign _zz__zz_c2_term0_fp32_1_11 = when_Fp16Ops_l568_2;
  assign _zz__zz_c2_term0_fp32_1_10 = {9'd0, _zz__zz_c2_term0_fp32_1_11};
  assign _zz__zz_c2_term0_fp32_1_12 = _zz__zz_c2_term0_fp32_1_13;
  assign _zz__zz_c2_term0_fp32_1_14 = when_Fp16Ops_l581_2;
  assign _zz__zz_c2_term0_fp32_1_13 = {9'd0, _zz__zz_c2_term0_fp32_1_14};
  assign _zz_c2_term0_fp32_3 = _zz_c2_term0_fp32_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l581_11 = {1'd0, _zz_when_Fp16Ops_l581_9};
  assign _zz__zz_when_Fp16Ops_l581_11_2 = _zz_when_Fp16Ops_l581_10;
  assign _zz__zz_when_Fp16Ops_l581_11_1 = {23'd0, _zz__zz_when_Fp16Ops_l581_11_2};
  assign _zz__zz_c2_term1_fp32_1 = ($signed(_zz__zz_c2_term1_fp32_1_1) + $signed(_zz__zz_c2_term1_fp32_1_9));
  assign _zz__zz_c2_term1_fp32_1_1 = ($signed(_zz__zz_c2_term1_fp32_1_2) - $signed(10'h07f));
  assign _zz__zz_c2_term1_fp32_1_2 = ($signed(_zz__zz_c2_term1_fp32_1_3) + $signed(_zz__zz_c2_term1_fp32_1_6));
  assign _zz__zz_c2_term1_fp32_1_3 = _zz__zz_c2_term1_fp32_1_4;
  assign _zz__zz_c2_term1_fp32_1_5 = r2_next_fp32[30 : 23];
  assign _zz__zz_c2_term1_fp32_1_4 = {2'd0, _zz__zz_c2_term1_fp32_1_5};
  assign _zz__zz_c2_term1_fp32_1_6 = _zz__zz_c2_term1_fp32_1_7;
  assign _zz__zz_c2_term1_fp32_1_8 = p1_frac_fp32[30 : 23];
  assign _zz__zz_c2_term1_fp32_1_7 = {2'd0, _zz__zz_c2_term1_fp32_1_8};
  assign _zz__zz_c2_term1_fp32_1_9 = _zz__zz_c2_term1_fp32_1_10;
  assign _zz__zz_c2_term1_fp32_1_11 = when_Fp16Ops_l568_3;
  assign _zz__zz_c2_term1_fp32_1_10 = {9'd0, _zz__zz_c2_term1_fp32_1_11};
  assign _zz__zz_c2_term1_fp32_1_12 = _zz__zz_c2_term1_fp32_1_13;
  assign _zz__zz_c2_term1_fp32_1_14 = when_Fp16Ops_l581_3;
  assign _zz__zz_c2_term1_fp32_1_13 = {9'd0, _zz__zz_c2_term1_fp32_1_14};
  assign _zz_c2_term1_fp32_3 = _zz_c2_term1_fp32_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l342_8 = {1'd0, _zz_when_Fp16Ops_l342_6};
  assign _zz__zz_when_Fp16Ops_l342_8_1 = {1'd0, _zz_when_Fp16Ops_l342_7};
  assign _zz__zz_when_Fp16Ops_l342_8_2 = {1'd0, _zz_when_Fp16Ops_l342_6};
  assign _zz__zz_when_Fp16Ops_l342_8_3 = {1'd0, _zz_when_Fp16Ops_l342_7};
  assign _zz__zz_when_Fp16Ops_l372_27 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_27_1);
  assign _zz__zz_when_Fp16Ops_l372_27_1 = {1'd0, _zz_when_Fp16Ops_l372_26};
  assign _zz__zz_when_Fp16Ops_l372_27_2 = {1'd0, _zz_when_Fp16Ops_l372_26};
  assign _zz__zz_when_Fp16Ops_l372_28 = (5'h08 + _zz__zz_when_Fp16Ops_l372_28_1);
  assign _zz__zz_when_Fp16Ops_l372_28_1 = {1'd0, _zz_when_Fp16Ops_l372_27};
  assign _zz__zz_when_Fp16Ops_l372_28_2 = {1'd0, _zz_when_Fp16Ops_l372_27};
  assign _zz__zz_when_Fp16Ops_l372_31 = (4'b0100 + _zz__zz_when_Fp16Ops_l372_31_1);
  assign _zz__zz_when_Fp16Ops_l372_31_1 = {1'd0, _zz_when_Fp16Ops_l372_30};
  assign _zz__zz_when_Fp16Ops_l372_31_2 = {1'd0, _zz_when_Fp16Ops_l372_30};
  assign _zz__zz_when_Fp16Ops_l372_32 = (6'h20 + _zz__zz_when_Fp16Ops_l372_32_1);
  assign _zz__zz_when_Fp16Ops_l372_32_2 = (_zz_when_Fp16Ops_l372_29 ? _zz__zz_when_Fp16Ops_l372_32_3 : _zz__zz_when_Fp16Ops_l372_32_5);
  assign _zz__zz_when_Fp16Ops_l372_32_1 = {1'd0, _zz__zz_when_Fp16Ops_l372_32_2};
  assign _zz__zz_when_Fp16Ops_l372_32_3 = (5'h08 + _zz__zz_when_Fp16Ops_l372_32_4);
  assign _zz__zz_when_Fp16Ops_l372_32_4 = {1'd0, _zz_when_Fp16Ops_l372_31};
  assign _zz__zz_when_Fp16Ops_l372_32_5 = {1'd0, _zz_when_Fp16Ops_l372_31};
  assign _zz__zz_when_Fp16Ops_l372_32_6 = (6'h10 + _zz__zz_when_Fp16Ops_l372_32_7);
  assign _zz__zz_when_Fp16Ops_l372_32_7 = {1'd0, _zz_when_Fp16Ops_l372_28};
  assign _zz__zz_when_Fp16Ops_l372_32_8 = {1'd0, _zz_when_Fp16Ops_l372_28};
  assign _zz__zz_when_Fp16Ops_l389_4_1 = (_zz_when_Fp16Ops_l372_32 - 6'h19);
  assign _zz__zz_when_Fp16Ops_l389_4 = _zz__zz_when_Fp16Ops_l389_4_1[4:0];
  assign _zz__zz_when_Fp16Ops_l389_4_3 = (6'h19 - _zz_when_Fp16Ops_l372_32);
  assign _zz__zz_when_Fp16Ops_l389_4_2 = _zz__zz_when_Fp16Ops_l389_4_3[4:0];
  assign _zz__zz_when_Fp16Ops_l389_5_1 = _zz_when_Fp16Ops_l389_4[24 : 2];
  assign _zz__zz_when_Fp16Ops_l389_5 = {1'd0, _zz__zz_when_Fp16Ops_l389_5_1};
  assign _zz__zz_when_Fp16Ops_l389_5_3 = _zz_when_Fp16Ops_l389_4[1];
  assign _zz__zz_when_Fp16Ops_l389_5_2 = {23'd0, _zz__zz_when_Fp16Ops_l389_5_3};
  assign _zz__zz_c2_interp_fp32_2 = ($signed(_zz__zz_c2_interp_fp32_2_1) - $signed(10'h019));
  assign _zz__zz_c2_interp_fp32_2_1 = ($signed(_zz__zz_c2_interp_fp32_2_2) + $signed(_zz__zz_c2_interp_fp32_2_4));
  assign _zz__zz_c2_interp_fp32_2_2 = _zz__zz_c2_interp_fp32_2_3;
  assign _zz__zz_c2_interp_fp32_2_3 = {2'd0, _zz_c2_interp_fp32_1};
  assign _zz__zz_c2_interp_fp32_2_4 = _zz__zz_c2_interp_fp32_2_5;
  assign _zz__zz_c2_interp_fp32_2_5 = {4'd0, _zz_when_Fp16Ops_l372_32};
  assign _zz__zz_c2_interp_fp32_2_6 = _zz__zz_c2_interp_fp32_2_7;
  assign _zz__zz_c2_interp_fp32_2_8 = when_Fp16Ops_l389_2;
  assign _zz__zz_c2_interp_fp32_2_7 = {9'd0, _zz__zz_c2_interp_fp32_2_8};
  assign _zz_c2_interp_fp32_4 = _zz_c2_interp_fp32_2[7 : 0];
  assign _zz__zz_when_Fp16Ops_l473_1_1 = _zz__zz_when_Fp16Ops_l473_1_2;
  assign _zz__zz_when_Fp16Ops_l473_1_3 = c2_out_fp32[30 : 23];
  assign _zz__zz_when_Fp16Ops_l473_1_2 = {2'd0, _zz__zz_when_Fp16Ops_l473_1_3};
  assign _zz__zz_io_exec_out_4_1 = _zz__zz_io_exec_out_4_2;
  assign _zz__zz_io_exec_out_4 = _zz__zz_io_exec_out_4_1[4:0];
  assign _zz__zz_io_exec_out_4_2 = ($signed(6'h0e) - $signed(_zz__zz_io_exec_out_4_3));
  assign _zz__zz_io_exec_out_4_3 = _zz_when_Fp16Ops_l473_1[5:0];
  assign _zz__zz_io_exec_out_9 = (_zz__zz_io_exec_out_9_1 - 33'h000000001);
  assign _zz__zz_io_exec_out_9_1 = (33'h000000001 <<< _zz_io_exec_out_4);
  assign _zz__zz_io_exec_out_10 = {1'd0, _zz_io_exec_out_6};
  assign _zz__zz_io_exec_out_10_2 = (_zz_io_exec_out_7 && ((_zz_io_exec_out_8 || _zz_io_exec_out_9) || _zz_io_exec_out_6[0]));
  assign _zz__zz_io_exec_out_10_1 = {10'd0, _zz__zz_io_exec_out_10_2};
  assign _zz__zz_when_Fp16Ops_l499_2 = _zz__zz_when_Fp16Ops_l499_2_1;
  assign _zz__zz_when_Fp16Ops_l499_2_2 = _zz_when_Fp16Ops_l499_1;
  assign _zz__zz_when_Fp16Ops_l499_2_1 = {9'd0, _zz__zz_when_Fp16Ops_l499_2_2};
  assign _zz__zz_io_exec_out = _zz_when_Fp16Ops_l499_2[4 : 0];
  assign _zz_r2_base = 1'b1;
  assign _zz_r2_next = 1'b1;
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

  assign when_LutUnit_l70 = (io_load_en && (io_load_addr == 8'h0));
  assign FP16_ZERO = 16'h0;
  assign FP32_255 = 32'h437f0000;
  assign FP32_ONE = 32'h3f800000;
  assign FP32_ZERO = 32'h0;
  assign _zz_c0_in_fp32 = io_exec_in[15];
  assign _zz_c0_in_fp32_1 = io_exec_in[14 : 10];
  assign _zz_c0_in_fp32_2 = io_exec_in[9 : 0];
  assign when_Fp16Ops_l230 = (_zz_c0_in_fp32_1 == 5'h0);
  assign when_Fp16Ops_l231 = (_zz_c0_in_fp32_2 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230) begin
      if(when_Fp16Ops_l231) begin
        c0_in_fp32 = {_zz_c0_in_fp32,31'h0};
      end else begin
        c0_in_fp32 = {{_zz_c0_in_fp32,_zz_c0_in_fp32_8},{_zz_c0_in_fp32_10[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243) begin
        c0_in_fp32 = {{{_zz_c0_in_fp32,8'hff},_zz_c0_in_fp32_2},13'h0};
      end else begin
        c0_in_fp32 = {{{_zz_c0_in_fp32,_zz_c0_in_fp32_12},_zz_c0_in_fp32_2},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90 = {6'd0, _zz_c0_in_fp32_2};
  assign _zz_c0_in_fp32_3 = _zz_when_Fp16Ops_l90[15 : 8];
  assign _zz_c0_in_fp32_4 = (_zz_c0_in_fp32_3 == 8'h0);
  assign _zz_when_Fp16Ops_l90_1 = (_zz_c0_in_fp32_4 ? _zz_when_Fp16Ops_l90[7 : 0] : _zz_c0_in_fp32_3);
  assign _zz_when_Fp16Ops_l90_2 = _zz_when_Fp16Ops_l90_1[7 : 4];
  assign _zz_when_Fp16Ops_l90_3 = (_zz_when_Fp16Ops_l90_2 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_4 = (_zz_when_Fp16Ops_l90_3 ? _zz_when_Fp16Ops_l90_1[3 : 0] : _zz_when_Fp16Ops_l90_2);
  assign when_Fp16Ops_l90 = _zz_when_Fp16Ops_l90_4[3];
  always @(*) begin
    if(when_Fp16Ops_l90) begin
      _zz_c0_in_fp32_5 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92) begin
        _zz_c0_in_fp32_5 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94) begin
          _zz_c0_in_fp32_5 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96) begin
            _zz_c0_in_fp32_5 = 3'b011;
          end else begin
            _zz_c0_in_fp32_5 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92 = _zz_when_Fp16Ops_l90_4[2];
  assign when_Fp16Ops_l94 = _zz_when_Fp16Ops_l90_4[1];
  assign when_Fp16Ops_l96 = _zz_when_Fp16Ops_l90_4[0];
  assign _zz_c0_in_fp32_6 = (_zz_when_Fp16Ops_l90_3 ? _zz__zz_c0_in_fp32_6 : _zz__zz_c0_in_fp32_6_2);
  assign _zz_c0_in_fp32_7 = (_zz__zz_c0_in_fp32_7 + 5'h01);
  assign when_Fp16Ops_l243 = (_zz_c0_in_fp32_1 == 5'h1f);
  assign _zz_c0_diff = {(! reg_rmin[31]),reg_rmin[30 : 0]};
  assign _zz_when_Fp16Ops_l284 = c0_in_fp32[31];
  assign _zz_when_Fp16Ops_l284_1 = _zz_c0_diff[31];
  assign _zz_when_Fp16Ops_l323 = c0_in_fp32[30 : 23];
  assign _zz_when_Fp16Ops_l323_1 = _zz_c0_diff[30 : 23];
  assign when_Fp16Ops_l295 = (c0_in_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297 = (_zz_c0_diff[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289 = ((c0_in_fp32[30 : 23] == 8'hff) && (c0_in_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291 = ((_zz_c0_diff[30 : 23] == 8'hff) && (_zz_c0_diff[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280 = (((c0_in_fp32[30 : 23] == 8'hff) && (c0_in_fp32[22 : 0] != 23'h0)) || ((_zz_c0_diff[30 : 23] == 8'hff) && (_zz_c0_diff[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280) begin
      c0_diff = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283) begin
        if(when_Fp16Ops_l284) begin
          c0_diff = 32'h7fc00000;
        end else begin
          c0_diff = c0_in_fp32;
        end
      end else begin
        if(when_Fp16Ops_l289) begin
          c0_diff = c0_in_fp32;
        end else begin
          if(when_Fp16Ops_l291) begin
            c0_diff = _zz_c0_diff;
          end else begin
            if(when_Fp16Ops_l293) begin
              c0_diff = 32'h0;
            end else begin
              if(when_Fp16Ops_l295) begin
                c0_diff = _zz_c0_diff;
              end else begin
                if(when_Fp16Ops_l297) begin
                  c0_diff = c0_in_fp32;
                end else begin
                  if(when_Fp16Ops_l342) begin
                    c0_diff = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395) begin
                      c0_diff = {{_zz_c0_diff_1,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397) begin
                        c0_diff = {_zz_c0_diff_1,31'h0};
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

  assign when_Fp16Ops_l284 = (_zz_when_Fp16Ops_l284 != _zz_when_Fp16Ops_l284_1);
  assign _zz_when_Fp16Ops_l334 = {1'b1,c0_in_fp32[22 : 0]};
  assign _zz_when_Fp16Ops_l334_1 = {1'b1,_zz_c0_diff[22 : 0]};
  assign _zz_when_Fp16Ops_l334_2 = ((_zz_when_Fp16Ops_l323 < _zz_when_Fp16Ops_l323_1) || ((_zz_when_Fp16Ops_l323_1 == _zz_when_Fp16Ops_l323) && (_zz_when_Fp16Ops_l334 < _zz_when_Fp16Ops_l334_1)));
  assign _zz_c0_diff_1 = (_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l284_1 : _zz_when_Fp16Ops_l284);
  assign _zz_c0_diff_2 = (_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l323_1 : _zz_when_Fp16Ops_l323);
  assign _zz_when_Fp16Ops_l323_2 = (_zz_c0_diff_2 - (_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l323 : _zz_when_Fp16Ops_l323_1));
  assign _zz_when_Fp16Ops_l342 = {(_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l334_1 : _zz_when_Fp16Ops_l334),2'b00};
  assign when_Fp16Ops_l323 = (8'h1a <= _zz_when_Fp16Ops_l323_2);
  always @(*) begin
    if(when_Fp16Ops_l323) begin
      _zz_when_Fp16Ops_l342_1 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_1 = ({(_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l334 : _zz_when_Fp16Ops_l334_1),2'b00} >>> _zz_when_Fp16Ops_l323_2);
    end
  end

  assign when_Fp16Ops_l334 = (_zz_c0_diff_1 != (_zz_when_Fp16Ops_l334_2 ? _zz_when_Fp16Ops_l284 : _zz_when_Fp16Ops_l284_1));
  always @(*) begin
    if(when_Fp16Ops_l334) begin
      _zz_when_Fp16Ops_l342_2 = (_zz__zz_when_Fp16Ops_l342_2 - _zz__zz_when_Fp16Ops_l342_2_1);
    end else begin
      _zz_when_Fp16Ops_l342_2 = (_zz__zz_when_Fp16Ops_l342_2_2 + _zz__zz_when_Fp16Ops_l342_2_3);
    end
  end

  assign when_Fp16Ops_l342 = (_zz_when_Fp16Ops_l342_2 == 27'h0);
  assign _zz_when_Fp16Ops_l372 = {21'd0, _zz_when_Fp16Ops_l342_2};
  assign _zz_when_Fp16Ops_l372_1 = _zz_when_Fp16Ops_l372[47 : 16];
  assign _zz_when_Fp16Ops_l372_2 = _zz_when_Fp16Ops_l372_1[31 : 16];
  assign _zz_when_Fp16Ops_l372_3 = (_zz_when_Fp16Ops_l372_2 == 16'h0);
  assign _zz_when_Fp16Ops_l90_5 = (_zz_when_Fp16Ops_l372_3 ? _zz_when_Fp16Ops_l372_1[15 : 0] : _zz_when_Fp16Ops_l372_2);
  assign _zz_when_Fp16Ops_l90_6 = _zz_when_Fp16Ops_l90_5[15 : 8];
  assign _zz_when_Fp16Ops_l90_7 = (_zz_when_Fp16Ops_l90_6 == 8'h0);
  assign _zz_when_Fp16Ops_l90_8 = (_zz_when_Fp16Ops_l90_7 ? _zz_when_Fp16Ops_l90_5[7 : 0] : _zz_when_Fp16Ops_l90_6);
  assign _zz_when_Fp16Ops_l90_9 = _zz_when_Fp16Ops_l90_8[7 : 4];
  assign _zz_when_Fp16Ops_l90_10 = (_zz_when_Fp16Ops_l90_9 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_11 = (_zz_when_Fp16Ops_l90_10 ? _zz_when_Fp16Ops_l90_8[3 : 0] : _zz_when_Fp16Ops_l90_9);
  assign when_Fp16Ops_l90_1 = _zz_when_Fp16Ops_l90_11[3];
  always @(*) begin
    if(when_Fp16Ops_l90_1) begin
      _zz_when_Fp16Ops_l372_4 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_1) begin
        _zz_when_Fp16Ops_l372_4 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_1) begin
          _zz_when_Fp16Ops_l372_4 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_1) begin
            _zz_when_Fp16Ops_l372_4 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_4 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_1 = _zz_when_Fp16Ops_l90_11[2];
  assign when_Fp16Ops_l94_1 = _zz_when_Fp16Ops_l90_11[1];
  assign when_Fp16Ops_l96_1 = _zz_when_Fp16Ops_l90_11[0];
  assign _zz_when_Fp16Ops_l372_5 = (_zz_when_Fp16Ops_l90_10 ? _zz__zz_when_Fp16Ops_l372_5 : _zz__zz_when_Fp16Ops_l372_5_2);
  assign _zz_when_Fp16Ops_l372_6 = (_zz_when_Fp16Ops_l90_7 ? _zz__zz_when_Fp16Ops_l372_6 : _zz__zz_when_Fp16Ops_l372_6_2);
  assign _zz_when_Fp16Ops_l90_12 = _zz_when_Fp16Ops_l372[15 : 0];
  assign _zz_when_Fp16Ops_l90_13 = _zz_when_Fp16Ops_l90_12[15 : 8];
  assign _zz_when_Fp16Ops_l372_7 = (_zz_when_Fp16Ops_l90_13 == 8'h0);
  assign _zz_when_Fp16Ops_l90_14 = (_zz_when_Fp16Ops_l372_7 ? _zz_when_Fp16Ops_l90_12[7 : 0] : _zz_when_Fp16Ops_l90_13);
  assign _zz_when_Fp16Ops_l90_15 = _zz_when_Fp16Ops_l90_14[7 : 4];
  assign _zz_when_Fp16Ops_l90_16 = (_zz_when_Fp16Ops_l90_15 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_17 = (_zz_when_Fp16Ops_l90_16 ? _zz_when_Fp16Ops_l90_14[3 : 0] : _zz_when_Fp16Ops_l90_15);
  assign when_Fp16Ops_l90_2 = _zz_when_Fp16Ops_l90_17[3];
  always @(*) begin
    if(when_Fp16Ops_l90_2) begin
      _zz_when_Fp16Ops_l372_8 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_2) begin
        _zz_when_Fp16Ops_l372_8 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_2) begin
          _zz_when_Fp16Ops_l372_8 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_2) begin
            _zz_when_Fp16Ops_l372_8 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_8 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_2 = _zz_when_Fp16Ops_l90_17[2];
  assign when_Fp16Ops_l94_2 = _zz_when_Fp16Ops_l90_17[1];
  assign when_Fp16Ops_l96_2 = _zz_when_Fp16Ops_l90_17[0];
  assign _zz_when_Fp16Ops_l372_9 = (_zz_when_Fp16Ops_l90_16 ? _zz__zz_when_Fp16Ops_l372_9 : _zz__zz_when_Fp16Ops_l372_9_2);
  assign _zz_when_Fp16Ops_l372_10 = (6'h2f - ((_zz_when_Fp16Ops_l372_1 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_10 : (_zz_when_Fp16Ops_l372_3 ? _zz__zz_when_Fp16Ops_l372_10_6 : _zz__zz_when_Fp16Ops_l372_10_8)));
  assign when_Fp16Ops_l372 = (6'h19 < _zz_when_Fp16Ops_l372_10);
  always @(*) begin
    if(when_Fp16Ops_l372) begin
      _zz_when_Fp16Ops_l389 = (_zz_when_Fp16Ops_l342_2 >>> _zz__zz_when_Fp16Ops_l389);
    end else begin
      if(when_Fp16Ops_l374) begin
        _zz_when_Fp16Ops_l389 = (_zz_when_Fp16Ops_l342_2 <<< _zz__zz_when_Fp16Ops_l389_2);
      end else begin
        _zz_when_Fp16Ops_l389 = _zz_when_Fp16Ops_l342_2;
      end
    end
  end

  assign when_Fp16Ops_l374 = (_zz_when_Fp16Ops_l372_10 < 6'h19);
  assign _zz_when_Fp16Ops_l389_1 = (_zz__zz_when_Fp16Ops_l389_1_1 + _zz__zz_when_Fp16Ops_l389_1_3);
  assign when_Fp16Ops_l389 = _zz_when_Fp16Ops_l389_1[23];
  assign _zz_c0_diff_3 = ($signed(_zz__zz_c0_diff_3) + $signed(_zz__zz_c0_diff_3_6));
  always @(*) begin
    if(when_Fp16Ops_l389) begin
      _zz_c0_diff_4 = 23'h0;
    end else begin
      _zz_c0_diff_4 = _zz_when_Fp16Ops_l389_1[22 : 0];
    end
  end

  assign when_Fp16Ops_l395 = ($signed(10'h0ff) <= $signed(_zz_c0_diff_3));
  assign when_Fp16Ops_l397 = ($signed(_zz_c0_diff_3) <= $signed(10'h0));
  assign when_Fp16Ops_l283 = (when_Fp16Ops_l289 && when_Fp16Ops_l291);
  assign when_Fp16Ops_l293 = (when_Fp16Ops_l295 && when_Fp16Ops_l297);
  assign _zz_when_Fp16Ops_l525 = reg_rmin[31];
  assign _zz_when_Fp16Ops_l525_1 = c0_in_fp32[31];
  assign _zz_c0_below = reg_rmin[30 : 0];
  assign _zz_c0_below_1 = c0_in_fp32[30 : 0];
  assign _zz_c0_below_2 = (reg_rmin[30 : 0] == 31'h0);
  assign _zz_c0_below_3 = (c0_in_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l521 = (((reg_rmin[30 : 23] == 8'hff) && (reg_rmin[22 : 0] != 23'h0)) || ((c0_in_fp32[30 : 23] == 8'hff) && (c0_in_fp32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l521) begin
      c0_below = 1'b0;
    end else begin
      if(when_Fp16Ops_l523) begin
        c0_below = 1'b0;
      end else begin
        if(when_Fp16Ops_l525) begin
          c0_below = (! (_zz_c0_below_2 && _zz_c0_below_3));
        end else begin
          if(when_Fp16Ops_l528) begin
            c0_below = 1'b0;
          end else begin
            if(when_Fp16Ops_l530) begin
              c0_below = (_zz_c0_below_1 < _zz_c0_below);
            end else begin
              c0_below = (_zz_c0_below < _zz_c0_below_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l523 = (_zz_c0_below_2 && _zz_c0_below_3);
  assign when_Fp16Ops_l525 = ((! _zz_when_Fp16Ops_l525) && _zz_when_Fp16Ops_l525_1);
  assign when_Fp16Ops_l528 = (_zz_when_Fp16Ops_l525 && (! _zz_when_Fp16Ops_l525_1));
  assign when_Fp16Ops_l530 = (! _zz_when_Fp16Ops_l525);
  assign _zz_when_Fp16Ops_l525_2 = c0_in_fp32[31];
  assign _zz_when_Fp16Ops_l525_3 = reg_rmax[31];
  assign _zz_c0_above = c0_in_fp32[30 : 0];
  assign _zz_c0_above_1 = reg_rmax[30 : 0];
  assign _zz_c0_above_2 = (c0_in_fp32[30 : 0] == 31'h0);
  assign _zz_c0_above_3 = (reg_rmax[30 : 0] == 31'h0);
  assign when_Fp16Ops_l521_1 = (((c0_in_fp32[30 : 23] == 8'hff) && (c0_in_fp32[22 : 0] != 23'h0)) || ((reg_rmax[30 : 23] == 8'hff) && (reg_rmax[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l521_1) begin
      c0_above = 1'b0;
    end else begin
      if(when_Fp16Ops_l523_1) begin
        c0_above = 1'b0;
      end else begin
        if(when_Fp16Ops_l525_1) begin
          c0_above = (! (_zz_c0_above_2 && _zz_c0_above_3));
        end else begin
          if(when_Fp16Ops_l528_1) begin
            c0_above = 1'b0;
          end else begin
            if(when_Fp16Ops_l530_1) begin
              c0_above = (_zz_c0_above_1 < _zz_c0_above);
            end else begin
              c0_above = (_zz_c0_above < _zz_c0_above_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l523_1 = (_zz_c0_above_2 && _zz_c0_above_3);
  assign when_Fp16Ops_l525_1 = ((! _zz_when_Fp16Ops_l525_2) && _zz_when_Fp16Ops_l525_3);
  assign when_Fp16Ops_l528_1 = (_zz_when_Fp16Ops_l525_2 && (! _zz_when_Fp16Ops_l525_3));
  assign when_Fp16Ops_l530_1 = (! _zz_when_Fp16Ops_l525_2);
  assign _zz_c0_norm_raw = (c0_diff[31] ^ reg_rinv[31]);
  assign when_Fp16Ops_l546 = (((c0_diff[30 : 23] == 8'hff) && (c0_diff[22 : 0] != 23'h0)) || ((reg_rinv[30 : 23] == 8'hff) && (reg_rinv[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546) begin
      c0_norm_raw = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548) begin
        c0_norm_raw = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550) begin
          c0_norm_raw = {{_zz_c0_norm_raw,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552) begin
            c0_norm_raw = {_zz_c0_norm_raw,31'h0};
          end else begin
            if(when_Fp16Ops_l584) begin
              c0_norm_raw = {{_zz_c0_norm_raw,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586) begin
                c0_norm_raw = {_zz_c0_norm_raw,31'h0};
              end else begin
                c0_norm_raw = {{_zz_c0_norm_raw,_zz_c0_norm_raw_3},_zz_c0_norm_raw_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568 = ({1'b1,c0_diff[22 : 0]} * {1'b1,reg_rinv[22 : 0]});
  assign when_Fp16Ops_l568 = _zz_when_Fp16Ops_l568[47];
  always @(*) begin
    if(when_Fp16Ops_l568) begin
      _zz_when_Fp16Ops_l581 = _zz_when_Fp16Ops_l568[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581 = _zz_when_Fp16Ops_l568[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568) begin
      _zz_when_Fp16Ops_l581_1 = _zz_when_Fp16Ops_l568[23];
    end else begin
      _zz_when_Fp16Ops_l581_1 = _zz_when_Fp16Ops_l568[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_2 = (_zz__zz_when_Fp16Ops_l581_2 + _zz__zz_when_Fp16Ops_l581_2_1);
  assign when_Fp16Ops_l581 = _zz_when_Fp16Ops_l581_2[23];
  assign _zz_c0_norm_raw_1 = ($signed(_zz__zz_c0_norm_raw_1) + $signed(_zz__zz_c0_norm_raw_1_12));
  always @(*) begin
    if(when_Fp16Ops_l581) begin
      _zz_c0_norm_raw_2 = 23'h0;
    end else begin
      _zz_c0_norm_raw_2 = _zz_when_Fp16Ops_l581_2[22 : 0];
    end
  end

  assign when_Fp16Ops_l584 = ($signed(10'h0ff) <= $signed(_zz_c0_norm_raw_1));
  assign when_Fp16Ops_l586 = ($signed(_zz_c0_norm_raw_1) <= $signed(10'h0));
  assign when_Fp16Ops_l548 = ((((c0_diff[30 : 23] == 8'hff) && (c0_diff[22 : 0] == 23'h0)) && (reg_rinv[30 : 0] == 31'h0)) || ((c0_diff[30 : 0] == 31'h0) && ((reg_rinv[30 : 23] == 8'hff) && (reg_rinv[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550 = (((c0_diff[30 : 23] == 8'hff) && (c0_diff[22 : 0] == 23'h0)) || ((reg_rinv[30 : 23] == 8'hff) && (reg_rinv[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552 = ((c0_diff[30 : 0] == 31'h0) || (reg_rinv[30 : 0] == 31'h0));
  always @(*) begin
    if(c0_below) begin
      c0_norm = FP32_ZERO;
    end else begin
      if(c0_above) begin
        c0_norm = FP32_ONE;
      end else begin
        c0_norm = c0_norm_raw;
      end
    end
  end

  assign _zz_c1_mapped_fp32 = (p0_norm[31] ^ FP32_255[31]);
  assign when_Fp16Ops_l546_1 = (((p0_norm[30 : 23] == 8'hff) && (p0_norm[22 : 0] != 23'h0)) || ((FP32_255[30 : 23] == 8'hff) && (FP32_255[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_1) begin
      c1_mapped_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_1) begin
        c1_mapped_fp32 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_1) begin
          c1_mapped_fp32 = {{_zz_c1_mapped_fp32,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_1) begin
            c1_mapped_fp32 = {_zz_c1_mapped_fp32,31'h0};
          end else begin
            if(when_Fp16Ops_l584_1) begin
              c1_mapped_fp32 = {{_zz_c1_mapped_fp32,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_1) begin
                c1_mapped_fp32 = {_zz_c1_mapped_fp32,31'h0};
              end else begin
                c1_mapped_fp32 = {{_zz_c1_mapped_fp32,_zz_c1_mapped_fp32_3},_zz_c1_mapped_fp32_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_1 = ({1'b1,p0_norm[22 : 0]} * {1'b1,FP32_255[22 : 0]});
  assign when_Fp16Ops_l568_1 = _zz_when_Fp16Ops_l568_1[47];
  always @(*) begin
    if(when_Fp16Ops_l568_1) begin
      _zz_when_Fp16Ops_l581_3 = _zz_when_Fp16Ops_l568_1[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_3 = _zz_when_Fp16Ops_l568_1[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_1) begin
      _zz_when_Fp16Ops_l581_4 = _zz_when_Fp16Ops_l568_1[23];
    end else begin
      _zz_when_Fp16Ops_l581_4 = _zz_when_Fp16Ops_l568_1[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_5 = (_zz__zz_when_Fp16Ops_l581_5 + _zz__zz_when_Fp16Ops_l581_5_1);
  assign when_Fp16Ops_l581_1 = _zz_when_Fp16Ops_l581_5[23];
  assign _zz_c1_mapped_fp32_1 = ($signed(_zz__zz_c1_mapped_fp32_1) + $signed(_zz__zz_c1_mapped_fp32_1_12));
  always @(*) begin
    if(when_Fp16Ops_l581_1) begin
      _zz_c1_mapped_fp32_2 = 23'h0;
    end else begin
      _zz_c1_mapped_fp32_2 = _zz_when_Fp16Ops_l581_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_1 = ($signed(10'h0ff) <= $signed(_zz_c1_mapped_fp32_1));
  assign when_Fp16Ops_l586_1 = ($signed(_zz_c1_mapped_fp32_1) <= $signed(10'h0));
  assign when_Fp16Ops_l548_1 = ((((p0_norm[30 : 23] == 8'hff) && (p0_norm[22 : 0] == 23'h0)) && (FP32_255[30 : 0] == 31'h0)) || ((p0_norm[30 : 0] == 31'h0) && ((FP32_255[30 : 23] == 8'hff) && (FP32_255[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_1 = (((p0_norm[30 : 23] == 8'hff) && (p0_norm[22 : 0] == 23'h0)) || ((FP32_255[30 : 23] == 8'hff) && (FP32_255[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_1 = ((p0_norm[30 : 0] == 31'h0) || (FP32_255[30 : 0] == 31'h0));
  assign _zz_c1_mapped = c1_mapped_fp32[31];
  assign _zz_c1_mapped_1 = {1'b1,c1_mapped_fp32[22 : 0]};
  assign _zz_when_Fp16Ops_l473 = ($signed(_zz__zz_when_Fp16Ops_l473) - $signed(10'h070));
  assign when_Fp16Ops_l473 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473));
  assign when_Fp16Ops_l461 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473)) && ($signed(_zz_when_Fp16Ops_l473) < $signed(10'h01f)));
  assign when_Fp16Ops_l467 = (($signed(_zz_when_Fp16Ops_l473) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473)));
  assign _zz_c1_mapped_2 = {8'h0,_zz_c1_mapped_1};
  assign _zz_c1_mapped_3 = (_zz__zz_c1_mapped_3 - 5'h02);
  assign _zz_c1_mapped_4 = (_zz_c1_mapped_2 >>> _zz_c1_mapped_3);
  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_c1_mapped_5 = _zz_c1_mapped_1[22 : 13];
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_c1_mapped_5 = _zz_c1_mapped_4[11 : 2];
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_c1_mapped_5 = 10'h0;
        end else begin
          _zz_c1_mapped_5 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_c1_mapped_6 = _zz_c1_mapped_1[12];
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_c1_mapped_6 = _zz_c1_mapped_4[1];
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_c1_mapped_6 = 1'b0;
        end else begin
          _zz_c1_mapped_6 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_c1_mapped_7 = _zz_c1_mapped_1[11];
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_c1_mapped_7 = _zz_c1_mapped_4[0];
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_c1_mapped_7 = 1'b0;
        end else begin
          _zz_c1_mapped_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_c1_mapped_8 = (|_zz_c1_mapped_1[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_c1_mapped_8 = (|(_zz_c1_mapped_2 & _zz__zz_c1_mapped_8[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_c1_mapped_8 = 1'b0;
        end else begin
          _zz_c1_mapped_8 = (|_zz_c1_mapped_1);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461) begin
      _zz_c1_mapped_9 = _zz_when_Fp16Ops_l473;
    end else begin
      if(when_Fp16Ops_l467) begin
        _zz_c1_mapped_9 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473) begin
          _zz_c1_mapped_9 = 10'h01f;
        end else begin
          _zz_c1_mapped_9 = 10'h0;
        end
      end
    end
  end

  assign _zz_c1_mapped_10 = (_zz__zz_c1_mapped_10 + _zz__zz_c1_mapped_10_1);
  assign _zz_c1_mapped_11 = _zz_c1_mapped_10[10];
  assign _zz_c1_mapped_12 = ($signed(_zz_c1_mapped_9) + $signed(_zz__zz_c1_mapped_12));
  assign _zz_c1_mapped_13 = (_zz_c1_mapped_11 ? 10'h0 : _zz_c1_mapped_10[9 : 0]);
  assign when_Fp16Ops_l496 = ((c1_mapped_fp32[30 : 23] == 8'hff) && (c1_mapped_fp32[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496) begin
      c1_mapped = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497) begin
        c1_mapped = {{_zz_c1_mapped,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498) begin
          c1_mapped = {_zz_c1_mapped,15'h0};
        end else begin
          if(when_Fp16Ops_l499) begin
            c1_mapped = {{_zz_c1_mapped,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500) begin
              c1_mapped = {{_zz_c1_mapped,5'h0},_zz_c1_mapped_13};
            end else begin
              if(when_Fp16Ops_l501) begin
                c1_mapped = {{_zz_c1_mapped,_zz_c1_mapped_14},_zz_c1_mapped_13};
              end else begin
                c1_mapped = {_zz_c1_mapped,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497 = ((c1_mapped_fp32[30 : 23] == 8'hff) && (c1_mapped_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498 = (c1_mapped_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499 = ($signed(10'h01f) <= $signed(_zz_c1_mapped_12));
  assign when_Fp16Ops_l500 = ($signed(_zz_c1_mapped_12) == $signed(10'h0));
  assign when_Fp16Ops_l501 = ($signed(10'h0) < $signed(_zz_c1_mapped_12));
  assign c1_exp_u = c1_mapped[14 : 10];
  assign c1_man_u = c1_mapped[9 : 0];
  assign c1_sign_b = c1_mapped[15];
  assign c1_full = {1'b1,c1_man_u};
  always @(*) begin
    c1_idx = 8'h0;
    if(when_LutUnit_l155) begin
      c1_idx = 8'h0;
    end else begin
      if(when_LutUnit_l158) begin
        c1_idx = 8'hff;
      end else begin
        if(when_LutUnit_l161) begin
          c1_idx = 8'h0;
        end else begin
          if(when_LutUnit_l175) begin
            c1_idx = 8'h01;
          end else begin
            if(when_LutUnit_l178) begin
              c1_idx = {6'd0, _zz_c1_idx};
            end else begin
              if(when_LutUnit_l181) begin
                c1_idx = {5'd0, _zz_c1_idx_1};
              end else begin
                if(when_LutUnit_l184) begin
                  c1_idx = {4'd0, _zz_c1_idx_2};
                end else begin
                  if(when_LutUnit_l187) begin
                    c1_idx = {3'd0, _zz_c1_idx_3};
                  end else begin
                    if(when_LutUnit_l190) begin
                      c1_idx = {2'd0, _zz_c1_idx_4};
                    end else begin
                      if(when_LutUnit_l193) begin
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
    if(when_LutUnit_l155) begin
      c1_frac = 8'h0;
    end else begin
      if(when_LutUnit_l158) begin
        c1_frac = 8'h0;
      end else begin
        if(when_LutUnit_l161) begin
          if(when_LutUnit_l164) begin
            c1_frac = c1_full[10 : 3];
          end else begin
            if(when_LutUnit_l165) begin
              c1_frac = {c1_full[10 : 4],1'b0};
            end else begin
              if(when_LutUnit_l166) begin
                c1_frac = {c1_full[10 : 5],2'b00};
              end else begin
                if(when_LutUnit_l167) begin
                  c1_frac = {c1_full[10 : 6],3'b000};
                end else begin
                  if(when_LutUnit_l168) begin
                    c1_frac = {c1_full[10 : 7],4'b0000};
                  end else begin
                    if(when_LutUnit_l169) begin
                      c1_frac = {c1_full[10 : 8],5'h0};
                    end else begin
                      if(when_LutUnit_l170) begin
                        c1_frac = {c1_full[10 : 9],6'h0};
                      end else begin
                        if(when_LutUnit_l171) begin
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
          if(when_LutUnit_l175) begin
            c1_frac = c1_full[9 : 2];
          end else begin
            if(when_LutUnit_l178) begin
              c1_frac = c1_full[8 : 1];
            end else begin
              if(when_LutUnit_l181) begin
                c1_frac = c1_full[7 : 0];
              end else begin
                if(when_LutUnit_l184) begin
                  c1_frac = {c1_full[6 : 0],1'b0};
                end else begin
                  if(when_LutUnit_l187) begin
                    c1_frac = {c1_full[5 : 0],2'b00};
                  end else begin
                    if(when_LutUnit_l190) begin
                      c1_frac = {c1_full[4 : 0],3'b000};
                    end else begin
                      if(when_LutUnit_l193) begin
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

  assign when_LutUnit_l155 = (c1_sign_b || (c1_exp_u == 5'h0));
  assign _zz_when_LutUnit_l164 = (5'h11 - c1_exp_u);
  assign when_LutUnit_l164 = (_zz_when_LutUnit_l164 <= 5'h03);
  assign when_LutUnit_l165 = (_zz_when_LutUnit_l164 == 5'h04);
  assign when_LutUnit_l166 = (_zz_when_LutUnit_l164 == 5'h05);
  assign when_LutUnit_l167 = (_zz_when_LutUnit_l164 == 5'h06);
  assign when_LutUnit_l168 = (_zz_when_LutUnit_l164 == 5'h07);
  assign when_LutUnit_l169 = (_zz_when_LutUnit_l164 == 5'h08);
  assign when_LutUnit_l170 = (_zz_when_LutUnit_l164 == 5'h09);
  assign when_LutUnit_l171 = (_zz_when_LutUnit_l164 == 5'h0a);
  assign _zz_when_LutUnit_l175 = (c1_exp_u - 5'h0f);
  assign when_LutUnit_l175 = (_zz_when_LutUnit_l175 == 5'h0);
  assign when_LutUnit_l178 = (_zz_when_LutUnit_l175 == 5'h01);
  assign when_LutUnit_l181 = (_zz_when_LutUnit_l175 == 5'h02);
  assign when_LutUnit_l184 = (_zz_when_LutUnit_l175 == 5'h03);
  assign when_LutUnit_l187 = (_zz_when_LutUnit_l175 == 5'h04);
  assign when_LutUnit_l190 = (_zz_when_LutUnit_l175 == 5'h05);
  assign when_LutUnit_l193 = (_zz_when_LutUnit_l175 == 5'h06);
  assign when_LutUnit_l158 = (5'h17 <= c1_exp_u);
  assign when_LutUnit_l161 = (c1_exp_u < 5'h0f);
  assign c1_base_addr = (p0_above ? 8'hff : ((8'hfe < c1_idx) ? 8'hfe : c1_idx));
  assign c1_next_addr = (p0_above ? 8'hff : _zz_c1_next_addr);
  assign when_LutUnit_l208 = (c1_frac == 8'h0);
  always @(*) begin
    if(when_LutUnit_l208) begin
      c1_frac_fp = FP16_ZERO;
    end else begin
      c1_frac_fp = {{1'b0,_zz_c1_frac_fp_2},_zz_c1_frac_fp_1};
    end
  end

  always @(*) begin
    _zz_c1_frac_fp = 3'b000;
    if(when_LutUnit_l213) begin
      _zz_c1_frac_fp = 3'b111;
    end else begin
      if(when_LutUnit_l214) begin
        _zz_c1_frac_fp = 3'b110;
      end else begin
        if(when_LutUnit_l215) begin
          _zz_c1_frac_fp = 3'b101;
        end else begin
          if(when_LutUnit_l216) begin
            _zz_c1_frac_fp = 3'b100;
          end else begin
            if(when_LutUnit_l217) begin
              _zz_c1_frac_fp = 3'b011;
            end else begin
              if(when_LutUnit_l218) begin
                _zz_c1_frac_fp = 3'b010;
              end else begin
                if(when_LutUnit_l219) begin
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

  assign when_LutUnit_l213 = c1_frac[7];
  assign when_LutUnit_l214 = c1_frac[6];
  assign when_LutUnit_l215 = c1_frac[5];
  assign when_LutUnit_l216 = c1_frac[4];
  assign when_LutUnit_l217 = c1_frac[3];
  assign when_LutUnit_l218 = c1_frac[2];
  assign when_LutUnit_l219 = c1_frac[1];
  assign when_LutUnit_l224 = (_zz_c1_frac_fp == 3'b111);
  always @(*) begin
    if(when_LutUnit_l224) begin
      _zz_c1_frac_fp_1 = {c1_frac[6 : 0],3'b000};
    end else begin
      if(when_LutUnit_l225) begin
        _zz_c1_frac_fp_1 = {c1_frac[5 : 0],4'b0000};
      end else begin
        if(when_LutUnit_l226) begin
          _zz_c1_frac_fp_1 = {c1_frac[4 : 0],5'h0};
        end else begin
          if(when_LutUnit_l227) begin
            _zz_c1_frac_fp_1 = {c1_frac[3 : 0],6'h0};
          end else begin
            if(when_LutUnit_l228) begin
              _zz_c1_frac_fp_1 = {c1_frac[2 : 0],7'h0};
            end else begin
              if(when_LutUnit_l229) begin
                _zz_c1_frac_fp_1 = {c1_frac[1 : 0],8'h0};
              end else begin
                if(when_LutUnit_l230) begin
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

  assign when_LutUnit_l225 = (_zz_c1_frac_fp == 3'b110);
  assign when_LutUnit_l226 = (_zz_c1_frac_fp == 3'b101);
  assign when_LutUnit_l227 = (_zz_c1_frac_fp == 3'b100);
  assign when_LutUnit_l228 = (_zz_c1_frac_fp == 3'b011);
  assign when_LutUnit_l229 = (_zz_c1_frac_fp == 3'b010);
  assign when_LutUnit_l230 = (_zz_c1_frac_fp == 3'b001);
  assign r2_base = ramMem_spinal_port1;
  assign r2_next = ramMem_spinal_port2;
  assign _zz_p1_frac_fp32_1 = c1_frac_fp[15];
  assign _zz_when_Fp16Ops_l230 = c1_frac_fp[14 : 10];
  assign _zz_when_Fp16Ops_l231 = c1_frac_fp[9 : 0];
  assign when_Fp16Ops_l230_1 = (_zz_when_Fp16Ops_l230 == 5'h0);
  assign when_Fp16Ops_l231_1 = (_zz_when_Fp16Ops_l231 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_1) begin
      if(when_Fp16Ops_l231_1) begin
        _zz_p1_frac_fp32 = {_zz_p1_frac_fp32_1,31'h0};
      end else begin
        _zz_p1_frac_fp32 = {{_zz_p1_frac_fp32_1,_zz__zz_p1_frac_fp32},{_zz__zz_p1_frac_fp32_2[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_1) begin
        _zz_p1_frac_fp32 = {{{_zz_p1_frac_fp32_1,8'hff},_zz_when_Fp16Ops_l231},13'h0};
      end else begin
        _zz_p1_frac_fp32 = {{{_zz_p1_frac_fp32_1,_zz__zz_p1_frac_fp32_6},_zz_when_Fp16Ops_l231},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_18 = {6'd0, _zz_when_Fp16Ops_l231};
  assign _zz_when_Fp16Ops_l90_19 = _zz_when_Fp16Ops_l90_18[15 : 8];
  assign _zz_p1_frac_fp32_2 = (_zz_when_Fp16Ops_l90_19 == 8'h0);
  assign _zz_when_Fp16Ops_l90_20 = (_zz_p1_frac_fp32_2 ? _zz_when_Fp16Ops_l90_18[7 : 0] : _zz_when_Fp16Ops_l90_19);
  assign _zz_when_Fp16Ops_l90_21 = _zz_when_Fp16Ops_l90_20[7 : 4];
  assign _zz_when_Fp16Ops_l90_22 = (_zz_when_Fp16Ops_l90_21 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_23 = (_zz_when_Fp16Ops_l90_22 ? _zz_when_Fp16Ops_l90_20[3 : 0] : _zz_when_Fp16Ops_l90_21);
  assign when_Fp16Ops_l90_3 = _zz_when_Fp16Ops_l90_23[3];
  always @(*) begin
    if(when_Fp16Ops_l90_3) begin
      _zz_p1_frac_fp32_3 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_3) begin
        _zz_p1_frac_fp32_3 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_3) begin
          _zz_p1_frac_fp32_3 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_3) begin
            _zz_p1_frac_fp32_3 = 3'b011;
          end else begin
            _zz_p1_frac_fp32_3 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_3 = _zz_when_Fp16Ops_l90_23[2];
  assign when_Fp16Ops_l94_3 = _zz_when_Fp16Ops_l90_23[1];
  assign when_Fp16Ops_l96_3 = _zz_when_Fp16Ops_l90_23[0];
  assign _zz_p1_frac_fp32_4 = (_zz_when_Fp16Ops_l90_22 ? _zz__zz_p1_frac_fp32_4 : _zz__zz_p1_frac_fp32_4_2);
  assign _zz_p1_frac_fp32_5 = (_zz__zz_p1_frac_fp32_5 + 5'h01);
  assign when_Fp16Ops_l243_1 = (_zz_when_Fp16Ops_l230 == 5'h1f);
  assign _zz_r2_base_fp32 = r2_base[15];
  assign _zz_r2_base_fp32_1 = r2_base[14 : 10];
  assign _zz_r2_base_fp32_2 = r2_base[9 : 0];
  assign when_Fp16Ops_l230_2 = (_zz_r2_base_fp32_1 == 5'h0);
  assign when_Fp16Ops_l231_2 = (_zz_r2_base_fp32_2 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_2) begin
      if(when_Fp16Ops_l231_2) begin
        r2_base_fp32 = {_zz_r2_base_fp32,31'h0};
      end else begin
        r2_base_fp32 = {{_zz_r2_base_fp32,_zz_r2_base_fp32_8},{_zz_r2_base_fp32_10[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_2) begin
        r2_base_fp32 = {{{_zz_r2_base_fp32,8'hff},_zz_r2_base_fp32_2},13'h0};
      end else begin
        r2_base_fp32 = {{{_zz_r2_base_fp32,_zz_r2_base_fp32_12},_zz_r2_base_fp32_2},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_24 = {6'd0, _zz_r2_base_fp32_2};
  assign _zz_r2_base_fp32_3 = _zz_when_Fp16Ops_l90_24[15 : 8];
  assign _zz_r2_base_fp32_4 = (_zz_r2_base_fp32_3 == 8'h0);
  assign _zz_when_Fp16Ops_l90_25 = (_zz_r2_base_fp32_4 ? _zz_when_Fp16Ops_l90_24[7 : 0] : _zz_r2_base_fp32_3);
  assign _zz_when_Fp16Ops_l90_26 = _zz_when_Fp16Ops_l90_25[7 : 4];
  assign _zz_when_Fp16Ops_l90_27 = (_zz_when_Fp16Ops_l90_26 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_28 = (_zz_when_Fp16Ops_l90_27 ? _zz_when_Fp16Ops_l90_25[3 : 0] : _zz_when_Fp16Ops_l90_26);
  assign when_Fp16Ops_l90_4 = _zz_when_Fp16Ops_l90_28[3];
  always @(*) begin
    if(when_Fp16Ops_l90_4) begin
      _zz_r2_base_fp32_5 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_4) begin
        _zz_r2_base_fp32_5 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_4) begin
          _zz_r2_base_fp32_5 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_4) begin
            _zz_r2_base_fp32_5 = 3'b011;
          end else begin
            _zz_r2_base_fp32_5 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_4 = _zz_when_Fp16Ops_l90_28[2];
  assign when_Fp16Ops_l94_4 = _zz_when_Fp16Ops_l90_28[1];
  assign when_Fp16Ops_l96_4 = _zz_when_Fp16Ops_l90_28[0];
  assign _zz_r2_base_fp32_6 = (_zz_when_Fp16Ops_l90_27 ? _zz__zz_r2_base_fp32_6 : _zz__zz_r2_base_fp32_6_2);
  assign _zz_r2_base_fp32_7 = (_zz__zz_r2_base_fp32_7 + 5'h01);
  assign when_Fp16Ops_l243_2 = (_zz_r2_base_fp32_1 == 5'h1f);
  assign _zz_r2_next_fp32 = r2_next[15];
  assign _zz_r2_next_fp32_1 = r2_next[14 : 10];
  assign _zz_r2_next_fp32_2 = r2_next[9 : 0];
  assign when_Fp16Ops_l230_3 = (_zz_r2_next_fp32_1 == 5'h0);
  assign when_Fp16Ops_l231_3 = (_zz_r2_next_fp32_2 == 10'h0);
  always @(*) begin
    if(when_Fp16Ops_l230_3) begin
      if(when_Fp16Ops_l231_3) begin
        r2_next_fp32 = {_zz_r2_next_fp32,31'h0};
      end else begin
        r2_next_fp32 = {{_zz_r2_next_fp32,_zz_r2_next_fp32_8},{_zz_r2_next_fp32_10[9 : 0],13'h0}};
      end
    end else begin
      if(when_Fp16Ops_l243_3) begin
        r2_next_fp32 = {{{_zz_r2_next_fp32,8'hff},_zz_r2_next_fp32_2},13'h0};
      end else begin
        r2_next_fp32 = {{{_zz_r2_next_fp32,_zz_r2_next_fp32_12},_zz_r2_next_fp32_2},13'h0};
      end
    end
  end

  assign _zz_when_Fp16Ops_l90_29 = {6'd0, _zz_r2_next_fp32_2};
  assign _zz_r2_next_fp32_3 = _zz_when_Fp16Ops_l90_29[15 : 8];
  assign _zz_r2_next_fp32_4 = (_zz_r2_next_fp32_3 == 8'h0);
  assign _zz_when_Fp16Ops_l90_30 = (_zz_r2_next_fp32_4 ? _zz_when_Fp16Ops_l90_29[7 : 0] : _zz_r2_next_fp32_3);
  assign _zz_when_Fp16Ops_l90_31 = _zz_when_Fp16Ops_l90_30[7 : 4];
  assign _zz_when_Fp16Ops_l90_32 = (_zz_when_Fp16Ops_l90_31 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_33 = (_zz_when_Fp16Ops_l90_32 ? _zz_when_Fp16Ops_l90_30[3 : 0] : _zz_when_Fp16Ops_l90_31);
  assign when_Fp16Ops_l90_5 = _zz_when_Fp16Ops_l90_33[3];
  always @(*) begin
    if(when_Fp16Ops_l90_5) begin
      _zz_r2_next_fp32_5 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_5) begin
        _zz_r2_next_fp32_5 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_5) begin
          _zz_r2_next_fp32_5 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_5) begin
            _zz_r2_next_fp32_5 = 3'b011;
          end else begin
            _zz_r2_next_fp32_5 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_5 = _zz_when_Fp16Ops_l90_33[2];
  assign when_Fp16Ops_l94_5 = _zz_when_Fp16Ops_l90_33[1];
  assign when_Fp16Ops_l96_5 = _zz_when_Fp16Ops_l90_33[0];
  assign _zz_r2_next_fp32_6 = (_zz_when_Fp16Ops_l90_32 ? _zz__zz_r2_next_fp32_6 : _zz__zz_r2_next_fp32_6_2);
  assign _zz_r2_next_fp32_7 = (_zz__zz_r2_next_fp32_7 + 5'h01);
  assign when_Fp16Ops_l243_3 = (_zz_r2_next_fp32_1 == 5'h1f);
  assign _zz_c2_one_m_frac_fp32 = {(! p1_frac_fp32[31]),p1_frac_fp32[30 : 0]};
  assign _zz_when_Fp16Ops_l284_2 = FP32_ONE[31];
  assign _zz_when_Fp16Ops_l284_3 = _zz_c2_one_m_frac_fp32[31];
  assign _zz_when_Fp16Ops_l323_3 = FP32_ONE[30 : 23];
  assign _zz_when_Fp16Ops_l323_4 = _zz_c2_one_m_frac_fp32[30 : 23];
  assign when_Fp16Ops_l295_1 = (FP32_ONE[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_1 = (_zz_c2_one_m_frac_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_1 = ((FP32_ONE[30 : 23] == 8'hff) && (FP32_ONE[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_1 = ((_zz_c2_one_m_frac_fp32[30 : 23] == 8'hff) && (_zz_c2_one_m_frac_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_1 = (((FP32_ONE[30 : 23] == 8'hff) && (FP32_ONE[22 : 0] != 23'h0)) || ((_zz_c2_one_m_frac_fp32[30 : 23] == 8'hff) && (_zz_c2_one_m_frac_fp32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_1) begin
      c2_one_m_frac_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_1) begin
        if(when_Fp16Ops_l284_1) begin
          c2_one_m_frac_fp32 = 32'h7fc00000;
        end else begin
          c2_one_m_frac_fp32 = FP32_ONE;
        end
      end else begin
        if(when_Fp16Ops_l289_1) begin
          c2_one_m_frac_fp32 = FP32_ONE;
        end else begin
          if(when_Fp16Ops_l291_1) begin
            c2_one_m_frac_fp32 = _zz_c2_one_m_frac_fp32;
          end else begin
            if(when_Fp16Ops_l293_1) begin
              c2_one_m_frac_fp32 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_1) begin
                c2_one_m_frac_fp32 = _zz_c2_one_m_frac_fp32;
              end else begin
                if(when_Fp16Ops_l297_1) begin
                  c2_one_m_frac_fp32 = FP32_ONE;
                end else begin
                  if(when_Fp16Ops_l342_1) begin
                    c2_one_m_frac_fp32 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_1) begin
                      c2_one_m_frac_fp32 = {{_zz_c2_one_m_frac_fp32_1,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_1) begin
                        c2_one_m_frac_fp32 = {_zz_c2_one_m_frac_fp32_1,31'h0};
                      end else begin
                        c2_one_m_frac_fp32 = {{_zz_c2_one_m_frac_fp32_1,_zz_c2_one_m_frac_fp32_5},_zz_c2_one_m_frac_fp32_4};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l284_1 = (_zz_when_Fp16Ops_l284_2 != _zz_when_Fp16Ops_l284_3);
  assign _zz_when_Fp16Ops_l334_3 = {1'b1,FP32_ONE[22 : 0]};
  assign _zz_when_Fp16Ops_l334_4 = {1'b1,_zz_c2_one_m_frac_fp32[22 : 0]};
  assign _zz_when_Fp16Ops_l334_5 = ((_zz_when_Fp16Ops_l323_3 < _zz_when_Fp16Ops_l323_4) || ((_zz_when_Fp16Ops_l323_4 == _zz_when_Fp16Ops_l323_3) && (_zz_when_Fp16Ops_l334_3 < _zz_when_Fp16Ops_l334_4)));
  assign _zz_c2_one_m_frac_fp32_1 = (_zz_when_Fp16Ops_l334_5 ? _zz_when_Fp16Ops_l284_3 : _zz_when_Fp16Ops_l284_2);
  assign _zz_c2_one_m_frac_fp32_2 = (_zz_when_Fp16Ops_l334_5 ? _zz_when_Fp16Ops_l323_4 : _zz_when_Fp16Ops_l323_3);
  assign _zz_when_Fp16Ops_l323_5 = (_zz_c2_one_m_frac_fp32_2 - (_zz_when_Fp16Ops_l334_5 ? _zz_when_Fp16Ops_l323_3 : _zz_when_Fp16Ops_l323_4));
  assign _zz_when_Fp16Ops_l342_3 = {(_zz_when_Fp16Ops_l334_5 ? _zz_when_Fp16Ops_l334_4 : _zz_when_Fp16Ops_l334_3),2'b00};
  assign when_Fp16Ops_l323_1 = (8'h1a <= _zz_when_Fp16Ops_l323_5);
  always @(*) begin
    if(when_Fp16Ops_l323_1) begin
      _zz_when_Fp16Ops_l342_4 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_4 = ({(_zz_when_Fp16Ops_l334_5 ? _zz_when_Fp16Ops_l334_3 : _zz_when_Fp16Ops_l334_4),2'b00} >>> _zz_when_Fp16Ops_l323_5);
    end
  end

  assign when_Fp16Ops_l334_1 = (_zz_c2_one_m_frac_fp32_1 != (_zz_when_Fp16Ops_l334_5 ? _zz_when_Fp16Ops_l284_2 : _zz_when_Fp16Ops_l284_3));
  always @(*) begin
    if(when_Fp16Ops_l334_1) begin
      _zz_when_Fp16Ops_l342_5 = (_zz__zz_when_Fp16Ops_l342_5 - _zz__zz_when_Fp16Ops_l342_5_1);
    end else begin
      _zz_when_Fp16Ops_l342_5 = (_zz__zz_when_Fp16Ops_l342_5_2 + _zz__zz_when_Fp16Ops_l342_5_3);
    end
  end

  assign when_Fp16Ops_l342_1 = (_zz_when_Fp16Ops_l342_5 == 27'h0);
  assign _zz_when_Fp16Ops_l372_11 = {21'd0, _zz_when_Fp16Ops_l342_5};
  assign _zz_when_Fp16Ops_l372_12 = _zz_when_Fp16Ops_l372_11[47 : 16];
  assign _zz_when_Fp16Ops_l372_13 = _zz_when_Fp16Ops_l372_12[31 : 16];
  assign _zz_when_Fp16Ops_l372_14 = (_zz_when_Fp16Ops_l372_13 == 16'h0);
  assign _zz_when_Fp16Ops_l90_34 = (_zz_when_Fp16Ops_l372_14 ? _zz_when_Fp16Ops_l372_12[15 : 0] : _zz_when_Fp16Ops_l372_13);
  assign _zz_when_Fp16Ops_l90_35 = _zz_when_Fp16Ops_l90_34[15 : 8];
  assign _zz_when_Fp16Ops_l90_36 = (_zz_when_Fp16Ops_l90_35 == 8'h0);
  assign _zz_when_Fp16Ops_l90_37 = (_zz_when_Fp16Ops_l90_36 ? _zz_when_Fp16Ops_l90_34[7 : 0] : _zz_when_Fp16Ops_l90_35);
  assign _zz_when_Fp16Ops_l90_38 = _zz_when_Fp16Ops_l90_37[7 : 4];
  assign _zz_when_Fp16Ops_l90_39 = (_zz_when_Fp16Ops_l90_38 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_40 = (_zz_when_Fp16Ops_l90_39 ? _zz_when_Fp16Ops_l90_37[3 : 0] : _zz_when_Fp16Ops_l90_38);
  assign when_Fp16Ops_l90_6 = _zz_when_Fp16Ops_l90_40[3];
  always @(*) begin
    if(when_Fp16Ops_l90_6) begin
      _zz_when_Fp16Ops_l372_15 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_6) begin
        _zz_when_Fp16Ops_l372_15 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_6) begin
          _zz_when_Fp16Ops_l372_15 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_6) begin
            _zz_when_Fp16Ops_l372_15 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_15 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_6 = _zz_when_Fp16Ops_l90_40[2];
  assign when_Fp16Ops_l94_6 = _zz_when_Fp16Ops_l90_40[1];
  assign when_Fp16Ops_l96_6 = _zz_when_Fp16Ops_l90_40[0];
  assign _zz_when_Fp16Ops_l372_16 = (_zz_when_Fp16Ops_l90_39 ? _zz__zz_when_Fp16Ops_l372_16 : _zz__zz_when_Fp16Ops_l372_16_2);
  assign _zz_when_Fp16Ops_l372_17 = (_zz_when_Fp16Ops_l90_36 ? _zz__zz_when_Fp16Ops_l372_17 : _zz__zz_when_Fp16Ops_l372_17_2);
  assign _zz_when_Fp16Ops_l90_41 = _zz_when_Fp16Ops_l372_11[15 : 0];
  assign _zz_when_Fp16Ops_l90_42 = _zz_when_Fp16Ops_l90_41[15 : 8];
  assign _zz_when_Fp16Ops_l372_18 = (_zz_when_Fp16Ops_l90_42 == 8'h0);
  assign _zz_when_Fp16Ops_l90_43 = (_zz_when_Fp16Ops_l372_18 ? _zz_when_Fp16Ops_l90_41[7 : 0] : _zz_when_Fp16Ops_l90_42);
  assign _zz_when_Fp16Ops_l90_44 = _zz_when_Fp16Ops_l90_43[7 : 4];
  assign _zz_when_Fp16Ops_l90_45 = (_zz_when_Fp16Ops_l90_44 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_46 = (_zz_when_Fp16Ops_l90_45 ? _zz_when_Fp16Ops_l90_43[3 : 0] : _zz_when_Fp16Ops_l90_44);
  assign when_Fp16Ops_l90_7 = _zz_when_Fp16Ops_l90_46[3];
  always @(*) begin
    if(when_Fp16Ops_l90_7) begin
      _zz_when_Fp16Ops_l372_19 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_7) begin
        _zz_when_Fp16Ops_l372_19 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_7) begin
          _zz_when_Fp16Ops_l372_19 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_7) begin
            _zz_when_Fp16Ops_l372_19 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_19 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_7 = _zz_when_Fp16Ops_l90_46[2];
  assign when_Fp16Ops_l94_7 = _zz_when_Fp16Ops_l90_46[1];
  assign when_Fp16Ops_l96_7 = _zz_when_Fp16Ops_l90_46[0];
  assign _zz_when_Fp16Ops_l372_20 = (_zz_when_Fp16Ops_l90_45 ? _zz__zz_when_Fp16Ops_l372_20 : _zz__zz_when_Fp16Ops_l372_20_2);
  assign _zz_when_Fp16Ops_l372_21 = (6'h2f - ((_zz_when_Fp16Ops_l372_12 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_21 : (_zz_when_Fp16Ops_l372_14 ? _zz__zz_when_Fp16Ops_l372_21_6 : _zz__zz_when_Fp16Ops_l372_21_8)));
  assign when_Fp16Ops_l372_1 = (6'h19 < _zz_when_Fp16Ops_l372_21);
  always @(*) begin
    if(when_Fp16Ops_l372_1) begin
      _zz_when_Fp16Ops_l389_2 = (_zz_when_Fp16Ops_l342_5 >>> _zz__zz_when_Fp16Ops_l389_2_1);
    end else begin
      if(when_Fp16Ops_l374_1) begin
        _zz_when_Fp16Ops_l389_2 = (_zz_when_Fp16Ops_l342_5 <<< _zz__zz_when_Fp16Ops_l389_2_3);
      end else begin
        _zz_when_Fp16Ops_l389_2 = _zz_when_Fp16Ops_l342_5;
      end
    end
  end

  assign when_Fp16Ops_l374_1 = (_zz_when_Fp16Ops_l372_21 < 6'h19);
  assign _zz_when_Fp16Ops_l389_3 = (_zz__zz_when_Fp16Ops_l389_3_1 + _zz__zz_when_Fp16Ops_l389_3_3);
  assign when_Fp16Ops_l389_1 = _zz_when_Fp16Ops_l389_3[23];
  assign _zz_c2_one_m_frac_fp32_3 = ($signed(_zz__zz_c2_one_m_frac_fp32_3) + $signed(_zz__zz_c2_one_m_frac_fp32_3_6));
  always @(*) begin
    if(when_Fp16Ops_l389_1) begin
      _zz_c2_one_m_frac_fp32_4 = 23'h0;
    end else begin
      _zz_c2_one_m_frac_fp32_4 = _zz_when_Fp16Ops_l389_3[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_1 = ($signed(10'h0ff) <= $signed(_zz_c2_one_m_frac_fp32_3));
  assign when_Fp16Ops_l397_1 = ($signed(_zz_c2_one_m_frac_fp32_3) <= $signed(10'h0));
  assign when_Fp16Ops_l283_1 = (when_Fp16Ops_l289_1 && when_Fp16Ops_l291_1);
  assign when_Fp16Ops_l293_1 = (when_Fp16Ops_l295_1 && when_Fp16Ops_l297_1);
  assign _zz_c2_term0_fp32 = (r2_base_fp32[31] ^ c2_one_m_frac_fp32[31]);
  assign when_Fp16Ops_l546_2 = (((r2_base_fp32[30 : 23] == 8'hff) && (r2_base_fp32[22 : 0] != 23'h0)) || ((c2_one_m_frac_fp32[30 : 23] == 8'hff) && (c2_one_m_frac_fp32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_2) begin
      c2_term0_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_2) begin
        c2_term0_fp32 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_2) begin
          c2_term0_fp32 = {{_zz_c2_term0_fp32,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_2) begin
            c2_term0_fp32 = {_zz_c2_term0_fp32,31'h0};
          end else begin
            if(when_Fp16Ops_l584_2) begin
              c2_term0_fp32 = {{_zz_c2_term0_fp32,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_2) begin
                c2_term0_fp32 = {_zz_c2_term0_fp32,31'h0};
              end else begin
                c2_term0_fp32 = {{_zz_c2_term0_fp32,_zz_c2_term0_fp32_3},_zz_c2_term0_fp32_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_2 = ({1'b1,r2_base_fp32[22 : 0]} * {1'b1,c2_one_m_frac_fp32[22 : 0]});
  assign when_Fp16Ops_l568_2 = _zz_when_Fp16Ops_l568_2[47];
  always @(*) begin
    if(when_Fp16Ops_l568_2) begin
      _zz_when_Fp16Ops_l581_6 = _zz_when_Fp16Ops_l568_2[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_6 = _zz_when_Fp16Ops_l568_2[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_2) begin
      _zz_when_Fp16Ops_l581_7 = _zz_when_Fp16Ops_l568_2[23];
    end else begin
      _zz_when_Fp16Ops_l581_7 = _zz_when_Fp16Ops_l568_2[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_8 = (_zz__zz_when_Fp16Ops_l581_8 + _zz__zz_when_Fp16Ops_l581_8_1);
  assign when_Fp16Ops_l581_2 = _zz_when_Fp16Ops_l581_8[23];
  assign _zz_c2_term0_fp32_1 = ($signed(_zz__zz_c2_term0_fp32_1) + $signed(_zz__zz_c2_term0_fp32_1_12));
  always @(*) begin
    if(when_Fp16Ops_l581_2) begin
      _zz_c2_term0_fp32_2 = 23'h0;
    end else begin
      _zz_c2_term0_fp32_2 = _zz_when_Fp16Ops_l581_8[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_2 = ($signed(10'h0ff) <= $signed(_zz_c2_term0_fp32_1));
  assign when_Fp16Ops_l586_2 = ($signed(_zz_c2_term0_fp32_1) <= $signed(10'h0));
  assign when_Fp16Ops_l548_2 = ((((r2_base_fp32[30 : 23] == 8'hff) && (r2_base_fp32[22 : 0] == 23'h0)) && (c2_one_m_frac_fp32[30 : 0] == 31'h0)) || ((r2_base_fp32[30 : 0] == 31'h0) && ((c2_one_m_frac_fp32[30 : 23] == 8'hff) && (c2_one_m_frac_fp32[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_2 = (((r2_base_fp32[30 : 23] == 8'hff) && (r2_base_fp32[22 : 0] == 23'h0)) || ((c2_one_m_frac_fp32[30 : 23] == 8'hff) && (c2_one_m_frac_fp32[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_2 = ((r2_base_fp32[30 : 0] == 31'h0) || (c2_one_m_frac_fp32[30 : 0] == 31'h0));
  assign _zz_c2_term1_fp32 = (r2_next_fp32[31] ^ p1_frac_fp32[31]);
  assign when_Fp16Ops_l546_3 = (((r2_next_fp32[30 : 23] == 8'hff) && (r2_next_fp32[22 : 0] != 23'h0)) || ((p1_frac_fp32[30 : 23] == 8'hff) && (p1_frac_fp32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l546_3) begin
      c2_term1_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l548_3) begin
        c2_term1_fp32 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l550_3) begin
          c2_term1_fp32 = {{_zz_c2_term1_fp32,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l552_3) begin
            c2_term1_fp32 = {_zz_c2_term1_fp32,31'h0};
          end else begin
            if(when_Fp16Ops_l584_3) begin
              c2_term1_fp32 = {{_zz_c2_term1_fp32,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l586_3) begin
                c2_term1_fp32 = {_zz_c2_term1_fp32,31'h0};
              end else begin
                c2_term1_fp32 = {{_zz_c2_term1_fp32,_zz_c2_term1_fp32_3},_zz_c2_term1_fp32_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l568_3 = ({1'b1,r2_next_fp32[22 : 0]} * {1'b1,p1_frac_fp32[22 : 0]});
  assign when_Fp16Ops_l568_3 = _zz_when_Fp16Ops_l568_3[47];
  always @(*) begin
    if(when_Fp16Ops_l568_3) begin
      _zz_when_Fp16Ops_l581_9 = _zz_when_Fp16Ops_l568_3[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l581_9 = _zz_when_Fp16Ops_l568_3[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l568_3) begin
      _zz_when_Fp16Ops_l581_10 = _zz_when_Fp16Ops_l568_3[23];
    end else begin
      _zz_when_Fp16Ops_l581_10 = _zz_when_Fp16Ops_l568_3[22];
    end
  end

  assign _zz_when_Fp16Ops_l581_11 = (_zz__zz_when_Fp16Ops_l581_11 + _zz__zz_when_Fp16Ops_l581_11_1);
  assign when_Fp16Ops_l581_3 = _zz_when_Fp16Ops_l581_11[23];
  assign _zz_c2_term1_fp32_1 = ($signed(_zz__zz_c2_term1_fp32_1) + $signed(_zz__zz_c2_term1_fp32_1_12));
  always @(*) begin
    if(when_Fp16Ops_l581_3) begin
      _zz_c2_term1_fp32_2 = 23'h0;
    end else begin
      _zz_c2_term1_fp32_2 = _zz_when_Fp16Ops_l581_11[22 : 0];
    end
  end

  assign when_Fp16Ops_l584_3 = ($signed(10'h0ff) <= $signed(_zz_c2_term1_fp32_1));
  assign when_Fp16Ops_l586_3 = ($signed(_zz_c2_term1_fp32_1) <= $signed(10'h0));
  assign when_Fp16Ops_l548_3 = ((((r2_next_fp32[30 : 23] == 8'hff) && (r2_next_fp32[22 : 0] == 23'h0)) && (p1_frac_fp32[30 : 0] == 31'h0)) || ((r2_next_fp32[30 : 0] == 31'h0) && ((p1_frac_fp32[30 : 23] == 8'hff) && (p1_frac_fp32[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l550_3 = (((r2_next_fp32[30 : 23] == 8'hff) && (r2_next_fp32[22 : 0] == 23'h0)) || ((p1_frac_fp32[30 : 23] == 8'hff) && (p1_frac_fp32[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l552_3 = ((r2_next_fp32[30 : 0] == 31'h0) || (p1_frac_fp32[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l284_4 = c2_term0_fp32[31];
  assign _zz_when_Fp16Ops_l284_5 = c2_term1_fp32[31];
  assign _zz_when_Fp16Ops_l323_6 = c2_term0_fp32[30 : 23];
  assign _zz_when_Fp16Ops_l323_7 = c2_term1_fp32[30 : 23];
  assign when_Fp16Ops_l295_2 = (c2_term0_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l297_2 = (c2_term1_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l289_2 = ((c2_term0_fp32[30 : 23] == 8'hff) && (c2_term0_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l291_2 = ((c2_term1_fp32[30 : 23] == 8'hff) && (c2_term1_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l280_2 = (((c2_term0_fp32[30 : 23] == 8'hff) && (c2_term0_fp32[22 : 0] != 23'h0)) || ((c2_term1_fp32[30 : 23] == 8'hff) && (c2_term1_fp32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l280_2) begin
      c2_interp_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l283_2) begin
        if(when_Fp16Ops_l284_2) begin
          c2_interp_fp32 = 32'h7fc00000;
        end else begin
          c2_interp_fp32 = c2_term0_fp32;
        end
      end else begin
        if(when_Fp16Ops_l289_2) begin
          c2_interp_fp32 = c2_term0_fp32;
        end else begin
          if(when_Fp16Ops_l291_2) begin
            c2_interp_fp32 = c2_term1_fp32;
          end else begin
            if(when_Fp16Ops_l293_2) begin
              c2_interp_fp32 = 32'h0;
            end else begin
              if(when_Fp16Ops_l295_2) begin
                c2_interp_fp32 = c2_term1_fp32;
              end else begin
                if(when_Fp16Ops_l297_2) begin
                  c2_interp_fp32 = c2_term0_fp32;
                end else begin
                  if(when_Fp16Ops_l342_2) begin
                    c2_interp_fp32 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l395_2) begin
                      c2_interp_fp32 = {{_zz_c2_interp_fp32,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l397_2) begin
                        c2_interp_fp32 = {_zz_c2_interp_fp32,31'h0};
                      end else begin
                        c2_interp_fp32 = {{_zz_c2_interp_fp32,_zz_c2_interp_fp32_4},_zz_c2_interp_fp32_3};
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l284_2 = (_zz_when_Fp16Ops_l284_4 != _zz_when_Fp16Ops_l284_5);
  assign _zz_when_Fp16Ops_l334_6 = {1'b1,c2_term0_fp32[22 : 0]};
  assign _zz_when_Fp16Ops_l334_7 = {1'b1,c2_term1_fp32[22 : 0]};
  assign _zz_when_Fp16Ops_l334_8 = ((_zz_when_Fp16Ops_l323_6 < _zz_when_Fp16Ops_l323_7) || ((_zz_when_Fp16Ops_l323_7 == _zz_when_Fp16Ops_l323_6) && (_zz_when_Fp16Ops_l334_6 < _zz_when_Fp16Ops_l334_7)));
  assign _zz_c2_interp_fp32 = (_zz_when_Fp16Ops_l334_8 ? _zz_when_Fp16Ops_l284_5 : _zz_when_Fp16Ops_l284_4);
  assign _zz_c2_interp_fp32_1 = (_zz_when_Fp16Ops_l334_8 ? _zz_when_Fp16Ops_l323_7 : _zz_when_Fp16Ops_l323_6);
  assign _zz_when_Fp16Ops_l323_8 = (_zz_c2_interp_fp32_1 - (_zz_when_Fp16Ops_l334_8 ? _zz_when_Fp16Ops_l323_6 : _zz_when_Fp16Ops_l323_7));
  assign _zz_when_Fp16Ops_l342_6 = {(_zz_when_Fp16Ops_l334_8 ? _zz_when_Fp16Ops_l334_7 : _zz_when_Fp16Ops_l334_6),2'b00};
  assign when_Fp16Ops_l323_2 = (8'h1a <= _zz_when_Fp16Ops_l323_8);
  always @(*) begin
    if(when_Fp16Ops_l323_2) begin
      _zz_when_Fp16Ops_l342_7 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l342_7 = ({(_zz_when_Fp16Ops_l334_8 ? _zz_when_Fp16Ops_l334_6 : _zz_when_Fp16Ops_l334_7),2'b00} >>> _zz_when_Fp16Ops_l323_8);
    end
  end

  assign when_Fp16Ops_l334_2 = (_zz_c2_interp_fp32 != (_zz_when_Fp16Ops_l334_8 ? _zz_when_Fp16Ops_l284_4 : _zz_when_Fp16Ops_l284_5));
  always @(*) begin
    if(when_Fp16Ops_l334_2) begin
      _zz_when_Fp16Ops_l342_8 = (_zz__zz_when_Fp16Ops_l342_8 - _zz__zz_when_Fp16Ops_l342_8_1);
    end else begin
      _zz_when_Fp16Ops_l342_8 = (_zz__zz_when_Fp16Ops_l342_8_2 + _zz__zz_when_Fp16Ops_l342_8_3);
    end
  end

  assign when_Fp16Ops_l342_2 = (_zz_when_Fp16Ops_l342_8 == 27'h0);
  assign _zz_when_Fp16Ops_l372_22 = {21'd0, _zz_when_Fp16Ops_l342_8};
  assign _zz_when_Fp16Ops_l372_23 = _zz_when_Fp16Ops_l372_22[47 : 16];
  assign _zz_when_Fp16Ops_l372_24 = _zz_when_Fp16Ops_l372_23[31 : 16];
  assign _zz_when_Fp16Ops_l372_25 = (_zz_when_Fp16Ops_l372_24 == 16'h0);
  assign _zz_when_Fp16Ops_l90_47 = (_zz_when_Fp16Ops_l372_25 ? _zz_when_Fp16Ops_l372_23[15 : 0] : _zz_when_Fp16Ops_l372_24);
  assign _zz_when_Fp16Ops_l90_48 = _zz_when_Fp16Ops_l90_47[15 : 8];
  assign _zz_when_Fp16Ops_l90_49 = (_zz_when_Fp16Ops_l90_48 == 8'h0);
  assign _zz_when_Fp16Ops_l90_50 = (_zz_when_Fp16Ops_l90_49 ? _zz_when_Fp16Ops_l90_47[7 : 0] : _zz_when_Fp16Ops_l90_48);
  assign _zz_when_Fp16Ops_l90_51 = _zz_when_Fp16Ops_l90_50[7 : 4];
  assign _zz_when_Fp16Ops_l90_52 = (_zz_when_Fp16Ops_l90_51 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_53 = (_zz_when_Fp16Ops_l90_52 ? _zz_when_Fp16Ops_l90_50[3 : 0] : _zz_when_Fp16Ops_l90_51);
  assign when_Fp16Ops_l90_8 = _zz_when_Fp16Ops_l90_53[3];
  always @(*) begin
    if(when_Fp16Ops_l90_8) begin
      _zz_when_Fp16Ops_l372_26 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_8) begin
        _zz_when_Fp16Ops_l372_26 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_8) begin
          _zz_when_Fp16Ops_l372_26 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_8) begin
            _zz_when_Fp16Ops_l372_26 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_26 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_8 = _zz_when_Fp16Ops_l90_53[2];
  assign when_Fp16Ops_l94_8 = _zz_when_Fp16Ops_l90_53[1];
  assign when_Fp16Ops_l96_8 = _zz_when_Fp16Ops_l90_53[0];
  assign _zz_when_Fp16Ops_l372_27 = (_zz_when_Fp16Ops_l90_52 ? _zz__zz_when_Fp16Ops_l372_27 : _zz__zz_when_Fp16Ops_l372_27_2);
  assign _zz_when_Fp16Ops_l372_28 = (_zz_when_Fp16Ops_l90_49 ? _zz__zz_when_Fp16Ops_l372_28 : _zz__zz_when_Fp16Ops_l372_28_2);
  assign _zz_when_Fp16Ops_l90_54 = _zz_when_Fp16Ops_l372_22[15 : 0];
  assign _zz_when_Fp16Ops_l90_55 = _zz_when_Fp16Ops_l90_54[15 : 8];
  assign _zz_when_Fp16Ops_l372_29 = (_zz_when_Fp16Ops_l90_55 == 8'h0);
  assign _zz_when_Fp16Ops_l90_56 = (_zz_when_Fp16Ops_l372_29 ? _zz_when_Fp16Ops_l90_54[7 : 0] : _zz_when_Fp16Ops_l90_55);
  assign _zz_when_Fp16Ops_l90_57 = _zz_when_Fp16Ops_l90_56[7 : 4];
  assign _zz_when_Fp16Ops_l90_58 = (_zz_when_Fp16Ops_l90_57 == 4'b0000);
  assign _zz_when_Fp16Ops_l90_59 = (_zz_when_Fp16Ops_l90_58 ? _zz_when_Fp16Ops_l90_56[3 : 0] : _zz_when_Fp16Ops_l90_57);
  assign when_Fp16Ops_l90_9 = _zz_when_Fp16Ops_l90_59[3];
  always @(*) begin
    if(when_Fp16Ops_l90_9) begin
      _zz_when_Fp16Ops_l372_30 = 3'b000;
    end else begin
      if(when_Fp16Ops_l92_9) begin
        _zz_when_Fp16Ops_l372_30 = 3'b001;
      end else begin
        if(when_Fp16Ops_l94_9) begin
          _zz_when_Fp16Ops_l372_30 = 3'b010;
        end else begin
          if(when_Fp16Ops_l96_9) begin
            _zz_when_Fp16Ops_l372_30 = 3'b011;
          end else begin
            _zz_when_Fp16Ops_l372_30 = 3'b100;
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l92_9 = _zz_when_Fp16Ops_l90_59[2];
  assign when_Fp16Ops_l94_9 = _zz_when_Fp16Ops_l90_59[1];
  assign when_Fp16Ops_l96_9 = _zz_when_Fp16Ops_l90_59[0];
  assign _zz_when_Fp16Ops_l372_31 = (_zz_when_Fp16Ops_l90_58 ? _zz__zz_when_Fp16Ops_l372_31 : _zz__zz_when_Fp16Ops_l372_31_2);
  assign _zz_when_Fp16Ops_l372_32 = (6'h2f - ((_zz_when_Fp16Ops_l372_23 == 32'h0) ? _zz__zz_when_Fp16Ops_l372_32 : (_zz_when_Fp16Ops_l372_25 ? _zz__zz_when_Fp16Ops_l372_32_6 : _zz__zz_when_Fp16Ops_l372_32_8)));
  assign when_Fp16Ops_l372_2 = (6'h19 < _zz_when_Fp16Ops_l372_32);
  always @(*) begin
    if(when_Fp16Ops_l372_2) begin
      _zz_when_Fp16Ops_l389_4 = (_zz_when_Fp16Ops_l342_8 >>> _zz__zz_when_Fp16Ops_l389_4);
    end else begin
      if(when_Fp16Ops_l374_2) begin
        _zz_when_Fp16Ops_l389_4 = (_zz_when_Fp16Ops_l342_8 <<< _zz__zz_when_Fp16Ops_l389_4_2);
      end else begin
        _zz_when_Fp16Ops_l389_4 = _zz_when_Fp16Ops_l342_8;
      end
    end
  end

  assign when_Fp16Ops_l374_2 = (_zz_when_Fp16Ops_l372_32 < 6'h19);
  assign _zz_when_Fp16Ops_l389_5 = (_zz__zz_when_Fp16Ops_l389_5 + _zz__zz_when_Fp16Ops_l389_5_2);
  assign when_Fp16Ops_l389_2 = _zz_when_Fp16Ops_l389_5[23];
  assign _zz_c2_interp_fp32_2 = ($signed(_zz__zz_c2_interp_fp32_2) + $signed(_zz__zz_c2_interp_fp32_2_6));
  always @(*) begin
    if(when_Fp16Ops_l389_2) begin
      _zz_c2_interp_fp32_3 = 23'h0;
    end else begin
      _zz_c2_interp_fp32_3 = _zz_when_Fp16Ops_l389_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l395_2 = ($signed(10'h0ff) <= $signed(_zz_c2_interp_fp32_2));
  assign when_Fp16Ops_l397_2 = ($signed(_zz_c2_interp_fp32_2) <= $signed(10'h0));
  assign when_Fp16Ops_l283_2 = (when_Fp16Ops_l289_2 && when_Fp16Ops_l291_2);
  assign when_Fp16Ops_l293_2 = (when_Fp16Ops_l295_2 && when_Fp16Ops_l297_2);
  assign c2_out_fp32 = (p1_clamped ? r2_base_fp32 : c2_interp_fp32);
  assign io_exec_done = p1_valid;
  assign _zz_io_exec_out_1 = c2_out_fp32[31];
  assign _zz_io_exec_out_2 = {1'b1,c2_out_fp32[22 : 0]};
  assign _zz_when_Fp16Ops_l473_1 = ($signed(_zz__zz_when_Fp16Ops_l473_1_1) - $signed(10'h070));
  assign when_Fp16Ops_l473_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l473_1));
  assign when_Fp16Ops_l461_1 = (($signed(10'h001) <= $signed(_zz_when_Fp16Ops_l473_1)) && ($signed(_zz_when_Fp16Ops_l473_1) < $signed(10'h01f)));
  assign when_Fp16Ops_l467_1 = (($signed(_zz_when_Fp16Ops_l473_1) <= $signed(10'h0)) && ($signed(10'h3f2) <= $signed(_zz_when_Fp16Ops_l473_1)));
  assign _zz_io_exec_out_3 = {8'h0,_zz_io_exec_out_2};
  assign _zz_io_exec_out_4 = (_zz__zz_io_exec_out_4 - 5'h02);
  assign _zz_io_exec_out_5 = (_zz_io_exec_out_3 >>> _zz_io_exec_out_4);
  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_io_exec_out_6 = _zz_io_exec_out_2[22 : 13];
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_io_exec_out_6 = _zz_io_exec_out_5[11 : 2];
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_io_exec_out_6 = 10'h0;
        end else begin
          _zz_io_exec_out_6 = 10'h0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_io_exec_out_7 = _zz_io_exec_out_2[12];
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_io_exec_out_7 = _zz_io_exec_out_5[1];
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_io_exec_out_7 = 1'b0;
        end else begin
          _zz_io_exec_out_7 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_io_exec_out_8 = _zz_io_exec_out_2[11];
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_io_exec_out_8 = _zz_io_exec_out_5[0];
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_io_exec_out_8 = 1'b0;
        end else begin
          _zz_io_exec_out_8 = 1'b0;
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_io_exec_out_9 = (|_zz_io_exec_out_2[10 : 0]);
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_io_exec_out_9 = (|(_zz_io_exec_out_3 & _zz__zz_io_exec_out_9[31 : 0]));
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_io_exec_out_9 = 1'b0;
        end else begin
          _zz_io_exec_out_9 = (|_zz_io_exec_out_2);
        end
      end
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l461_1) begin
      _zz_when_Fp16Ops_l499 = _zz_when_Fp16Ops_l473_1;
    end else begin
      if(when_Fp16Ops_l467_1) begin
        _zz_when_Fp16Ops_l499 = 10'h0;
      end else begin
        if(when_Fp16Ops_l473_1) begin
          _zz_when_Fp16Ops_l499 = 10'h01f;
        end else begin
          _zz_when_Fp16Ops_l499 = 10'h0;
        end
      end
    end
  end

  assign _zz_io_exec_out_10 = (_zz__zz_io_exec_out_10 + _zz__zz_io_exec_out_10_1);
  assign _zz_when_Fp16Ops_l499_1 = _zz_io_exec_out_10[10];
  assign _zz_when_Fp16Ops_l499_2 = ($signed(_zz_when_Fp16Ops_l499) + $signed(_zz__zz_when_Fp16Ops_l499_2));
  assign _zz_io_exec_out_11 = (_zz_when_Fp16Ops_l499_1 ? 10'h0 : _zz_io_exec_out_10[9 : 0]);
  assign when_Fp16Ops_l496_1 = ((c2_out_fp32[30 : 23] == 8'hff) && (c2_out_fp32[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l496_1) begin
      _zz_io_exec_out = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l497_1) begin
        _zz_io_exec_out = {{_zz_io_exec_out_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l498_1) begin
          _zz_io_exec_out = {_zz_io_exec_out_1,15'h0};
        end else begin
          if(when_Fp16Ops_l499_1) begin
            _zz_io_exec_out = {{_zz_io_exec_out_1,5'h1f},10'h0};
          end else begin
            if(when_Fp16Ops_l500_1) begin
              _zz_io_exec_out = {{_zz_io_exec_out_1,5'h0},_zz_io_exec_out_11};
            end else begin
              if(when_Fp16Ops_l501_1) begin
                _zz_io_exec_out = {{_zz_io_exec_out_1,_zz__zz_io_exec_out},_zz_io_exec_out_11};
              end else begin
                _zz_io_exec_out = {_zz_io_exec_out_1,15'h0};
              end
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l497_1 = ((c2_out_fp32[30 : 23] == 8'hff) && (c2_out_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l498_1 = (c2_out_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l499_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l499_2));
  assign when_Fp16Ops_l500_1 = ($signed(_zz_when_Fp16Ops_l499_2) == $signed(10'h0));
  assign when_Fp16Ops_l501_1 = ($signed(10'h0) < $signed(_zz_when_Fp16Ops_l499_2));
  assign io_exec_out = _zz_io_exec_out;
  assign io_exec_out_fp32 = c2_out_fp32;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      reg_rmin <= 32'hc1000000;
      reg_rmax <= 32'h41000000;
      reg_rinv <= 32'h3d800000;
      p0_valid <= 1'b0;
      p0_norm <= 32'h0;
      p0_above <= 1'b0;
      p0_clamped <= 1'b0;
      p0_output_fp32 <= 1'b0;
      p1_valid <= 1'b0;
      p1_frac_fp <= 16'h0;
      p1_frac_fp32 <= 32'h0;
      p1_clamped <= 1'b0;
      p1_output_fp32 <= 1'b0;
    end else begin
      if(when_LutUnit_l70) begin
        reg_rmin <= io_range_min;
        reg_rmax <= io_range_max;
        reg_rinv <= io_range_inv;
      end
      p0_valid <= io_exec_en;
      if(io_exec_en) begin
        p0_norm <= c0_norm;
        p0_above <= c0_above;
        p0_clamped <= (c0_below || c0_above);
        p0_output_fp32 <= io_output_fp32;
      end
      p1_valid <= p0_valid;
      p1_frac_fp <= c1_frac_fp;
      p1_frac_fp32 <= _zz_p1_frac_fp32;
      p1_clamped <= p0_clamped;
      p1_output_fp32 <= p0_output_fp32;
    end
  end


endmodule
