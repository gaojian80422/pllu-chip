// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : LutUnit
// Git hash  : cd22535bf768266af2545b660eb5458f2bbb8f37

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
  wire       [7:0]    _zz__zz_c0_in_fp32_1;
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
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_2;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_2_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_2_2;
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
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_5;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_5_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_5_2;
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
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_1_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_1_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_1_3;
  wire       [9:0]    _zz__zz_c1_mapped_1;
  wire       [9:0]    _zz__zz_c1_mapped_1_1;
  wire       [9:0]    _zz__zz_c1_mapped_1_2;
  wire       [9:0]    _zz__zz_c1_mapped_1_3;
  wire       [9:0]    _zz__zz_c1_mapped_1_4;
  wire       [0:0]    _zz__zz_c1_mapped_1_5;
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
  wire       [7:0]    _zz__zz_p1_frac_fp32_1;
  wire       [7:0]    _zz__zz_r2_base_fp32_1;
  wire       [7:0]    _zz__zz_r2_next_fp32_1;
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
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_8;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_8_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_8_2;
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
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_11;
  wire       [23:0]   _zz__zz_when_Fp16Ops_l776_11_1;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l776_11_2;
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
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l682_3_1;
  wire       [10:0]   _zz__zz_when_Fp16Ops_l682_3_2;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l682_3_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_1;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_2;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_3;
  wire       [9:0]    _zz__zz_when_Fp16Ops_l688_4;
  wire       [0:0]    _zz__zz_when_Fp16Ops_l688_5;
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
  wire       [15:0]   _zz_c0_in_fp32;
  wire       [31:0]   c0_in_fp32;
  wire       [4:0]    _zz_when_Fp16Ops_l473;
  reg        [7:0]    _zz_c0_in_fp32_1;
  wire                when_Fp16Ops_l473;
  wire                when_Fp16Ops_l475;
  wire       [31:0]   _zz_c0_diff;
  reg        [31:0]   c0_diff;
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
  wire                _zz_c0_diff_1;
  wire       [7:0]    _zz_c0_diff_2;
  wire       [7:0]    _zz_when_Fp16Ops_l560_2;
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
  wire       [9:0]    _zz_c0_diff_3;
  reg        [22:0]   _zz_c0_diff_4;
  wire                when_Fp16Ops_l632;
  wire                when_Fp16Ops_l634;
  wire                when_Fp16Ops_l520;
  wire                when_Fp16Ops_l530;
  wire                _zz_when_Fp16Ops_l720;
  wire                _zz_when_Fp16Ops_l720_1;
  wire       [30:0]   _zz_c0_below;
  wire       [30:0]   _zz_c0_below_1;
  wire                _zz_c0_below_2;
  wire                _zz_c0_below_3;
  reg                 c0_below;
  wire                when_Fp16Ops_l716;
  wire                when_Fp16Ops_l718;
  wire                when_Fp16Ops_l720;
  wire                when_Fp16Ops_l723;
  wire                when_Fp16Ops_l725;
  wire                _zz_when_Fp16Ops_l720_2;
  wire                _zz_when_Fp16Ops_l720_3;
  wire       [30:0]   _zz_c0_above;
  wire       [30:0]   _zz_c0_above_1;
  wire                _zz_c0_above_2;
  wire                _zz_c0_above_3;
  reg                 c0_above;
  wire                when_Fp16Ops_l716_1;
  wire                when_Fp16Ops_l718_1;
  wire                when_Fp16Ops_l720_1;
  wire                when_Fp16Ops_l723_1;
  wire                when_Fp16Ops_l725_1;
  reg        [31:0]   c0_norm_raw;
  wire                _zz_c0_norm_raw;
  wire                when_Fp16Ops_l741;
  wire       [47:0]   _zz_when_Fp16Ops_l763;
  wire                when_Fp16Ops_l763;
  reg        [22:0]   _zz_when_Fp16Ops_l776;
  reg                 _zz_when_Fp16Ops_l776_1;
  wire       [23:0]   _zz_when_Fp16Ops_l776_2;
  wire                when_Fp16Ops_l776;
  wire       [9:0]    _zz_c0_norm_raw_1;
  reg        [22:0]   _zz_c0_norm_raw_2;
  wire                when_Fp16Ops_l779;
  wire                when_Fp16Ops_l781;
  wire                when_Fp16Ops_l743;
  wire                when_Fp16Ops_l745;
  wire                when_Fp16Ops_l747;
  reg        [31:0]   c0_norm;
  reg                 p0_valid;
  reg        [31:0]   p0_norm;
  reg                 p0_above;
  reg                 p0_clamped;
  reg                 p0_output_fp32;
  reg        [31:0]   c1_mapped_fp32;
  wire                _zz_c1_mapped_fp32;
  wire                when_Fp16Ops_l741_1;
  wire       [47:0]   _zz_when_Fp16Ops_l763_1;
  wire                when_Fp16Ops_l763_1;
  reg        [22:0]   _zz_when_Fp16Ops_l776_3;
  reg                 _zz_when_Fp16Ops_l776_4;
  wire       [23:0]   _zz_when_Fp16Ops_l776_5;
  wire                when_Fp16Ops_l776_1;
  wire       [9:0]    _zz_c1_mapped_fp32_1;
  reg        [22:0]   _zz_c1_mapped_fp32_2;
  wire                when_Fp16Ops_l779_1;
  wire                when_Fp16Ops_l781_1;
  wire                when_Fp16Ops_l743_1;
  wire                when_Fp16Ops_l745_1;
  wire                when_Fp16Ops_l747_1;
  reg        [15:0]   c1_mapped;
  wire                _zz_c1_mapped;
  wire       [7:0]    _zz_when_Fp16Ops_l665;
  wire       [22:0]   _zz_when_Fp16Ops_l682;
  wire                when_Fp16Ops_l659;
  wire       [10:0]   _zz_when_Fp16Ops_l682_1;
  wire                when_Fp16Ops_l682;
  wire       [9:0]    _zz_c1_mapped_1;
  reg        [9:0]    _zz_c1_mapped_2;
  wire                when_Fp16Ops_l688;
  wire                when_Fp16Ops_l691;
  wire                when_Fp16Ops_l661;
  wire                when_Fp16Ops_l663;
  wire                when_Fp16Ops_l665;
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
  wire       [15:0]   _zz_p1_frac_fp32;
  wire       [4:0]    _zz_when_Fp16Ops_l473_1;
  reg        [7:0]    _zz_p1_frac_fp32_1;
  wire                when_Fp16Ops_l473_1;
  wire                when_Fp16Ops_l475_1;
  wire       [15:0]   _zz_r2_base_fp32;
  wire       [31:0]   r2_base_fp32;
  wire       [4:0]    _zz_when_Fp16Ops_l473_2;
  reg        [7:0]    _zz_r2_base_fp32_1;
  wire                when_Fp16Ops_l473_2;
  wire                when_Fp16Ops_l475_2;
  wire       [15:0]   _zz_r2_next_fp32;
  wire       [31:0]   r2_next_fp32;
  wire       [4:0]    _zz_when_Fp16Ops_l473_3;
  reg        [7:0]    _zz_r2_next_fp32_1;
  wire                when_Fp16Ops_l473_3;
  wire                when_Fp16Ops_l475_3;
  wire       [31:0]   _zz_c2_one_m_frac_fp32;
  reg        [31:0]   c2_one_m_frac_fp32;
  wire                _zz_when_Fp16Ops_l521_2;
  wire                _zz_when_Fp16Ops_l521_3;
  wire       [7:0]    _zz_when_Fp16Ops_l560_3;
  wire       [7:0]    _zz_when_Fp16Ops_l560_4;
  wire                when_Fp16Ops_l532_1;
  wire                when_Fp16Ops_l534_1;
  wire                when_Fp16Ops_l526_1;
  wire                when_Fp16Ops_l528_1;
  wire                when_Fp16Ops_l517_1;
  wire                when_Fp16Ops_l521_1;
  wire       [23:0]   _zz_when_Fp16Ops_l571_3;
  wire       [23:0]   _zz_when_Fp16Ops_l571_4;
  wire                _zz_when_Fp16Ops_l571_5;
  wire                _zz_c2_one_m_frac_fp32_1;
  wire       [7:0]    _zz_c2_one_m_frac_fp32_2;
  wire       [7:0]    _zz_when_Fp16Ops_l560_5;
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
  wire       [9:0]    _zz_c2_one_m_frac_fp32_3;
  reg        [22:0]   _zz_c2_one_m_frac_fp32_4;
  wire                when_Fp16Ops_l632_1;
  wire                when_Fp16Ops_l634_1;
  wire                when_Fp16Ops_l520_1;
  wire                when_Fp16Ops_l530_1;
  reg        [31:0]   c2_term0_fp32;
  wire                _zz_c2_term0_fp32;
  wire                when_Fp16Ops_l741_2;
  wire       [47:0]   _zz_when_Fp16Ops_l763_2;
  wire                when_Fp16Ops_l763_2;
  reg        [22:0]   _zz_when_Fp16Ops_l776_6;
  reg                 _zz_when_Fp16Ops_l776_7;
  wire       [23:0]   _zz_when_Fp16Ops_l776_8;
  wire                when_Fp16Ops_l776_2;
  wire       [9:0]    _zz_c2_term0_fp32_1;
  reg        [22:0]   _zz_c2_term0_fp32_2;
  wire                when_Fp16Ops_l779_2;
  wire                when_Fp16Ops_l781_2;
  wire                when_Fp16Ops_l743_2;
  wire                when_Fp16Ops_l745_2;
  wire                when_Fp16Ops_l747_2;
  reg        [31:0]   c2_term1_fp32;
  wire                _zz_c2_term1_fp32;
  wire                when_Fp16Ops_l741_3;
  wire       [47:0]   _zz_when_Fp16Ops_l763_3;
  wire                when_Fp16Ops_l763_3;
  reg        [22:0]   _zz_when_Fp16Ops_l776_9;
  reg                 _zz_when_Fp16Ops_l776_10;
  wire       [23:0]   _zz_when_Fp16Ops_l776_11;
  wire                when_Fp16Ops_l776_3;
  wire       [9:0]    _zz_c2_term1_fp32_1;
  reg        [22:0]   _zz_c2_term1_fp32_2;
  wire                when_Fp16Ops_l779_3;
  wire                when_Fp16Ops_l781_3;
  wire                when_Fp16Ops_l743_3;
  wire                when_Fp16Ops_l745_3;
  wire                when_Fp16Ops_l747_3;
  reg        [31:0]   c2_interp_fp32;
  wire                _zz_when_Fp16Ops_l521_4;
  wire                _zz_when_Fp16Ops_l521_5;
  wire       [7:0]    _zz_when_Fp16Ops_l560_6;
  wire       [7:0]    _zz_when_Fp16Ops_l560_7;
  wire                when_Fp16Ops_l532_2;
  wire                when_Fp16Ops_l534_2;
  wire                when_Fp16Ops_l526_2;
  wire                when_Fp16Ops_l528_2;
  wire                when_Fp16Ops_l517_2;
  wire                when_Fp16Ops_l521_2;
  wire       [23:0]   _zz_when_Fp16Ops_l571_6;
  wire       [23:0]   _zz_when_Fp16Ops_l571_7;
  wire                _zz_when_Fp16Ops_l571_8;
  wire                _zz_c2_interp_fp32;
  wire       [7:0]    _zz_c2_interp_fp32_1;
  wire       [7:0]    _zz_when_Fp16Ops_l560_8;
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
  wire       [9:0]    _zz_c2_interp_fp32_2;
  reg        [22:0]   _zz_c2_interp_fp32_3;
  wire                when_Fp16Ops_l632_2;
  wire                when_Fp16Ops_l634_2;
  wire                when_Fp16Ops_l520_2;
  wire                when_Fp16Ops_l530_2;
  wire       [31:0]   c2_out_fp32;
  reg        [15:0]   _zz_io_exec_out;
  wire                _zz_io_exec_out_1;
  wire       [7:0]    _zz_when_Fp16Ops_l665_1;
  wire       [22:0]   _zz_when_Fp16Ops_l682_2;
  wire                when_Fp16Ops_l659_1;
  wire       [10:0]   _zz_when_Fp16Ops_l682_3;
  wire                when_Fp16Ops_l682_1;
  wire       [9:0]    _zz_when_Fp16Ops_l688;
  reg        [9:0]    _zz_io_exec_out_2;
  wire                when_Fp16Ops_l688_1;
  wire                when_Fp16Ops_l691_1;
  wire                when_Fp16Ops_l661_1;
  wire                when_Fp16Ops_l663_1;
  wire                when_Fp16Ops_l665_1;
  reg [15:0] ramMem [0:255];

  assign _zz__zz_c0_in_fp32_1 = {3'd0, _zz_when_Fp16Ops_l473};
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
  assign _zz__zz_c0_diff_3 = ($signed(_zz__zz_c0_diff_3_1) - $signed(10'h019));
  assign _zz__zz_c0_diff_3_1 = ($signed(_zz__zz_c0_diff_3_2) + $signed(_zz__zz_c0_diff_3_4));
  assign _zz__zz_c0_diff_3_2 = _zz__zz_c0_diff_3_3;
  assign _zz__zz_c0_diff_3_3 = {2'd0, _zz_c0_diff_2};
  assign _zz__zz_c0_diff_3_4 = _zz__zz_c0_diff_3_5;
  assign _zz__zz_c0_diff_3_5 = {4'd0, _zz_when_Fp16Ops_l609_10};
  assign _zz__zz_c0_diff_3_6 = _zz__zz_c0_diff_3_7;
  assign _zz__zz_c0_diff_3_8 = when_Fp16Ops_l626;
  assign _zz__zz_c0_diff_3_7 = {9'd0, _zz__zz_c0_diff_3_8};
  assign _zz_c0_diff_5 = _zz_c0_diff_3[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_2 = {1'd0, _zz_when_Fp16Ops_l776};
  assign _zz__zz_when_Fp16Ops_l776_2_2 = _zz_when_Fp16Ops_l776_1;
  assign _zz__zz_when_Fp16Ops_l776_2_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_2_2};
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
  assign _zz__zz_c0_norm_raw_1_11 = when_Fp16Ops_l763;
  assign _zz__zz_c0_norm_raw_1_10 = {9'd0, _zz__zz_c0_norm_raw_1_11};
  assign _zz__zz_c0_norm_raw_1_12 = _zz__zz_c0_norm_raw_1_13;
  assign _zz__zz_c0_norm_raw_1_14 = when_Fp16Ops_l776;
  assign _zz__zz_c0_norm_raw_1_13 = {9'd0, _zz__zz_c0_norm_raw_1_14};
  assign _zz_c0_norm_raw_3 = _zz_c0_norm_raw_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_5 = {1'd0, _zz_when_Fp16Ops_l776_3};
  assign _zz__zz_when_Fp16Ops_l776_5_2 = _zz_when_Fp16Ops_l776_4;
  assign _zz__zz_when_Fp16Ops_l776_5_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_5_2};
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
  assign _zz__zz_c1_mapped_fp32_1_11 = when_Fp16Ops_l763_1;
  assign _zz__zz_c1_mapped_fp32_1_10 = {9'd0, _zz__zz_c1_mapped_fp32_1_11};
  assign _zz__zz_c1_mapped_fp32_1_12 = _zz__zz_c1_mapped_fp32_1_13;
  assign _zz__zz_c1_mapped_fp32_1_14 = when_Fp16Ops_l776_1;
  assign _zz__zz_c1_mapped_fp32_1_13 = {9'd0, _zz__zz_c1_mapped_fp32_1_14};
  assign _zz_c1_mapped_fp32_3 = _zz_c1_mapped_fp32_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l682_1_1 = _zz_when_Fp16Ops_l682[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_1 = {1'd0, _zz__zz_when_Fp16Ops_l682_1_1};
  assign _zz__zz_when_Fp16Ops_l682_1_3 = _zz_when_Fp16Ops_l682[12];
  assign _zz__zz_when_Fp16Ops_l682_1_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_1_3};
  assign _zz__zz_c1_mapped_1 = ($signed(_zz__zz_c1_mapped_1_1) - $signed(10'h070));
  assign _zz__zz_c1_mapped_1_1 = _zz__zz_c1_mapped_1_2;
  assign _zz__zz_c1_mapped_1_2 = {2'd0, _zz_when_Fp16Ops_l665};
  assign _zz__zz_c1_mapped_1_3 = _zz__zz_c1_mapped_1_4;
  assign _zz__zz_c1_mapped_1_5 = when_Fp16Ops_l682;
  assign _zz__zz_c1_mapped_1_4 = {9'd0, _zz__zz_c1_mapped_1_5};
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
  assign _zz__zz_p1_frac_fp32_1 = {3'd0, _zz_when_Fp16Ops_l473_1};
  assign _zz__zz_r2_base_fp32_1 = {3'd0, _zz_when_Fp16Ops_l473_2};
  assign _zz__zz_r2_next_fp32_1 = {3'd0, _zz_when_Fp16Ops_l473_3};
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
  assign _zz__zz_c2_one_m_frac_fp32_3 = ($signed(_zz__zz_c2_one_m_frac_fp32_3_1) - $signed(10'h019));
  assign _zz__zz_c2_one_m_frac_fp32_3_1 = ($signed(_zz__zz_c2_one_m_frac_fp32_3_2) + $signed(_zz__zz_c2_one_m_frac_fp32_3_4));
  assign _zz__zz_c2_one_m_frac_fp32_3_2 = _zz__zz_c2_one_m_frac_fp32_3_3;
  assign _zz__zz_c2_one_m_frac_fp32_3_3 = {2'd0, _zz_c2_one_m_frac_fp32_2};
  assign _zz__zz_c2_one_m_frac_fp32_3_4 = _zz__zz_c2_one_m_frac_fp32_3_5;
  assign _zz__zz_c2_one_m_frac_fp32_3_5 = {4'd0, _zz_when_Fp16Ops_l609_21};
  assign _zz__zz_c2_one_m_frac_fp32_3_6 = _zz__zz_c2_one_m_frac_fp32_3_7;
  assign _zz__zz_c2_one_m_frac_fp32_3_8 = when_Fp16Ops_l626_1;
  assign _zz__zz_c2_one_m_frac_fp32_3_7 = {9'd0, _zz__zz_c2_one_m_frac_fp32_3_8};
  assign _zz_c2_one_m_frac_fp32_5 = _zz_c2_one_m_frac_fp32_3[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_8 = {1'd0, _zz_when_Fp16Ops_l776_6};
  assign _zz__zz_when_Fp16Ops_l776_8_2 = _zz_when_Fp16Ops_l776_7;
  assign _zz__zz_when_Fp16Ops_l776_8_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_8_2};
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
  assign _zz__zz_c2_term0_fp32_1_11 = when_Fp16Ops_l763_2;
  assign _zz__zz_c2_term0_fp32_1_10 = {9'd0, _zz__zz_c2_term0_fp32_1_11};
  assign _zz__zz_c2_term0_fp32_1_12 = _zz__zz_c2_term0_fp32_1_13;
  assign _zz__zz_c2_term0_fp32_1_14 = when_Fp16Ops_l776_2;
  assign _zz__zz_c2_term0_fp32_1_13 = {9'd0, _zz__zz_c2_term0_fp32_1_14};
  assign _zz_c2_term0_fp32_3 = _zz_c2_term0_fp32_1[7 : 0];
  assign _zz__zz_when_Fp16Ops_l776_11 = {1'd0, _zz_when_Fp16Ops_l776_9};
  assign _zz__zz_when_Fp16Ops_l776_11_2 = _zz_when_Fp16Ops_l776_10;
  assign _zz__zz_when_Fp16Ops_l776_11_1 = {23'd0, _zz__zz_when_Fp16Ops_l776_11_2};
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
  assign _zz__zz_c2_term1_fp32_1_11 = when_Fp16Ops_l763_3;
  assign _zz__zz_c2_term1_fp32_1_10 = {9'd0, _zz__zz_c2_term1_fp32_1_11};
  assign _zz__zz_c2_term1_fp32_1_12 = _zz__zz_c2_term1_fp32_1_13;
  assign _zz__zz_c2_term1_fp32_1_14 = when_Fp16Ops_l776_3;
  assign _zz__zz_c2_term1_fp32_1_13 = {9'd0, _zz__zz_c2_term1_fp32_1_14};
  assign _zz_c2_term1_fp32_3 = _zz_c2_term1_fp32_1[7 : 0];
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
  assign _zz__zz_c2_interp_fp32_2 = ($signed(_zz__zz_c2_interp_fp32_2_1) - $signed(10'h019));
  assign _zz__zz_c2_interp_fp32_2_1 = ($signed(_zz__zz_c2_interp_fp32_2_2) + $signed(_zz__zz_c2_interp_fp32_2_4));
  assign _zz__zz_c2_interp_fp32_2_2 = _zz__zz_c2_interp_fp32_2_3;
  assign _zz__zz_c2_interp_fp32_2_3 = {2'd0, _zz_c2_interp_fp32_1};
  assign _zz__zz_c2_interp_fp32_2_4 = _zz__zz_c2_interp_fp32_2_5;
  assign _zz__zz_c2_interp_fp32_2_5 = {4'd0, _zz_when_Fp16Ops_l609_32};
  assign _zz__zz_c2_interp_fp32_2_6 = _zz__zz_c2_interp_fp32_2_7;
  assign _zz__zz_c2_interp_fp32_2_8 = when_Fp16Ops_l626_2;
  assign _zz__zz_c2_interp_fp32_2_7 = {9'd0, _zz__zz_c2_interp_fp32_2_8};
  assign _zz_c2_interp_fp32_4 = _zz_c2_interp_fp32_2[7 : 0];
  assign _zz__zz_when_Fp16Ops_l682_3_1 = _zz_when_Fp16Ops_l682_2[22 : 13];
  assign _zz__zz_when_Fp16Ops_l682_3 = {1'd0, _zz__zz_when_Fp16Ops_l682_3_1};
  assign _zz__zz_when_Fp16Ops_l682_3_3 = _zz_when_Fp16Ops_l682_2[12];
  assign _zz__zz_when_Fp16Ops_l682_3_2 = {10'd0, _zz__zz_when_Fp16Ops_l682_3_3};
  assign _zz__zz_when_Fp16Ops_l688 = ($signed(_zz__zz_when_Fp16Ops_l688_1) - $signed(10'h070));
  assign _zz__zz_when_Fp16Ops_l688_1 = _zz__zz_when_Fp16Ops_l688_2;
  assign _zz__zz_when_Fp16Ops_l688_2 = {2'd0, _zz_when_Fp16Ops_l665_1};
  assign _zz__zz_when_Fp16Ops_l688_3 = _zz__zz_when_Fp16Ops_l688_4;
  assign _zz__zz_when_Fp16Ops_l688_5 = when_Fp16Ops_l682_1;
  assign _zz__zz_when_Fp16Ops_l688_4 = {9'd0, _zz__zz_when_Fp16Ops_l688_5};
  assign _zz__zz_io_exec_out = _zz_when_Fp16Ops_l688[4 : 0];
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
  assign _zz_c0_in_fp32 = (((io_exec_in[14 : 10] == 5'h0) && (io_exec_in[9 : 0] != 10'h0)) ? {io_exec_in[15],15'h0} : io_exec_in);
  assign _zz_when_Fp16Ops_l473 = _zz_c0_in_fp32[14 : 10];
  assign when_Fp16Ops_l473 = (_zz_when_Fp16Ops_l473 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473) begin
      _zz_c0_in_fp32_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475) begin
        _zz_c0_in_fp32_1 = 8'hff;
      end else begin
        _zz_c0_in_fp32_1 = (_zz__zz_c0_in_fp32_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475 = (_zz_when_Fp16Ops_l473 == 5'h1f);
  assign c0_in_fp32 = {{_zz_c0_in_fp32[15],_zz_c0_in_fp32_1},{_zz_c0_in_fp32[9 : 0],13'h0}};
  assign _zz_c0_diff = {(! reg_rmin[31]),reg_rmin[30 : 0]};
  assign _zz_when_Fp16Ops_l521 = c0_in_fp32[31];
  assign _zz_when_Fp16Ops_l521_1 = _zz_c0_diff[31];
  assign _zz_when_Fp16Ops_l560 = c0_in_fp32[30 : 23];
  assign _zz_when_Fp16Ops_l560_1 = _zz_c0_diff[30 : 23];
  assign when_Fp16Ops_l532 = (c0_in_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534 = (_zz_c0_diff[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526 = ((c0_in_fp32[30 : 23] == 8'hff) && (c0_in_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528 = ((_zz_c0_diff[30 : 23] == 8'hff) && (_zz_c0_diff[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517 = (((c0_in_fp32[30 : 23] == 8'hff) && (c0_in_fp32[22 : 0] != 23'h0)) || ((_zz_c0_diff[30 : 23] == 8'hff) && (_zz_c0_diff[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517) begin
      c0_diff = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520) begin
        if(when_Fp16Ops_l521) begin
          c0_diff = 32'h7fc00000;
        end else begin
          c0_diff = c0_in_fp32;
        end
      end else begin
        if(when_Fp16Ops_l526) begin
          c0_diff = c0_in_fp32;
        end else begin
          if(when_Fp16Ops_l528) begin
            c0_diff = _zz_c0_diff;
          end else begin
            if(when_Fp16Ops_l530) begin
              c0_diff = 32'h0;
            end else begin
              if(when_Fp16Ops_l532) begin
                c0_diff = _zz_c0_diff;
              end else begin
                if(when_Fp16Ops_l534) begin
                  c0_diff = c0_in_fp32;
                end else begin
                  if(when_Fp16Ops_l579) begin
                    c0_diff = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632) begin
                      c0_diff = {{_zz_c0_diff_1,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634) begin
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

  assign when_Fp16Ops_l521 = (_zz_when_Fp16Ops_l521 != _zz_when_Fp16Ops_l521_1);
  assign _zz_when_Fp16Ops_l571 = {1'b1,c0_in_fp32[22 : 0]};
  assign _zz_when_Fp16Ops_l571_1 = {1'b1,_zz_c0_diff[22 : 0]};
  assign _zz_when_Fp16Ops_l571_2 = ((_zz_when_Fp16Ops_l560 < _zz_when_Fp16Ops_l560_1) || ((_zz_when_Fp16Ops_l560_1 == _zz_when_Fp16Ops_l560) && (_zz_when_Fp16Ops_l571 < _zz_when_Fp16Ops_l571_1)));
  assign _zz_c0_diff_1 = (_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l521_1 : _zz_when_Fp16Ops_l521);
  assign _zz_c0_diff_2 = (_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l560_1 : _zz_when_Fp16Ops_l560);
  assign _zz_when_Fp16Ops_l560_2 = (_zz_c0_diff_2 - (_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l560 : _zz_when_Fp16Ops_l560_1));
  assign _zz_when_Fp16Ops_l579 = {(_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l571_1 : _zz_when_Fp16Ops_l571),2'b00};
  assign when_Fp16Ops_l560 = (8'h1a <= _zz_when_Fp16Ops_l560_2);
  always @(*) begin
    if(when_Fp16Ops_l560) begin
      _zz_when_Fp16Ops_l579_1 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_1 = ({(_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l571 : _zz_when_Fp16Ops_l571_1),2'b00} >>> _zz_when_Fp16Ops_l560_2);
    end
  end

  assign when_Fp16Ops_l571 = (_zz_c0_diff_1 != (_zz_when_Fp16Ops_l571_2 ? _zz_when_Fp16Ops_l521 : _zz_when_Fp16Ops_l521_1));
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
  assign _zz_c0_diff_3 = ($signed(_zz__zz_c0_diff_3) + $signed(_zz__zz_c0_diff_3_6));
  always @(*) begin
    if(when_Fp16Ops_l626) begin
      _zz_c0_diff_4 = 23'h0;
    end else begin
      _zz_c0_diff_4 = _zz_when_Fp16Ops_l626_1[22 : 0];
    end
  end

  assign when_Fp16Ops_l632 = ($signed(10'h0ff) <= $signed(_zz_c0_diff_3));
  assign when_Fp16Ops_l634 = ($signed(_zz_c0_diff_3) <= $signed(10'h0));
  assign when_Fp16Ops_l520 = (when_Fp16Ops_l526 && when_Fp16Ops_l528);
  assign when_Fp16Ops_l530 = (when_Fp16Ops_l532 && when_Fp16Ops_l534);
  assign _zz_when_Fp16Ops_l720 = reg_rmin[31];
  assign _zz_when_Fp16Ops_l720_1 = c0_in_fp32[31];
  assign _zz_c0_below = reg_rmin[30 : 0];
  assign _zz_c0_below_1 = c0_in_fp32[30 : 0];
  assign _zz_c0_below_2 = (reg_rmin[30 : 0] == 31'h0);
  assign _zz_c0_below_3 = (c0_in_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716 = (((reg_rmin[30 : 23] == 8'hff) && (reg_rmin[22 : 0] != 23'h0)) || ((c0_in_fp32[30 : 23] == 8'hff) && (c0_in_fp32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716) begin
      c0_below = 1'b0;
    end else begin
      if(when_Fp16Ops_l718) begin
        c0_below = 1'b0;
      end else begin
        if(when_Fp16Ops_l720) begin
          c0_below = (! (_zz_c0_below_2 && _zz_c0_below_3));
        end else begin
          if(when_Fp16Ops_l723) begin
            c0_below = 1'b0;
          end else begin
            if(when_Fp16Ops_l725) begin
              c0_below = (_zz_c0_below_1 < _zz_c0_below);
            end else begin
              c0_below = (_zz_c0_below < _zz_c0_below_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718 = (_zz_c0_below_2 && _zz_c0_below_3);
  assign when_Fp16Ops_l720 = ((! _zz_when_Fp16Ops_l720) && _zz_when_Fp16Ops_l720_1);
  assign when_Fp16Ops_l723 = (_zz_when_Fp16Ops_l720 && (! _zz_when_Fp16Ops_l720_1));
  assign when_Fp16Ops_l725 = (! _zz_when_Fp16Ops_l720);
  assign _zz_when_Fp16Ops_l720_2 = c0_in_fp32[31];
  assign _zz_when_Fp16Ops_l720_3 = reg_rmax[31];
  assign _zz_c0_above = c0_in_fp32[30 : 0];
  assign _zz_c0_above_1 = reg_rmax[30 : 0];
  assign _zz_c0_above_2 = (c0_in_fp32[30 : 0] == 31'h0);
  assign _zz_c0_above_3 = (reg_rmax[30 : 0] == 31'h0);
  assign when_Fp16Ops_l716_1 = (((c0_in_fp32[30 : 23] == 8'hff) && (c0_in_fp32[22 : 0] != 23'h0)) || ((reg_rmax[30 : 23] == 8'hff) && (reg_rmax[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l716_1) begin
      c0_above = 1'b0;
    end else begin
      if(when_Fp16Ops_l718_1) begin
        c0_above = 1'b0;
      end else begin
        if(when_Fp16Ops_l720_1) begin
          c0_above = (! (_zz_c0_above_2 && _zz_c0_above_3));
        end else begin
          if(when_Fp16Ops_l723_1) begin
            c0_above = 1'b0;
          end else begin
            if(when_Fp16Ops_l725_1) begin
              c0_above = (_zz_c0_above_1 < _zz_c0_above);
            end else begin
              c0_above = (_zz_c0_above < _zz_c0_above_1);
            end
          end
        end
      end
    end
  end

  assign when_Fp16Ops_l718_1 = (_zz_c0_above_2 && _zz_c0_above_3);
  assign when_Fp16Ops_l720_1 = ((! _zz_when_Fp16Ops_l720_2) && _zz_when_Fp16Ops_l720_3);
  assign when_Fp16Ops_l723_1 = (_zz_when_Fp16Ops_l720_2 && (! _zz_when_Fp16Ops_l720_3));
  assign when_Fp16Ops_l725_1 = (! _zz_when_Fp16Ops_l720_2);
  assign _zz_c0_norm_raw = (c0_diff[31] ^ reg_rinv[31]);
  assign when_Fp16Ops_l741 = (((c0_diff[30 : 23] == 8'hff) && (c0_diff[22 : 0] != 23'h0)) || ((reg_rinv[30 : 23] == 8'hff) && (reg_rinv[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741) begin
      c0_norm_raw = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743) begin
        c0_norm_raw = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745) begin
          c0_norm_raw = {{_zz_c0_norm_raw,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747) begin
            c0_norm_raw = {_zz_c0_norm_raw,31'h0};
          end else begin
            if(when_Fp16Ops_l779) begin
              c0_norm_raw = {{_zz_c0_norm_raw,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781) begin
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

  assign _zz_when_Fp16Ops_l763 = ({1'b1,c0_diff[22 : 0]} * {1'b1,reg_rinv[22 : 0]});
  assign when_Fp16Ops_l763 = _zz_when_Fp16Ops_l763[47];
  always @(*) begin
    if(when_Fp16Ops_l763) begin
      _zz_when_Fp16Ops_l776 = _zz_when_Fp16Ops_l763[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776 = _zz_when_Fp16Ops_l763[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763) begin
      _zz_when_Fp16Ops_l776_1 = _zz_when_Fp16Ops_l763[23];
    end else begin
      _zz_when_Fp16Ops_l776_1 = _zz_when_Fp16Ops_l763[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_2 = (_zz__zz_when_Fp16Ops_l776_2 + _zz__zz_when_Fp16Ops_l776_2_1);
  assign when_Fp16Ops_l776 = _zz_when_Fp16Ops_l776_2[23];
  assign _zz_c0_norm_raw_1 = ($signed(_zz__zz_c0_norm_raw_1) + $signed(_zz__zz_c0_norm_raw_1_12));
  always @(*) begin
    if(when_Fp16Ops_l776) begin
      _zz_c0_norm_raw_2 = 23'h0;
    end else begin
      _zz_c0_norm_raw_2 = _zz_when_Fp16Ops_l776_2[22 : 0];
    end
  end

  assign when_Fp16Ops_l779 = ($signed(10'h0ff) <= $signed(_zz_c0_norm_raw_1));
  assign when_Fp16Ops_l781 = ($signed(_zz_c0_norm_raw_1) <= $signed(10'h0));
  assign when_Fp16Ops_l743 = ((((c0_diff[30 : 23] == 8'hff) && (c0_diff[22 : 0] == 23'h0)) && (reg_rinv[30 : 0] == 31'h0)) || ((c0_diff[30 : 0] == 31'h0) && ((reg_rinv[30 : 23] == 8'hff) && (reg_rinv[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745 = (((c0_diff[30 : 23] == 8'hff) && (c0_diff[22 : 0] == 23'h0)) || ((reg_rinv[30 : 23] == 8'hff) && (reg_rinv[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747 = ((c0_diff[30 : 0] == 31'h0) || (reg_rinv[30 : 0] == 31'h0));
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
  assign when_Fp16Ops_l741_1 = (((p0_norm[30 : 23] == 8'hff) && (p0_norm[22 : 0] != 23'h0)) || ((FP32_255[30 : 23] == 8'hff) && (FP32_255[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_1) begin
      c1_mapped_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_1) begin
        c1_mapped_fp32 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_1) begin
          c1_mapped_fp32 = {{_zz_c1_mapped_fp32,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_1) begin
            c1_mapped_fp32 = {_zz_c1_mapped_fp32,31'h0};
          end else begin
            if(when_Fp16Ops_l779_1) begin
              c1_mapped_fp32 = {{_zz_c1_mapped_fp32,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_1) begin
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

  assign _zz_when_Fp16Ops_l763_1 = ({1'b1,p0_norm[22 : 0]} * {1'b1,FP32_255[22 : 0]});
  assign when_Fp16Ops_l763_1 = _zz_when_Fp16Ops_l763_1[47];
  always @(*) begin
    if(when_Fp16Ops_l763_1) begin
      _zz_when_Fp16Ops_l776_3 = _zz_when_Fp16Ops_l763_1[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_3 = _zz_when_Fp16Ops_l763_1[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_1) begin
      _zz_when_Fp16Ops_l776_4 = _zz_when_Fp16Ops_l763_1[23];
    end else begin
      _zz_when_Fp16Ops_l776_4 = _zz_when_Fp16Ops_l763_1[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_5 = (_zz__zz_when_Fp16Ops_l776_5 + _zz__zz_when_Fp16Ops_l776_5_1);
  assign when_Fp16Ops_l776_1 = _zz_when_Fp16Ops_l776_5[23];
  assign _zz_c1_mapped_fp32_1 = ($signed(_zz__zz_c1_mapped_fp32_1) + $signed(_zz__zz_c1_mapped_fp32_1_12));
  always @(*) begin
    if(when_Fp16Ops_l776_1) begin
      _zz_c1_mapped_fp32_2 = 23'h0;
    end else begin
      _zz_c1_mapped_fp32_2 = _zz_when_Fp16Ops_l776_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_1 = ($signed(10'h0ff) <= $signed(_zz_c1_mapped_fp32_1));
  assign when_Fp16Ops_l781_1 = ($signed(_zz_c1_mapped_fp32_1) <= $signed(10'h0));
  assign when_Fp16Ops_l743_1 = ((((p0_norm[30 : 23] == 8'hff) && (p0_norm[22 : 0] == 23'h0)) && (FP32_255[30 : 0] == 31'h0)) || ((p0_norm[30 : 0] == 31'h0) && ((FP32_255[30 : 23] == 8'hff) && (FP32_255[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_1 = (((p0_norm[30 : 23] == 8'hff) && (p0_norm[22 : 0] == 23'h0)) || ((FP32_255[30 : 23] == 8'hff) && (FP32_255[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_1 = ((p0_norm[30 : 0] == 31'h0) || (FP32_255[30 : 0] == 31'h0));
  assign _zz_c1_mapped = c1_mapped_fp32[31];
  assign _zz_when_Fp16Ops_l665 = c1_mapped_fp32[30 : 23];
  assign _zz_when_Fp16Ops_l682 = c1_mapped_fp32[22 : 0];
  assign when_Fp16Ops_l659 = ((c1_mapped_fp32[30 : 23] == 8'hff) && (c1_mapped_fp32[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659) begin
      c1_mapped = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661) begin
        c1_mapped = {{_zz_c1_mapped,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663) begin
          c1_mapped = {_zz_c1_mapped,15'h0};
        end else begin
          if(when_Fp16Ops_l665) begin
            c1_mapped = {_zz_c1_mapped,15'h0};
          end else begin
            if(when_Fp16Ops_l688) begin
              c1_mapped = {{_zz_c1_mapped,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691) begin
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

  assign _zz_when_Fp16Ops_l682_1 = (_zz__zz_when_Fp16Ops_l682_1 + _zz__zz_when_Fp16Ops_l682_1_2);
  assign when_Fp16Ops_l682 = _zz_when_Fp16Ops_l682_1[10];
  assign _zz_c1_mapped_1 = ($signed(_zz__zz_c1_mapped_1) + $signed(_zz__zz_c1_mapped_1_3));
  always @(*) begin
    if(when_Fp16Ops_l682) begin
      _zz_c1_mapped_2 = 10'h0;
    end else begin
      _zz_c1_mapped_2 = _zz_when_Fp16Ops_l682_1[9 : 0];
    end
  end

  assign when_Fp16Ops_l688 = ($signed(10'h01f) <= $signed(_zz_c1_mapped_1));
  assign when_Fp16Ops_l691 = ($signed(_zz_c1_mapped_1) <= $signed(10'h0));
  assign when_Fp16Ops_l661 = ((c1_mapped_fp32[30 : 23] == 8'hff) && (c1_mapped_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663 = (c1_mapped_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665 = (_zz_when_Fp16Ops_l665 == 8'h0);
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
  assign _zz_p1_frac_fp32 = (((c1_frac_fp[14 : 10] == 5'h0) && (c1_frac_fp[9 : 0] != 10'h0)) ? {c1_frac_fp[15],15'h0} : c1_frac_fp);
  assign _zz_when_Fp16Ops_l473_1 = _zz_p1_frac_fp32[14 : 10];
  assign when_Fp16Ops_l473_1 = (_zz_when_Fp16Ops_l473_1 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_1) begin
      _zz_p1_frac_fp32_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_1) begin
        _zz_p1_frac_fp32_1 = 8'hff;
      end else begin
        _zz_p1_frac_fp32_1 = (_zz__zz_p1_frac_fp32_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_1 = (_zz_when_Fp16Ops_l473_1 == 5'h1f);
  assign _zz_r2_base_fp32 = (((r2_base[14 : 10] == 5'h0) && (r2_base[9 : 0] != 10'h0)) ? {r2_base[15],15'h0} : r2_base);
  assign _zz_when_Fp16Ops_l473_2 = _zz_r2_base_fp32[14 : 10];
  assign when_Fp16Ops_l473_2 = (_zz_when_Fp16Ops_l473_2 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_2) begin
      _zz_r2_base_fp32_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_2) begin
        _zz_r2_base_fp32_1 = 8'hff;
      end else begin
        _zz_r2_base_fp32_1 = (_zz__zz_r2_base_fp32_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_2 = (_zz_when_Fp16Ops_l473_2 == 5'h1f);
  assign r2_base_fp32 = {{_zz_r2_base_fp32[15],_zz_r2_base_fp32_1},{_zz_r2_base_fp32[9 : 0],13'h0}};
  assign _zz_r2_next_fp32 = (((r2_next[14 : 10] == 5'h0) && (r2_next[9 : 0] != 10'h0)) ? {r2_next[15],15'h0} : r2_next);
  assign _zz_when_Fp16Ops_l473_3 = _zz_r2_next_fp32[14 : 10];
  assign when_Fp16Ops_l473_3 = (_zz_when_Fp16Ops_l473_3 == 5'h0);
  always @(*) begin
    if(when_Fp16Ops_l473_3) begin
      _zz_r2_next_fp32_1 = 8'h0;
    end else begin
      if(when_Fp16Ops_l475_3) begin
        _zz_r2_next_fp32_1 = 8'hff;
      end else begin
        _zz_r2_next_fp32_1 = (_zz__zz_r2_next_fp32_1 + 8'h70);
      end
    end
  end

  assign when_Fp16Ops_l475_3 = (_zz_when_Fp16Ops_l473_3 == 5'h1f);
  assign r2_next_fp32 = {{_zz_r2_next_fp32[15],_zz_r2_next_fp32_1},{_zz_r2_next_fp32[9 : 0],13'h0}};
  assign _zz_c2_one_m_frac_fp32 = {(! p1_frac_fp32[31]),p1_frac_fp32[30 : 0]};
  assign _zz_when_Fp16Ops_l521_2 = FP32_ONE[31];
  assign _zz_when_Fp16Ops_l521_3 = _zz_c2_one_m_frac_fp32[31];
  assign _zz_when_Fp16Ops_l560_3 = FP32_ONE[30 : 23];
  assign _zz_when_Fp16Ops_l560_4 = _zz_c2_one_m_frac_fp32[30 : 23];
  assign when_Fp16Ops_l532_1 = (FP32_ONE[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_1 = (_zz_c2_one_m_frac_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_1 = ((FP32_ONE[30 : 23] == 8'hff) && (FP32_ONE[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_1 = ((_zz_c2_one_m_frac_fp32[30 : 23] == 8'hff) && (_zz_c2_one_m_frac_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_1 = (((FP32_ONE[30 : 23] == 8'hff) && (FP32_ONE[22 : 0] != 23'h0)) || ((_zz_c2_one_m_frac_fp32[30 : 23] == 8'hff) && (_zz_c2_one_m_frac_fp32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_1) begin
      c2_one_m_frac_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_1) begin
        if(when_Fp16Ops_l521_1) begin
          c2_one_m_frac_fp32 = 32'h7fc00000;
        end else begin
          c2_one_m_frac_fp32 = FP32_ONE;
        end
      end else begin
        if(when_Fp16Ops_l526_1) begin
          c2_one_m_frac_fp32 = FP32_ONE;
        end else begin
          if(when_Fp16Ops_l528_1) begin
            c2_one_m_frac_fp32 = _zz_c2_one_m_frac_fp32;
          end else begin
            if(when_Fp16Ops_l530_1) begin
              c2_one_m_frac_fp32 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_1) begin
                c2_one_m_frac_fp32 = _zz_c2_one_m_frac_fp32;
              end else begin
                if(when_Fp16Ops_l534_1) begin
                  c2_one_m_frac_fp32 = FP32_ONE;
                end else begin
                  if(when_Fp16Ops_l579_1) begin
                    c2_one_m_frac_fp32 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_1) begin
                      c2_one_m_frac_fp32 = {{_zz_c2_one_m_frac_fp32_1,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_1) begin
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

  assign when_Fp16Ops_l521_1 = (_zz_when_Fp16Ops_l521_2 != _zz_when_Fp16Ops_l521_3);
  assign _zz_when_Fp16Ops_l571_3 = {1'b1,FP32_ONE[22 : 0]};
  assign _zz_when_Fp16Ops_l571_4 = {1'b1,_zz_c2_one_m_frac_fp32[22 : 0]};
  assign _zz_when_Fp16Ops_l571_5 = ((_zz_when_Fp16Ops_l560_3 < _zz_when_Fp16Ops_l560_4) || ((_zz_when_Fp16Ops_l560_4 == _zz_when_Fp16Ops_l560_3) && (_zz_when_Fp16Ops_l571_3 < _zz_when_Fp16Ops_l571_4)));
  assign _zz_c2_one_m_frac_fp32_1 = (_zz_when_Fp16Ops_l571_5 ? _zz_when_Fp16Ops_l521_3 : _zz_when_Fp16Ops_l521_2);
  assign _zz_c2_one_m_frac_fp32_2 = (_zz_when_Fp16Ops_l571_5 ? _zz_when_Fp16Ops_l560_4 : _zz_when_Fp16Ops_l560_3);
  assign _zz_when_Fp16Ops_l560_5 = (_zz_c2_one_m_frac_fp32_2 - (_zz_when_Fp16Ops_l571_5 ? _zz_when_Fp16Ops_l560_3 : _zz_when_Fp16Ops_l560_4));
  assign _zz_when_Fp16Ops_l579_3 = {(_zz_when_Fp16Ops_l571_5 ? _zz_when_Fp16Ops_l571_4 : _zz_when_Fp16Ops_l571_3),2'b00};
  assign when_Fp16Ops_l560_1 = (8'h1a <= _zz_when_Fp16Ops_l560_5);
  always @(*) begin
    if(when_Fp16Ops_l560_1) begin
      _zz_when_Fp16Ops_l579_4 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_4 = ({(_zz_when_Fp16Ops_l571_5 ? _zz_when_Fp16Ops_l571_3 : _zz_when_Fp16Ops_l571_4),2'b00} >>> _zz_when_Fp16Ops_l560_5);
    end
  end

  assign when_Fp16Ops_l571_1 = (_zz_c2_one_m_frac_fp32_1 != (_zz_when_Fp16Ops_l571_5 ? _zz_when_Fp16Ops_l521_2 : _zz_when_Fp16Ops_l521_3));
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
  assign _zz_c2_one_m_frac_fp32_3 = ($signed(_zz__zz_c2_one_m_frac_fp32_3) + $signed(_zz__zz_c2_one_m_frac_fp32_3_6));
  always @(*) begin
    if(when_Fp16Ops_l626_1) begin
      _zz_c2_one_m_frac_fp32_4 = 23'h0;
    end else begin
      _zz_c2_one_m_frac_fp32_4 = _zz_when_Fp16Ops_l626_3[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_1 = ($signed(10'h0ff) <= $signed(_zz_c2_one_m_frac_fp32_3));
  assign when_Fp16Ops_l634_1 = ($signed(_zz_c2_one_m_frac_fp32_3) <= $signed(10'h0));
  assign when_Fp16Ops_l520_1 = (when_Fp16Ops_l526_1 && when_Fp16Ops_l528_1);
  assign when_Fp16Ops_l530_1 = (when_Fp16Ops_l532_1 && when_Fp16Ops_l534_1);
  assign _zz_c2_term0_fp32 = (r2_base_fp32[31] ^ c2_one_m_frac_fp32[31]);
  assign when_Fp16Ops_l741_2 = (((r2_base_fp32[30 : 23] == 8'hff) && (r2_base_fp32[22 : 0] != 23'h0)) || ((c2_one_m_frac_fp32[30 : 23] == 8'hff) && (c2_one_m_frac_fp32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_2) begin
      c2_term0_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_2) begin
        c2_term0_fp32 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_2) begin
          c2_term0_fp32 = {{_zz_c2_term0_fp32,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_2) begin
            c2_term0_fp32 = {_zz_c2_term0_fp32,31'h0};
          end else begin
            if(when_Fp16Ops_l779_2) begin
              c2_term0_fp32 = {{_zz_c2_term0_fp32,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_2) begin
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

  assign _zz_when_Fp16Ops_l763_2 = ({1'b1,r2_base_fp32[22 : 0]} * {1'b1,c2_one_m_frac_fp32[22 : 0]});
  assign when_Fp16Ops_l763_2 = _zz_when_Fp16Ops_l763_2[47];
  always @(*) begin
    if(when_Fp16Ops_l763_2) begin
      _zz_when_Fp16Ops_l776_6 = _zz_when_Fp16Ops_l763_2[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_6 = _zz_when_Fp16Ops_l763_2[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_2) begin
      _zz_when_Fp16Ops_l776_7 = _zz_when_Fp16Ops_l763_2[23];
    end else begin
      _zz_when_Fp16Ops_l776_7 = _zz_when_Fp16Ops_l763_2[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_8 = (_zz__zz_when_Fp16Ops_l776_8 + _zz__zz_when_Fp16Ops_l776_8_1);
  assign when_Fp16Ops_l776_2 = _zz_when_Fp16Ops_l776_8[23];
  assign _zz_c2_term0_fp32_1 = ($signed(_zz__zz_c2_term0_fp32_1) + $signed(_zz__zz_c2_term0_fp32_1_12));
  always @(*) begin
    if(when_Fp16Ops_l776_2) begin
      _zz_c2_term0_fp32_2 = 23'h0;
    end else begin
      _zz_c2_term0_fp32_2 = _zz_when_Fp16Ops_l776_8[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_2 = ($signed(10'h0ff) <= $signed(_zz_c2_term0_fp32_1));
  assign when_Fp16Ops_l781_2 = ($signed(_zz_c2_term0_fp32_1) <= $signed(10'h0));
  assign when_Fp16Ops_l743_2 = ((((r2_base_fp32[30 : 23] == 8'hff) && (r2_base_fp32[22 : 0] == 23'h0)) && (c2_one_m_frac_fp32[30 : 0] == 31'h0)) || ((r2_base_fp32[30 : 0] == 31'h0) && ((c2_one_m_frac_fp32[30 : 23] == 8'hff) && (c2_one_m_frac_fp32[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_2 = (((r2_base_fp32[30 : 23] == 8'hff) && (r2_base_fp32[22 : 0] == 23'h0)) || ((c2_one_m_frac_fp32[30 : 23] == 8'hff) && (c2_one_m_frac_fp32[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_2 = ((r2_base_fp32[30 : 0] == 31'h0) || (c2_one_m_frac_fp32[30 : 0] == 31'h0));
  assign _zz_c2_term1_fp32 = (r2_next_fp32[31] ^ p1_frac_fp32[31]);
  assign when_Fp16Ops_l741_3 = (((r2_next_fp32[30 : 23] == 8'hff) && (r2_next_fp32[22 : 0] != 23'h0)) || ((p1_frac_fp32[30 : 23] == 8'hff) && (p1_frac_fp32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l741_3) begin
      c2_term1_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l743_3) begin
        c2_term1_fp32 = 32'h7fc00000;
      end else begin
        if(when_Fp16Ops_l745_3) begin
          c2_term1_fp32 = {{_zz_c2_term1_fp32,8'hff},23'h0};
        end else begin
          if(when_Fp16Ops_l747_3) begin
            c2_term1_fp32 = {_zz_c2_term1_fp32,31'h0};
          end else begin
            if(when_Fp16Ops_l779_3) begin
              c2_term1_fp32 = {{_zz_c2_term1_fp32,8'hff},23'h0};
            end else begin
              if(when_Fp16Ops_l781_3) begin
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

  assign _zz_when_Fp16Ops_l763_3 = ({1'b1,r2_next_fp32[22 : 0]} * {1'b1,p1_frac_fp32[22 : 0]});
  assign when_Fp16Ops_l763_3 = _zz_when_Fp16Ops_l763_3[47];
  always @(*) begin
    if(when_Fp16Ops_l763_3) begin
      _zz_when_Fp16Ops_l776_9 = _zz_when_Fp16Ops_l763_3[46 : 24];
    end else begin
      _zz_when_Fp16Ops_l776_9 = _zz_when_Fp16Ops_l763_3[45 : 23];
    end
  end

  always @(*) begin
    if(when_Fp16Ops_l763_3) begin
      _zz_when_Fp16Ops_l776_10 = _zz_when_Fp16Ops_l763_3[23];
    end else begin
      _zz_when_Fp16Ops_l776_10 = _zz_when_Fp16Ops_l763_3[22];
    end
  end

  assign _zz_when_Fp16Ops_l776_11 = (_zz__zz_when_Fp16Ops_l776_11 + _zz__zz_when_Fp16Ops_l776_11_1);
  assign when_Fp16Ops_l776_3 = _zz_when_Fp16Ops_l776_11[23];
  assign _zz_c2_term1_fp32_1 = ($signed(_zz__zz_c2_term1_fp32_1) + $signed(_zz__zz_c2_term1_fp32_1_12));
  always @(*) begin
    if(when_Fp16Ops_l776_3) begin
      _zz_c2_term1_fp32_2 = 23'h0;
    end else begin
      _zz_c2_term1_fp32_2 = _zz_when_Fp16Ops_l776_11[22 : 0];
    end
  end

  assign when_Fp16Ops_l779_3 = ($signed(10'h0ff) <= $signed(_zz_c2_term1_fp32_1));
  assign when_Fp16Ops_l781_3 = ($signed(_zz_c2_term1_fp32_1) <= $signed(10'h0));
  assign when_Fp16Ops_l743_3 = ((((r2_next_fp32[30 : 23] == 8'hff) && (r2_next_fp32[22 : 0] == 23'h0)) && (p1_frac_fp32[30 : 0] == 31'h0)) || ((r2_next_fp32[30 : 0] == 31'h0) && ((p1_frac_fp32[30 : 23] == 8'hff) && (p1_frac_fp32[22 : 0] == 23'h0))));
  assign when_Fp16Ops_l745_3 = (((r2_next_fp32[30 : 23] == 8'hff) && (r2_next_fp32[22 : 0] == 23'h0)) || ((p1_frac_fp32[30 : 23] == 8'hff) && (p1_frac_fp32[22 : 0] == 23'h0)));
  assign when_Fp16Ops_l747_3 = ((r2_next_fp32[30 : 0] == 31'h0) || (p1_frac_fp32[30 : 0] == 31'h0));
  assign _zz_when_Fp16Ops_l521_4 = c2_term0_fp32[31];
  assign _zz_when_Fp16Ops_l521_5 = c2_term1_fp32[31];
  assign _zz_when_Fp16Ops_l560_6 = c2_term0_fp32[30 : 23];
  assign _zz_when_Fp16Ops_l560_7 = c2_term1_fp32[30 : 23];
  assign when_Fp16Ops_l532_2 = (c2_term0_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l534_2 = (c2_term1_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l526_2 = ((c2_term0_fp32[30 : 23] == 8'hff) && (c2_term0_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l528_2 = ((c2_term1_fp32[30 : 23] == 8'hff) && (c2_term1_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l517_2 = (((c2_term0_fp32[30 : 23] == 8'hff) && (c2_term0_fp32[22 : 0] != 23'h0)) || ((c2_term1_fp32[30 : 23] == 8'hff) && (c2_term1_fp32[22 : 0] != 23'h0)));
  always @(*) begin
    if(when_Fp16Ops_l517_2) begin
      c2_interp_fp32 = 32'h7fc00000;
    end else begin
      if(when_Fp16Ops_l520_2) begin
        if(when_Fp16Ops_l521_2) begin
          c2_interp_fp32 = 32'h7fc00000;
        end else begin
          c2_interp_fp32 = c2_term0_fp32;
        end
      end else begin
        if(when_Fp16Ops_l526_2) begin
          c2_interp_fp32 = c2_term0_fp32;
        end else begin
          if(when_Fp16Ops_l528_2) begin
            c2_interp_fp32 = c2_term1_fp32;
          end else begin
            if(when_Fp16Ops_l530_2) begin
              c2_interp_fp32 = 32'h0;
            end else begin
              if(when_Fp16Ops_l532_2) begin
                c2_interp_fp32 = c2_term1_fp32;
              end else begin
                if(when_Fp16Ops_l534_2) begin
                  c2_interp_fp32 = c2_term0_fp32;
                end else begin
                  if(when_Fp16Ops_l579_2) begin
                    c2_interp_fp32 = 32'h0;
                  end else begin
                    if(when_Fp16Ops_l632_2) begin
                      c2_interp_fp32 = {{_zz_c2_interp_fp32,8'hff},23'h0};
                    end else begin
                      if(when_Fp16Ops_l634_2) begin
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

  assign when_Fp16Ops_l521_2 = (_zz_when_Fp16Ops_l521_4 != _zz_when_Fp16Ops_l521_5);
  assign _zz_when_Fp16Ops_l571_6 = {1'b1,c2_term0_fp32[22 : 0]};
  assign _zz_when_Fp16Ops_l571_7 = {1'b1,c2_term1_fp32[22 : 0]};
  assign _zz_when_Fp16Ops_l571_8 = ((_zz_when_Fp16Ops_l560_6 < _zz_when_Fp16Ops_l560_7) || ((_zz_when_Fp16Ops_l560_7 == _zz_when_Fp16Ops_l560_6) && (_zz_when_Fp16Ops_l571_6 < _zz_when_Fp16Ops_l571_7)));
  assign _zz_c2_interp_fp32 = (_zz_when_Fp16Ops_l571_8 ? _zz_when_Fp16Ops_l521_5 : _zz_when_Fp16Ops_l521_4);
  assign _zz_c2_interp_fp32_1 = (_zz_when_Fp16Ops_l571_8 ? _zz_when_Fp16Ops_l560_7 : _zz_when_Fp16Ops_l560_6);
  assign _zz_when_Fp16Ops_l560_8 = (_zz_c2_interp_fp32_1 - (_zz_when_Fp16Ops_l571_8 ? _zz_when_Fp16Ops_l560_6 : _zz_when_Fp16Ops_l560_7));
  assign _zz_when_Fp16Ops_l579_6 = {(_zz_when_Fp16Ops_l571_8 ? _zz_when_Fp16Ops_l571_7 : _zz_when_Fp16Ops_l571_6),2'b00};
  assign when_Fp16Ops_l560_2 = (8'h1a <= _zz_when_Fp16Ops_l560_8);
  always @(*) begin
    if(when_Fp16Ops_l560_2) begin
      _zz_when_Fp16Ops_l579_7 = 26'h0;
    end else begin
      _zz_when_Fp16Ops_l579_7 = ({(_zz_when_Fp16Ops_l571_8 ? _zz_when_Fp16Ops_l571_6 : _zz_when_Fp16Ops_l571_7),2'b00} >>> _zz_when_Fp16Ops_l560_8);
    end
  end

  assign when_Fp16Ops_l571_2 = (_zz_c2_interp_fp32 != (_zz_when_Fp16Ops_l571_8 ? _zz_when_Fp16Ops_l521_4 : _zz_when_Fp16Ops_l521_5));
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
  assign _zz_c2_interp_fp32_2 = ($signed(_zz__zz_c2_interp_fp32_2) + $signed(_zz__zz_c2_interp_fp32_2_6));
  always @(*) begin
    if(when_Fp16Ops_l626_2) begin
      _zz_c2_interp_fp32_3 = 23'h0;
    end else begin
      _zz_c2_interp_fp32_3 = _zz_when_Fp16Ops_l626_5[22 : 0];
    end
  end

  assign when_Fp16Ops_l632_2 = ($signed(10'h0ff) <= $signed(_zz_c2_interp_fp32_2));
  assign when_Fp16Ops_l634_2 = ($signed(_zz_c2_interp_fp32_2) <= $signed(10'h0));
  assign when_Fp16Ops_l520_2 = (when_Fp16Ops_l526_2 && when_Fp16Ops_l528_2);
  assign when_Fp16Ops_l530_2 = (when_Fp16Ops_l532_2 && when_Fp16Ops_l534_2);
  assign c2_out_fp32 = (p1_clamped ? r2_base_fp32 : c2_interp_fp32);
  assign io_exec_done = p1_valid;
  assign _zz_io_exec_out_1 = c2_out_fp32[31];
  assign _zz_when_Fp16Ops_l665_1 = c2_out_fp32[30 : 23];
  assign _zz_when_Fp16Ops_l682_2 = c2_out_fp32[22 : 0];
  assign when_Fp16Ops_l659_1 = ((c2_out_fp32[30 : 23] == 8'hff) && (c2_out_fp32[22 : 0] != 23'h0));
  always @(*) begin
    if(when_Fp16Ops_l659_1) begin
      _zz_io_exec_out = 16'h7e00;
    end else begin
      if(when_Fp16Ops_l661_1) begin
        _zz_io_exec_out = {{_zz_io_exec_out_1,5'h1f},10'h0};
      end else begin
        if(when_Fp16Ops_l663_1) begin
          _zz_io_exec_out = {_zz_io_exec_out_1,15'h0};
        end else begin
          if(when_Fp16Ops_l665_1) begin
            _zz_io_exec_out = {_zz_io_exec_out_1,15'h0};
          end else begin
            if(when_Fp16Ops_l688_1) begin
              _zz_io_exec_out = {{_zz_io_exec_out_1,5'h1f},10'h0};
            end else begin
              if(when_Fp16Ops_l691_1) begin
                _zz_io_exec_out = {_zz_io_exec_out_1,15'h0};
              end else begin
                _zz_io_exec_out = {{_zz_io_exec_out_1,_zz__zz_io_exec_out},_zz_io_exec_out_2};
              end
            end
          end
        end
      end
    end
  end

  assign _zz_when_Fp16Ops_l682_3 = (_zz__zz_when_Fp16Ops_l682_3 + _zz__zz_when_Fp16Ops_l682_3_2);
  assign when_Fp16Ops_l682_1 = _zz_when_Fp16Ops_l682_3[10];
  assign _zz_when_Fp16Ops_l688 = ($signed(_zz__zz_when_Fp16Ops_l688) + $signed(_zz__zz_when_Fp16Ops_l688_3));
  always @(*) begin
    if(when_Fp16Ops_l682_1) begin
      _zz_io_exec_out_2 = 10'h0;
    end else begin
      _zz_io_exec_out_2 = _zz_when_Fp16Ops_l682_3[9 : 0];
    end
  end

  assign when_Fp16Ops_l688_1 = ($signed(10'h01f) <= $signed(_zz_when_Fp16Ops_l688));
  assign when_Fp16Ops_l691_1 = ($signed(_zz_when_Fp16Ops_l688) <= $signed(10'h0));
  assign when_Fp16Ops_l661_1 = ((c2_out_fp32[30 : 23] == 8'hff) && (c2_out_fp32[22 : 0] == 23'h0));
  assign when_Fp16Ops_l663_1 = (c2_out_fp32[30 : 0] == 31'h0);
  assign when_Fp16Ops_l665_1 = (_zz_when_Fp16Ops_l665_1 == 8'h0);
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
      p1_frac_fp32 <= {{_zz_p1_frac_fp32[15],_zz_p1_frac_fp32_1},{_zz_p1_frac_fp32[9 : 0],13'h0}};
      p1_clamped <= p0_clamped;
      p1_output_fp32 <= p0_output_fp32;
    end
  end


endmodule
