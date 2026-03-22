// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : L2Sram
// Git hash  : 9fc12ebb9825a41796d46ae8f0b59b80398afb2d

`timescale 1ns/1ps

module L2Sram (
  input  wire          io_dmaReq,
  input  wire          io_dmaWr,
  input  wire [22:0]   io_dmaAddr,
  input  wire [127:0]  io_dmaWrData,
  output reg  [127:0]  io_dmaRdData,
  output reg           io_dmaGrant,
  input  wire          io_plluReq,
  input  wire          io_plluWr,
  input  wire [22:0]   io_plluAddr,
  input  wire [127:0]  io_plluWrData,
  output reg  [127:0]  io_plluRdData,
  output reg           io_plluGrant,
  input  wire          io_rvReq,
  input  wire          io_rvWr,
  input  wire [22:0]   io_rvAddr,
  input  wire [127:0]  io_rvWrData,
  input  wire [15:0]   io_rvWrMask,
  output reg  [127:0]  io_rvRdData,
  output reg           io_rvGrant,
  input  wire          clk,
  input  wire          reset
);

  reg        [127:0]  banks_0_mem_spinal_port0;
  reg        [127:0]  banks_1_mem_spinal_port0;
  reg        [127:0]  banks_2_mem_spinal_port0;
  reg        [127:0]  banks_3_mem_spinal_port0;
  reg        [127:0]  banks_4_mem_spinal_port0;
  reg        [127:0]  banks_5_mem_spinal_port0;
  reg        [127:0]  banks_6_mem_spinal_port0;
  reg        [127:0]  banks_7_mem_spinal_port0;
  reg        [127:0]  banks_8_mem_spinal_port0;
  reg        [127:0]  banks_9_mem_spinal_port0;
  reg        [127:0]  banks_10_mem_spinal_port0;
  reg        [127:0]  banks_11_mem_spinal_port0;
  reg        [127:0]  banks_12_mem_spinal_port0;
  reg        [127:0]  banks_13_mem_spinal_port0;
  reg        [127:0]  banks_14_mem_spinal_port0;
  reg        [127:0]  banks_15_mem_spinal_port0;
  reg        [127:0]  banks_16_mem_spinal_port0;
  reg        [127:0]  banks_17_mem_spinal_port0;
  reg        [127:0]  banks_18_mem_spinal_port0;
  reg        [127:0]  banks_19_mem_spinal_port0;
  reg        [127:0]  banks_20_mem_spinal_port0;
  reg        [127:0]  banks_21_mem_spinal_port0;
  reg        [127:0]  banks_22_mem_spinal_port0;
  reg        [127:0]  banks_23_mem_spinal_port0;
  reg        [127:0]  banks_24_mem_spinal_port0;
  reg        [127:0]  banks_25_mem_spinal_port0;
  reg        [127:0]  banks_26_mem_spinal_port0;
  reg        [127:0]  banks_27_mem_spinal_port0;
  reg        [127:0]  banks_28_mem_spinal_port0;
  reg        [127:0]  banks_29_mem_spinal_port0;
  reg        [127:0]  banks_30_mem_spinal_port0;
  reg        [127:0]  banks_31_mem_spinal_port0;
  wire                _zz_banks_0_mem_port;
  wire                _zz_banks_0_rdData;
  wire                _zz_banks_1_mem_port;
  wire                _zz_banks_1_rdData;
  wire                _zz_banks_2_mem_port;
  wire                _zz_banks_2_rdData;
  wire                _zz_banks_3_mem_port;
  wire                _zz_banks_3_rdData;
  wire                _zz_banks_4_mem_port;
  wire                _zz_banks_4_rdData;
  wire                _zz_banks_5_mem_port;
  wire                _zz_banks_5_rdData;
  wire                _zz_banks_6_mem_port;
  wire                _zz_banks_6_rdData;
  wire                _zz_banks_7_mem_port;
  wire                _zz_banks_7_rdData;
  wire                _zz_banks_8_mem_port;
  wire                _zz_banks_8_rdData;
  wire                _zz_banks_9_mem_port;
  wire                _zz_banks_9_rdData;
  wire                _zz_banks_10_mem_port;
  wire                _zz_banks_10_rdData;
  wire                _zz_banks_11_mem_port;
  wire                _zz_banks_11_rdData;
  wire                _zz_banks_12_mem_port;
  wire                _zz_banks_12_rdData;
  wire                _zz_banks_13_mem_port;
  wire                _zz_banks_13_rdData;
  wire                _zz_banks_14_mem_port;
  wire                _zz_banks_14_rdData;
  wire                _zz_banks_15_mem_port;
  wire                _zz_banks_15_rdData;
  wire                _zz_banks_16_mem_port;
  wire                _zz_banks_16_rdData;
  wire                _zz_banks_17_mem_port;
  wire                _zz_banks_17_rdData;
  wire                _zz_banks_18_mem_port;
  wire                _zz_banks_18_rdData;
  wire                _zz_banks_19_mem_port;
  wire                _zz_banks_19_rdData;
  wire                _zz_banks_20_mem_port;
  wire                _zz_banks_20_rdData;
  wire                _zz_banks_21_mem_port;
  wire                _zz_banks_21_rdData;
  wire                _zz_banks_22_mem_port;
  wire                _zz_banks_22_rdData;
  wire                _zz_banks_23_mem_port;
  wire                _zz_banks_23_rdData;
  wire                _zz_banks_24_mem_port;
  wire                _zz_banks_24_rdData;
  wire                _zz_banks_25_mem_port;
  wire                _zz_banks_25_rdData;
  wire                _zz_banks_26_mem_port;
  wire                _zz_banks_26_rdData;
  wire                _zz_banks_27_mem_port;
  wire                _zz_banks_27_rdData;
  wire                _zz_banks_28_mem_port;
  wire                _zz_banks_28_rdData;
  wire                _zz_banks_29_mem_port;
  wire                _zz_banks_29_rdData;
  wire                _zz_banks_30_mem_port;
  wire                _zz_banks_30_rdData;
  wire                _zz_banks_31_mem_port;
  wire                _zz_banks_31_rdData;
  reg                 _zz_1;
  reg                 _zz_2;
  reg                 _zz_3;
  reg                 _zz_4;
  reg                 _zz_5;
  reg                 _zz_6;
  reg                 _zz_7;
  reg                 _zz_8;
  reg                 _zz_9;
  reg                 _zz_10;
  reg                 _zz_11;
  reg                 _zz_12;
  reg                 _zz_13;
  reg                 _zz_14;
  reg                 _zz_15;
  reg                 _zz_16;
  reg                 _zz_17;
  reg                 _zz_18;
  reg                 _zz_19;
  reg                 _zz_20;
  reg                 _zz_21;
  reg                 _zz_22;
  reg                 _zz_23;
  reg                 _zz_24;
  reg                 _zz_25;
  reg                 _zz_26;
  reg                 _zz_27;
  reg                 _zz_28;
  reg                 _zz_29;
  reg                 _zz_30;
  reg                 _zz_31;
  reg                 _zz_32;
  reg                 _zz_33;
  reg                 _zz_34;
  reg                 _zz_35;
  reg                 _zz_36;
  reg                 _zz_37;
  reg                 _zz_38;
  reg                 _zz_39;
  reg                 _zz_40;
  reg                 _zz_41;
  reg                 _zz_42;
  reg                 _zz_43;
  reg                 _zz_44;
  reg                 _zz_45;
  reg                 _zz_46;
  reg                 _zz_47;
  reg                 _zz_48;
  reg                 _zz_49;
  reg                 _zz_50;
  reg                 _zz_51;
  reg                 _zz_52;
  reg                 _zz_53;
  reg                 _zz_54;
  reg                 _zz_55;
  reg                 _zz_56;
  reg                 _zz_57;
  reg                 _zz_58;
  reg                 _zz_59;
  reg                 _zz_60;
  reg                 _zz_61;
  reg                 _zz_62;
  reg                 _zz_63;
  reg                 _zz_64;
  wire                banks_0_dmaHit;
  wire                banks_0_plluHit;
  wire                banks_0_rvHit;
  reg        [7:0]    banks_0_rvStarveCtr;
  wire                banks_0_forceRvGrant;
  wire                banks_0_plluGrant;
  wire                banks_0_rvGrant;
  wire                when_L2Sram_l106;
  reg        [13:0]   banks_0_sramAddr;
  reg                 banks_0_sramWrEn;
  reg        [127:0]  banks_0_sramWrData;
  reg        [15:0]   banks_0_sramWrMask;
  reg                 banks_0_sramUseMask;
  wire       [127:0]  banks_0_rdData;
  wire                banks_1_dmaHit;
  wire                banks_1_plluHit;
  wire                banks_1_rvHit;
  reg        [7:0]    banks_1_rvStarveCtr;
  wire                banks_1_forceRvGrant;
  wire                banks_1_plluGrant;
  wire                banks_1_rvGrant;
  wire                when_L2Sram_l106_1;
  reg        [13:0]   banks_1_sramAddr;
  reg                 banks_1_sramWrEn;
  reg        [127:0]  banks_1_sramWrData;
  reg        [15:0]   banks_1_sramWrMask;
  reg                 banks_1_sramUseMask;
  wire       [127:0]  banks_1_rdData;
  wire                banks_2_dmaHit;
  wire                banks_2_plluHit;
  wire                banks_2_rvHit;
  reg        [7:0]    banks_2_rvStarveCtr;
  wire                banks_2_forceRvGrant;
  wire                banks_2_plluGrant;
  wire                banks_2_rvGrant;
  wire                when_L2Sram_l106_2;
  reg        [13:0]   banks_2_sramAddr;
  reg                 banks_2_sramWrEn;
  reg        [127:0]  banks_2_sramWrData;
  reg        [15:0]   banks_2_sramWrMask;
  reg                 banks_2_sramUseMask;
  wire       [127:0]  banks_2_rdData;
  wire                banks_3_dmaHit;
  wire                banks_3_plluHit;
  wire                banks_3_rvHit;
  reg        [7:0]    banks_3_rvStarveCtr;
  wire                banks_3_forceRvGrant;
  wire                banks_3_plluGrant;
  wire                banks_3_rvGrant;
  wire                when_L2Sram_l106_3;
  reg        [13:0]   banks_3_sramAddr;
  reg                 banks_3_sramWrEn;
  reg        [127:0]  banks_3_sramWrData;
  reg        [15:0]   banks_3_sramWrMask;
  reg                 banks_3_sramUseMask;
  wire       [127:0]  banks_3_rdData;
  wire                banks_4_dmaHit;
  wire                banks_4_plluHit;
  wire                banks_4_rvHit;
  reg        [7:0]    banks_4_rvStarveCtr;
  wire                banks_4_forceRvGrant;
  wire                banks_4_plluGrant;
  wire                banks_4_rvGrant;
  wire                when_L2Sram_l106_4;
  reg        [13:0]   banks_4_sramAddr;
  reg                 banks_4_sramWrEn;
  reg        [127:0]  banks_4_sramWrData;
  reg        [15:0]   banks_4_sramWrMask;
  reg                 banks_4_sramUseMask;
  wire       [127:0]  banks_4_rdData;
  wire                banks_5_dmaHit;
  wire                banks_5_plluHit;
  wire                banks_5_rvHit;
  reg        [7:0]    banks_5_rvStarveCtr;
  wire                banks_5_forceRvGrant;
  wire                banks_5_plluGrant;
  wire                banks_5_rvGrant;
  wire                when_L2Sram_l106_5;
  reg        [13:0]   banks_5_sramAddr;
  reg                 banks_5_sramWrEn;
  reg        [127:0]  banks_5_sramWrData;
  reg        [15:0]   banks_5_sramWrMask;
  reg                 banks_5_sramUseMask;
  wire       [127:0]  banks_5_rdData;
  wire                banks_6_dmaHit;
  wire                banks_6_plluHit;
  wire                banks_6_rvHit;
  reg        [7:0]    banks_6_rvStarveCtr;
  wire                banks_6_forceRvGrant;
  wire                banks_6_plluGrant;
  wire                banks_6_rvGrant;
  wire                when_L2Sram_l106_6;
  reg        [13:0]   banks_6_sramAddr;
  reg                 banks_6_sramWrEn;
  reg        [127:0]  banks_6_sramWrData;
  reg        [15:0]   banks_6_sramWrMask;
  reg                 banks_6_sramUseMask;
  wire       [127:0]  banks_6_rdData;
  wire                banks_7_dmaHit;
  wire                banks_7_plluHit;
  wire                banks_7_rvHit;
  reg        [7:0]    banks_7_rvStarveCtr;
  wire                banks_7_forceRvGrant;
  wire                banks_7_plluGrant;
  wire                banks_7_rvGrant;
  wire                when_L2Sram_l106_7;
  reg        [13:0]   banks_7_sramAddr;
  reg                 banks_7_sramWrEn;
  reg        [127:0]  banks_7_sramWrData;
  reg        [15:0]   banks_7_sramWrMask;
  reg                 banks_7_sramUseMask;
  wire       [127:0]  banks_7_rdData;
  wire                banks_8_dmaHit;
  wire                banks_8_plluHit;
  wire                banks_8_rvHit;
  reg        [7:0]    banks_8_rvStarveCtr;
  wire                banks_8_forceRvGrant;
  wire                banks_8_plluGrant;
  wire                banks_8_rvGrant;
  wire                when_L2Sram_l106_8;
  reg        [13:0]   banks_8_sramAddr;
  reg                 banks_8_sramWrEn;
  reg        [127:0]  banks_8_sramWrData;
  reg        [15:0]   banks_8_sramWrMask;
  reg                 banks_8_sramUseMask;
  wire       [127:0]  banks_8_rdData;
  wire                banks_9_dmaHit;
  wire                banks_9_plluHit;
  wire                banks_9_rvHit;
  reg        [7:0]    banks_9_rvStarveCtr;
  wire                banks_9_forceRvGrant;
  wire                banks_9_plluGrant;
  wire                banks_9_rvGrant;
  wire                when_L2Sram_l106_9;
  reg        [13:0]   banks_9_sramAddr;
  reg                 banks_9_sramWrEn;
  reg        [127:0]  banks_9_sramWrData;
  reg        [15:0]   banks_9_sramWrMask;
  reg                 banks_9_sramUseMask;
  wire       [127:0]  banks_9_rdData;
  wire                banks_10_dmaHit;
  wire                banks_10_plluHit;
  wire                banks_10_rvHit;
  reg        [7:0]    banks_10_rvStarveCtr;
  wire                banks_10_forceRvGrant;
  wire                banks_10_plluGrant;
  wire                banks_10_rvGrant;
  wire                when_L2Sram_l106_10;
  reg        [13:0]   banks_10_sramAddr;
  reg                 banks_10_sramWrEn;
  reg        [127:0]  banks_10_sramWrData;
  reg        [15:0]   banks_10_sramWrMask;
  reg                 banks_10_sramUseMask;
  wire       [127:0]  banks_10_rdData;
  wire                banks_11_dmaHit;
  wire                banks_11_plluHit;
  wire                banks_11_rvHit;
  reg        [7:0]    banks_11_rvStarveCtr;
  wire                banks_11_forceRvGrant;
  wire                banks_11_plluGrant;
  wire                banks_11_rvGrant;
  wire                when_L2Sram_l106_11;
  reg        [13:0]   banks_11_sramAddr;
  reg                 banks_11_sramWrEn;
  reg        [127:0]  banks_11_sramWrData;
  reg        [15:0]   banks_11_sramWrMask;
  reg                 banks_11_sramUseMask;
  wire       [127:0]  banks_11_rdData;
  wire                banks_12_dmaHit;
  wire                banks_12_plluHit;
  wire                banks_12_rvHit;
  reg        [7:0]    banks_12_rvStarveCtr;
  wire                banks_12_forceRvGrant;
  wire                banks_12_plluGrant;
  wire                banks_12_rvGrant;
  wire                when_L2Sram_l106_12;
  reg        [13:0]   banks_12_sramAddr;
  reg                 banks_12_sramWrEn;
  reg        [127:0]  banks_12_sramWrData;
  reg        [15:0]   banks_12_sramWrMask;
  reg                 banks_12_sramUseMask;
  wire       [127:0]  banks_12_rdData;
  wire                banks_13_dmaHit;
  wire                banks_13_plluHit;
  wire                banks_13_rvHit;
  reg        [7:0]    banks_13_rvStarveCtr;
  wire                banks_13_forceRvGrant;
  wire                banks_13_plluGrant;
  wire                banks_13_rvGrant;
  wire                when_L2Sram_l106_13;
  reg        [13:0]   banks_13_sramAddr;
  reg                 banks_13_sramWrEn;
  reg        [127:0]  banks_13_sramWrData;
  reg        [15:0]   banks_13_sramWrMask;
  reg                 banks_13_sramUseMask;
  wire       [127:0]  banks_13_rdData;
  wire                banks_14_dmaHit;
  wire                banks_14_plluHit;
  wire                banks_14_rvHit;
  reg        [7:0]    banks_14_rvStarveCtr;
  wire                banks_14_forceRvGrant;
  wire                banks_14_plluGrant;
  wire                banks_14_rvGrant;
  wire                when_L2Sram_l106_14;
  reg        [13:0]   banks_14_sramAddr;
  reg                 banks_14_sramWrEn;
  reg        [127:0]  banks_14_sramWrData;
  reg        [15:0]   banks_14_sramWrMask;
  reg                 banks_14_sramUseMask;
  wire       [127:0]  banks_14_rdData;
  wire                banks_15_dmaHit;
  wire                banks_15_plluHit;
  wire                banks_15_rvHit;
  reg        [7:0]    banks_15_rvStarveCtr;
  wire                banks_15_forceRvGrant;
  wire                banks_15_plluGrant;
  wire                banks_15_rvGrant;
  wire                when_L2Sram_l106_15;
  reg        [13:0]   banks_15_sramAddr;
  reg                 banks_15_sramWrEn;
  reg        [127:0]  banks_15_sramWrData;
  reg        [15:0]   banks_15_sramWrMask;
  reg                 banks_15_sramUseMask;
  wire       [127:0]  banks_15_rdData;
  wire                banks_16_dmaHit;
  wire                banks_16_plluHit;
  wire                banks_16_rvHit;
  reg        [7:0]    banks_16_rvStarveCtr;
  wire                banks_16_forceRvGrant;
  wire                banks_16_plluGrant;
  wire                banks_16_rvGrant;
  wire                when_L2Sram_l106_16;
  reg        [13:0]   banks_16_sramAddr;
  reg                 banks_16_sramWrEn;
  reg        [127:0]  banks_16_sramWrData;
  reg        [15:0]   banks_16_sramWrMask;
  reg                 banks_16_sramUseMask;
  wire       [127:0]  banks_16_rdData;
  wire                banks_17_dmaHit;
  wire                banks_17_plluHit;
  wire                banks_17_rvHit;
  reg        [7:0]    banks_17_rvStarveCtr;
  wire                banks_17_forceRvGrant;
  wire                banks_17_plluGrant;
  wire                banks_17_rvGrant;
  wire                when_L2Sram_l106_17;
  reg        [13:0]   banks_17_sramAddr;
  reg                 banks_17_sramWrEn;
  reg        [127:0]  banks_17_sramWrData;
  reg        [15:0]   banks_17_sramWrMask;
  reg                 banks_17_sramUseMask;
  wire       [127:0]  banks_17_rdData;
  wire                banks_18_dmaHit;
  wire                banks_18_plluHit;
  wire                banks_18_rvHit;
  reg        [7:0]    banks_18_rvStarveCtr;
  wire                banks_18_forceRvGrant;
  wire                banks_18_plluGrant;
  wire                banks_18_rvGrant;
  wire                when_L2Sram_l106_18;
  reg        [13:0]   banks_18_sramAddr;
  reg                 banks_18_sramWrEn;
  reg        [127:0]  banks_18_sramWrData;
  reg        [15:0]   banks_18_sramWrMask;
  reg                 banks_18_sramUseMask;
  wire       [127:0]  banks_18_rdData;
  wire                banks_19_dmaHit;
  wire                banks_19_plluHit;
  wire                banks_19_rvHit;
  reg        [7:0]    banks_19_rvStarveCtr;
  wire                banks_19_forceRvGrant;
  wire                banks_19_plluGrant;
  wire                banks_19_rvGrant;
  wire                when_L2Sram_l106_19;
  reg        [13:0]   banks_19_sramAddr;
  reg                 banks_19_sramWrEn;
  reg        [127:0]  banks_19_sramWrData;
  reg        [15:0]   banks_19_sramWrMask;
  reg                 banks_19_sramUseMask;
  wire       [127:0]  banks_19_rdData;
  wire                banks_20_dmaHit;
  wire                banks_20_plluHit;
  wire                banks_20_rvHit;
  reg        [7:0]    banks_20_rvStarveCtr;
  wire                banks_20_forceRvGrant;
  wire                banks_20_plluGrant;
  wire                banks_20_rvGrant;
  wire                when_L2Sram_l106_20;
  reg        [13:0]   banks_20_sramAddr;
  reg                 banks_20_sramWrEn;
  reg        [127:0]  banks_20_sramWrData;
  reg        [15:0]   banks_20_sramWrMask;
  reg                 banks_20_sramUseMask;
  wire       [127:0]  banks_20_rdData;
  wire                banks_21_dmaHit;
  wire                banks_21_plluHit;
  wire                banks_21_rvHit;
  reg        [7:0]    banks_21_rvStarveCtr;
  wire                banks_21_forceRvGrant;
  wire                banks_21_plluGrant;
  wire                banks_21_rvGrant;
  wire                when_L2Sram_l106_21;
  reg        [13:0]   banks_21_sramAddr;
  reg                 banks_21_sramWrEn;
  reg        [127:0]  banks_21_sramWrData;
  reg        [15:0]   banks_21_sramWrMask;
  reg                 banks_21_sramUseMask;
  wire       [127:0]  banks_21_rdData;
  wire                banks_22_dmaHit;
  wire                banks_22_plluHit;
  wire                banks_22_rvHit;
  reg        [7:0]    banks_22_rvStarveCtr;
  wire                banks_22_forceRvGrant;
  wire                banks_22_plluGrant;
  wire                banks_22_rvGrant;
  wire                when_L2Sram_l106_22;
  reg        [13:0]   banks_22_sramAddr;
  reg                 banks_22_sramWrEn;
  reg        [127:0]  banks_22_sramWrData;
  reg        [15:0]   banks_22_sramWrMask;
  reg                 banks_22_sramUseMask;
  wire       [127:0]  banks_22_rdData;
  wire                banks_23_dmaHit;
  wire                banks_23_plluHit;
  wire                banks_23_rvHit;
  reg        [7:0]    banks_23_rvStarveCtr;
  wire                banks_23_forceRvGrant;
  wire                banks_23_plluGrant;
  wire                banks_23_rvGrant;
  wire                when_L2Sram_l106_23;
  reg        [13:0]   banks_23_sramAddr;
  reg                 banks_23_sramWrEn;
  reg        [127:0]  banks_23_sramWrData;
  reg        [15:0]   banks_23_sramWrMask;
  reg                 banks_23_sramUseMask;
  wire       [127:0]  banks_23_rdData;
  wire                banks_24_dmaHit;
  wire                banks_24_plluHit;
  wire                banks_24_rvHit;
  reg        [7:0]    banks_24_rvStarveCtr;
  wire                banks_24_forceRvGrant;
  wire                banks_24_plluGrant;
  wire                banks_24_rvGrant;
  wire                when_L2Sram_l106_24;
  reg        [13:0]   banks_24_sramAddr;
  reg                 banks_24_sramWrEn;
  reg        [127:0]  banks_24_sramWrData;
  reg        [15:0]   banks_24_sramWrMask;
  reg                 banks_24_sramUseMask;
  wire       [127:0]  banks_24_rdData;
  wire                banks_25_dmaHit;
  wire                banks_25_plluHit;
  wire                banks_25_rvHit;
  reg        [7:0]    banks_25_rvStarveCtr;
  wire                banks_25_forceRvGrant;
  wire                banks_25_plluGrant;
  wire                banks_25_rvGrant;
  wire                when_L2Sram_l106_25;
  reg        [13:0]   banks_25_sramAddr;
  reg                 banks_25_sramWrEn;
  reg        [127:0]  banks_25_sramWrData;
  reg        [15:0]   banks_25_sramWrMask;
  reg                 banks_25_sramUseMask;
  wire       [127:0]  banks_25_rdData;
  wire                banks_26_dmaHit;
  wire                banks_26_plluHit;
  wire                banks_26_rvHit;
  reg        [7:0]    banks_26_rvStarveCtr;
  wire                banks_26_forceRvGrant;
  wire                banks_26_plluGrant;
  wire                banks_26_rvGrant;
  wire                when_L2Sram_l106_26;
  reg        [13:0]   banks_26_sramAddr;
  reg                 banks_26_sramWrEn;
  reg        [127:0]  banks_26_sramWrData;
  reg        [15:0]   banks_26_sramWrMask;
  reg                 banks_26_sramUseMask;
  wire       [127:0]  banks_26_rdData;
  wire                banks_27_dmaHit;
  wire                banks_27_plluHit;
  wire                banks_27_rvHit;
  reg        [7:0]    banks_27_rvStarveCtr;
  wire                banks_27_forceRvGrant;
  wire                banks_27_plluGrant;
  wire                banks_27_rvGrant;
  wire                when_L2Sram_l106_27;
  reg        [13:0]   banks_27_sramAddr;
  reg                 banks_27_sramWrEn;
  reg        [127:0]  banks_27_sramWrData;
  reg        [15:0]   banks_27_sramWrMask;
  reg                 banks_27_sramUseMask;
  wire       [127:0]  banks_27_rdData;
  wire                banks_28_dmaHit;
  wire                banks_28_plluHit;
  wire                banks_28_rvHit;
  reg        [7:0]    banks_28_rvStarveCtr;
  wire                banks_28_forceRvGrant;
  wire                banks_28_plluGrant;
  wire                banks_28_rvGrant;
  wire                when_L2Sram_l106_28;
  reg        [13:0]   banks_28_sramAddr;
  reg                 banks_28_sramWrEn;
  reg        [127:0]  banks_28_sramWrData;
  reg        [15:0]   banks_28_sramWrMask;
  reg                 banks_28_sramUseMask;
  wire       [127:0]  banks_28_rdData;
  wire                banks_29_dmaHit;
  wire                banks_29_plluHit;
  wire                banks_29_rvHit;
  reg        [7:0]    banks_29_rvStarveCtr;
  wire                banks_29_forceRvGrant;
  wire                banks_29_plluGrant;
  wire                banks_29_rvGrant;
  wire                when_L2Sram_l106_29;
  reg        [13:0]   banks_29_sramAddr;
  reg                 banks_29_sramWrEn;
  reg        [127:0]  banks_29_sramWrData;
  reg        [15:0]   banks_29_sramWrMask;
  reg                 banks_29_sramUseMask;
  wire       [127:0]  banks_29_rdData;
  wire                banks_30_dmaHit;
  wire                banks_30_plluHit;
  wire                banks_30_rvHit;
  reg        [7:0]    banks_30_rvStarveCtr;
  wire                banks_30_forceRvGrant;
  wire                banks_30_plluGrant;
  wire                banks_30_rvGrant;
  wire                when_L2Sram_l106_30;
  reg        [13:0]   banks_30_sramAddr;
  reg                 banks_30_sramWrEn;
  reg        [127:0]  banks_30_sramWrData;
  reg        [15:0]   banks_30_sramWrMask;
  reg                 banks_30_sramUseMask;
  wire       [127:0]  banks_30_rdData;
  wire                banks_31_dmaHit;
  wire                banks_31_plluHit;
  wire                banks_31_rvHit;
  reg        [7:0]    banks_31_rvStarveCtr;
  wire                banks_31_forceRvGrant;
  wire                banks_31_plluGrant;
  wire                banks_31_rvGrant;
  wire                when_L2Sram_l106_31;
  reg        [13:0]   banks_31_sramAddr;
  reg                 banks_31_sramWrEn;
  reg        [127:0]  banks_31_sramWrData;
  reg        [15:0]   banks_31_sramWrMask;
  reg                 banks_31_sramUseMask;
  wire       [127:0]  banks_31_rdData;
  wire       [4:0]    _zz_when_L2Sram_l178;
  wire       [4:0]    _zz_when_L2Sram_l181;
  wire       [4:0]    _zz_when_L2Sram_l184;
  wire                when_L2Sram_l178;
  wire                when_L2Sram_l181;
  wire                when_L2Sram_l184;
  wire                when_L2Sram_l178_1;
  wire                when_L2Sram_l181_1;
  wire                when_L2Sram_l184_1;
  wire                when_L2Sram_l178_2;
  wire                when_L2Sram_l181_2;
  wire                when_L2Sram_l184_2;
  wire                when_L2Sram_l178_3;
  wire                when_L2Sram_l181_3;
  wire                when_L2Sram_l184_3;
  wire                when_L2Sram_l178_4;
  wire                when_L2Sram_l181_4;
  wire                when_L2Sram_l184_4;
  wire                when_L2Sram_l178_5;
  wire                when_L2Sram_l181_5;
  wire                when_L2Sram_l184_5;
  wire                when_L2Sram_l178_6;
  wire                when_L2Sram_l181_6;
  wire                when_L2Sram_l184_6;
  wire                when_L2Sram_l178_7;
  wire                when_L2Sram_l181_7;
  wire                when_L2Sram_l184_7;
  wire                when_L2Sram_l178_8;
  wire                when_L2Sram_l181_8;
  wire                when_L2Sram_l184_8;
  wire                when_L2Sram_l178_9;
  wire                when_L2Sram_l181_9;
  wire                when_L2Sram_l184_9;
  wire                when_L2Sram_l178_10;
  wire                when_L2Sram_l181_10;
  wire                when_L2Sram_l184_10;
  wire                when_L2Sram_l178_11;
  wire                when_L2Sram_l181_11;
  wire                when_L2Sram_l184_11;
  wire                when_L2Sram_l178_12;
  wire                when_L2Sram_l181_12;
  wire                when_L2Sram_l184_12;
  wire                when_L2Sram_l178_13;
  wire                when_L2Sram_l181_13;
  wire                when_L2Sram_l184_13;
  wire                when_L2Sram_l178_14;
  wire                when_L2Sram_l181_14;
  wire                when_L2Sram_l184_14;
  wire                when_L2Sram_l178_15;
  wire                when_L2Sram_l181_15;
  wire                when_L2Sram_l184_15;
  wire                when_L2Sram_l178_16;
  wire                when_L2Sram_l181_16;
  wire                when_L2Sram_l184_16;
  wire                when_L2Sram_l178_17;
  wire                when_L2Sram_l181_17;
  wire                when_L2Sram_l184_17;
  wire                when_L2Sram_l178_18;
  wire                when_L2Sram_l181_18;
  wire                when_L2Sram_l184_18;
  wire                when_L2Sram_l178_19;
  wire                when_L2Sram_l181_19;
  wire                when_L2Sram_l184_19;
  wire                when_L2Sram_l178_20;
  wire                when_L2Sram_l181_20;
  wire                when_L2Sram_l184_20;
  wire                when_L2Sram_l178_21;
  wire                when_L2Sram_l181_21;
  wire                when_L2Sram_l184_21;
  wire                when_L2Sram_l178_22;
  wire                when_L2Sram_l181_22;
  wire                when_L2Sram_l184_22;
  wire                when_L2Sram_l178_23;
  wire                when_L2Sram_l181_23;
  wire                when_L2Sram_l184_23;
  wire                when_L2Sram_l178_24;
  wire                when_L2Sram_l181_24;
  wire                when_L2Sram_l184_24;
  wire                when_L2Sram_l178_25;
  wire                when_L2Sram_l181_25;
  wire                when_L2Sram_l184_25;
  wire                when_L2Sram_l178_26;
  wire                when_L2Sram_l181_26;
  wire                when_L2Sram_l184_26;
  wire                when_L2Sram_l178_27;
  wire                when_L2Sram_l181_27;
  wire                when_L2Sram_l184_27;
  wire                when_L2Sram_l178_28;
  wire                when_L2Sram_l181_28;
  wire                when_L2Sram_l184_28;
  wire                when_L2Sram_l178_29;
  wire                when_L2Sram_l181_29;
  wire                when_L2Sram_l184_29;
  wire                when_L2Sram_l178_30;
  wire                when_L2Sram_l181_30;
  wire                when_L2Sram_l184_30;
  wire                when_L2Sram_l178_31;
  wire                when_L2Sram_l181_31;
  wire                when_L2Sram_l184_31;
  reg        [4:0]    _zz_when_L2Sram_l210;
  reg        [4:0]    _zz_when_L2Sram_l213;
  reg        [4:0]    _zz_when_L2Sram_l216;
  wire                when_L2Sram_l210;
  wire                when_L2Sram_l213;
  wire                when_L2Sram_l216;
  wire                when_L2Sram_l210_1;
  wire                when_L2Sram_l213_1;
  wire                when_L2Sram_l216_1;
  wire                when_L2Sram_l210_2;
  wire                when_L2Sram_l213_2;
  wire                when_L2Sram_l216_2;
  wire                when_L2Sram_l210_3;
  wire                when_L2Sram_l213_3;
  wire                when_L2Sram_l216_3;
  wire                when_L2Sram_l210_4;
  wire                when_L2Sram_l213_4;
  wire                when_L2Sram_l216_4;
  wire                when_L2Sram_l210_5;
  wire                when_L2Sram_l213_5;
  wire                when_L2Sram_l216_5;
  wire                when_L2Sram_l210_6;
  wire                when_L2Sram_l213_6;
  wire                when_L2Sram_l216_6;
  wire                when_L2Sram_l210_7;
  wire                when_L2Sram_l213_7;
  wire                when_L2Sram_l216_7;
  wire                when_L2Sram_l210_8;
  wire                when_L2Sram_l213_8;
  wire                when_L2Sram_l216_8;
  wire                when_L2Sram_l210_9;
  wire                when_L2Sram_l213_9;
  wire                when_L2Sram_l216_9;
  wire                when_L2Sram_l210_10;
  wire                when_L2Sram_l213_10;
  wire                when_L2Sram_l216_10;
  wire                when_L2Sram_l210_11;
  wire                when_L2Sram_l213_11;
  wire                when_L2Sram_l216_11;
  wire                when_L2Sram_l210_12;
  wire                when_L2Sram_l213_12;
  wire                when_L2Sram_l216_12;
  wire                when_L2Sram_l210_13;
  wire                when_L2Sram_l213_13;
  wire                when_L2Sram_l216_13;
  wire                when_L2Sram_l210_14;
  wire                when_L2Sram_l213_14;
  wire                when_L2Sram_l216_14;
  wire                when_L2Sram_l210_15;
  wire                when_L2Sram_l213_15;
  wire                when_L2Sram_l216_15;
  wire                when_L2Sram_l210_16;
  wire                when_L2Sram_l213_16;
  wire                when_L2Sram_l216_16;
  wire                when_L2Sram_l210_17;
  wire                when_L2Sram_l213_17;
  wire                when_L2Sram_l216_17;
  wire                when_L2Sram_l210_18;
  wire                when_L2Sram_l213_18;
  wire                when_L2Sram_l216_18;
  wire                when_L2Sram_l210_19;
  wire                when_L2Sram_l213_19;
  wire                when_L2Sram_l216_19;
  wire                when_L2Sram_l210_20;
  wire                when_L2Sram_l213_20;
  wire                when_L2Sram_l216_20;
  wire                when_L2Sram_l210_21;
  wire                when_L2Sram_l213_21;
  wire                when_L2Sram_l216_21;
  wire                when_L2Sram_l210_22;
  wire                when_L2Sram_l213_22;
  wire                when_L2Sram_l216_22;
  wire                when_L2Sram_l210_23;
  wire                when_L2Sram_l213_23;
  wire                when_L2Sram_l216_23;
  wire                when_L2Sram_l210_24;
  wire                when_L2Sram_l213_24;
  wire                when_L2Sram_l216_24;
  wire                when_L2Sram_l210_25;
  wire                when_L2Sram_l213_25;
  wire                when_L2Sram_l216_25;
  wire                when_L2Sram_l210_26;
  wire                when_L2Sram_l213_26;
  wire                when_L2Sram_l216_26;
  wire                when_L2Sram_l210_27;
  wire                when_L2Sram_l213_27;
  wire                when_L2Sram_l216_27;
  wire                when_L2Sram_l210_28;
  wire                when_L2Sram_l213_28;
  wire                when_L2Sram_l216_28;
  wire                when_L2Sram_l210_29;
  wire                when_L2Sram_l213_29;
  wire                when_L2Sram_l216_29;
  wire                when_L2Sram_l210_30;
  wire                when_L2Sram_l213_30;
  wire                when_L2Sram_l216_30;
  wire                when_L2Sram_l210_31;
  wire                when_L2Sram_l213_31;
  wire                when_L2Sram_l216_31;
  reg [7:0] banks_0_mem_symbol0 [0:16383];
  reg [7:0] banks_0_mem_symbol1 [0:16383];
  reg [7:0] banks_0_mem_symbol2 [0:16383];
  reg [7:0] banks_0_mem_symbol3 [0:16383];
  reg [7:0] banks_0_mem_symbol4 [0:16383];
  reg [7:0] banks_0_mem_symbol5 [0:16383];
  reg [7:0] banks_0_mem_symbol6 [0:16383];
  reg [7:0] banks_0_mem_symbol7 [0:16383];
  reg [7:0] banks_0_mem_symbol8 [0:16383];
  reg [7:0] banks_0_mem_symbol9 [0:16383];
  reg [7:0] banks_0_mem_symbol10 [0:16383];
  reg [7:0] banks_0_mem_symbol11 [0:16383];
  reg [7:0] banks_0_mem_symbol12 [0:16383];
  reg [7:0] banks_0_mem_symbol13 [0:16383];
  reg [7:0] banks_0_mem_symbol14 [0:16383];
  reg [7:0] banks_0_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_0_memsymbol_read;
  reg [7:0] _zz_banks_0_memsymbol_read_1;
  reg [7:0] _zz_banks_0_memsymbol_read_2;
  reg [7:0] _zz_banks_0_memsymbol_read_3;
  reg [7:0] _zz_banks_0_memsymbol_read_4;
  reg [7:0] _zz_banks_0_memsymbol_read_5;
  reg [7:0] _zz_banks_0_memsymbol_read_6;
  reg [7:0] _zz_banks_0_memsymbol_read_7;
  reg [7:0] _zz_banks_0_memsymbol_read_8;
  reg [7:0] _zz_banks_0_memsymbol_read_9;
  reg [7:0] _zz_banks_0_memsymbol_read_10;
  reg [7:0] _zz_banks_0_memsymbol_read_11;
  reg [7:0] _zz_banks_0_memsymbol_read_12;
  reg [7:0] _zz_banks_0_memsymbol_read_13;
  reg [7:0] _zz_banks_0_memsymbol_read_14;
  reg [7:0] _zz_banks_0_memsymbol_read_15;
  reg [7:0] banks_1_mem_symbol0 [0:16383];
  reg [7:0] banks_1_mem_symbol1 [0:16383];
  reg [7:0] banks_1_mem_symbol2 [0:16383];
  reg [7:0] banks_1_mem_symbol3 [0:16383];
  reg [7:0] banks_1_mem_symbol4 [0:16383];
  reg [7:0] banks_1_mem_symbol5 [0:16383];
  reg [7:0] banks_1_mem_symbol6 [0:16383];
  reg [7:0] banks_1_mem_symbol7 [0:16383];
  reg [7:0] banks_1_mem_symbol8 [0:16383];
  reg [7:0] banks_1_mem_symbol9 [0:16383];
  reg [7:0] banks_1_mem_symbol10 [0:16383];
  reg [7:0] banks_1_mem_symbol11 [0:16383];
  reg [7:0] banks_1_mem_symbol12 [0:16383];
  reg [7:0] banks_1_mem_symbol13 [0:16383];
  reg [7:0] banks_1_mem_symbol14 [0:16383];
  reg [7:0] banks_1_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_1_memsymbol_read;
  reg [7:0] _zz_banks_1_memsymbol_read_1;
  reg [7:0] _zz_banks_1_memsymbol_read_2;
  reg [7:0] _zz_banks_1_memsymbol_read_3;
  reg [7:0] _zz_banks_1_memsymbol_read_4;
  reg [7:0] _zz_banks_1_memsymbol_read_5;
  reg [7:0] _zz_banks_1_memsymbol_read_6;
  reg [7:0] _zz_banks_1_memsymbol_read_7;
  reg [7:0] _zz_banks_1_memsymbol_read_8;
  reg [7:0] _zz_banks_1_memsymbol_read_9;
  reg [7:0] _zz_banks_1_memsymbol_read_10;
  reg [7:0] _zz_banks_1_memsymbol_read_11;
  reg [7:0] _zz_banks_1_memsymbol_read_12;
  reg [7:0] _zz_banks_1_memsymbol_read_13;
  reg [7:0] _zz_banks_1_memsymbol_read_14;
  reg [7:0] _zz_banks_1_memsymbol_read_15;
  reg [7:0] banks_2_mem_symbol0 [0:16383];
  reg [7:0] banks_2_mem_symbol1 [0:16383];
  reg [7:0] banks_2_mem_symbol2 [0:16383];
  reg [7:0] banks_2_mem_symbol3 [0:16383];
  reg [7:0] banks_2_mem_symbol4 [0:16383];
  reg [7:0] banks_2_mem_symbol5 [0:16383];
  reg [7:0] banks_2_mem_symbol6 [0:16383];
  reg [7:0] banks_2_mem_symbol7 [0:16383];
  reg [7:0] banks_2_mem_symbol8 [0:16383];
  reg [7:0] banks_2_mem_symbol9 [0:16383];
  reg [7:0] banks_2_mem_symbol10 [0:16383];
  reg [7:0] banks_2_mem_symbol11 [0:16383];
  reg [7:0] banks_2_mem_symbol12 [0:16383];
  reg [7:0] banks_2_mem_symbol13 [0:16383];
  reg [7:0] banks_2_mem_symbol14 [0:16383];
  reg [7:0] banks_2_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_2_memsymbol_read;
  reg [7:0] _zz_banks_2_memsymbol_read_1;
  reg [7:0] _zz_banks_2_memsymbol_read_2;
  reg [7:0] _zz_banks_2_memsymbol_read_3;
  reg [7:0] _zz_banks_2_memsymbol_read_4;
  reg [7:0] _zz_banks_2_memsymbol_read_5;
  reg [7:0] _zz_banks_2_memsymbol_read_6;
  reg [7:0] _zz_banks_2_memsymbol_read_7;
  reg [7:0] _zz_banks_2_memsymbol_read_8;
  reg [7:0] _zz_banks_2_memsymbol_read_9;
  reg [7:0] _zz_banks_2_memsymbol_read_10;
  reg [7:0] _zz_banks_2_memsymbol_read_11;
  reg [7:0] _zz_banks_2_memsymbol_read_12;
  reg [7:0] _zz_banks_2_memsymbol_read_13;
  reg [7:0] _zz_banks_2_memsymbol_read_14;
  reg [7:0] _zz_banks_2_memsymbol_read_15;
  reg [7:0] banks_3_mem_symbol0 [0:16383];
  reg [7:0] banks_3_mem_symbol1 [0:16383];
  reg [7:0] banks_3_mem_symbol2 [0:16383];
  reg [7:0] banks_3_mem_symbol3 [0:16383];
  reg [7:0] banks_3_mem_symbol4 [0:16383];
  reg [7:0] banks_3_mem_symbol5 [0:16383];
  reg [7:0] banks_3_mem_symbol6 [0:16383];
  reg [7:0] banks_3_mem_symbol7 [0:16383];
  reg [7:0] banks_3_mem_symbol8 [0:16383];
  reg [7:0] banks_3_mem_symbol9 [0:16383];
  reg [7:0] banks_3_mem_symbol10 [0:16383];
  reg [7:0] banks_3_mem_symbol11 [0:16383];
  reg [7:0] banks_3_mem_symbol12 [0:16383];
  reg [7:0] banks_3_mem_symbol13 [0:16383];
  reg [7:0] banks_3_mem_symbol14 [0:16383];
  reg [7:0] banks_3_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_3_memsymbol_read;
  reg [7:0] _zz_banks_3_memsymbol_read_1;
  reg [7:0] _zz_banks_3_memsymbol_read_2;
  reg [7:0] _zz_banks_3_memsymbol_read_3;
  reg [7:0] _zz_banks_3_memsymbol_read_4;
  reg [7:0] _zz_banks_3_memsymbol_read_5;
  reg [7:0] _zz_banks_3_memsymbol_read_6;
  reg [7:0] _zz_banks_3_memsymbol_read_7;
  reg [7:0] _zz_banks_3_memsymbol_read_8;
  reg [7:0] _zz_banks_3_memsymbol_read_9;
  reg [7:0] _zz_banks_3_memsymbol_read_10;
  reg [7:0] _zz_banks_3_memsymbol_read_11;
  reg [7:0] _zz_banks_3_memsymbol_read_12;
  reg [7:0] _zz_banks_3_memsymbol_read_13;
  reg [7:0] _zz_banks_3_memsymbol_read_14;
  reg [7:0] _zz_banks_3_memsymbol_read_15;
  reg [7:0] banks_4_mem_symbol0 [0:16383];
  reg [7:0] banks_4_mem_symbol1 [0:16383];
  reg [7:0] banks_4_mem_symbol2 [0:16383];
  reg [7:0] banks_4_mem_symbol3 [0:16383];
  reg [7:0] banks_4_mem_symbol4 [0:16383];
  reg [7:0] banks_4_mem_symbol5 [0:16383];
  reg [7:0] banks_4_mem_symbol6 [0:16383];
  reg [7:0] banks_4_mem_symbol7 [0:16383];
  reg [7:0] banks_4_mem_symbol8 [0:16383];
  reg [7:0] banks_4_mem_symbol9 [0:16383];
  reg [7:0] banks_4_mem_symbol10 [0:16383];
  reg [7:0] banks_4_mem_symbol11 [0:16383];
  reg [7:0] banks_4_mem_symbol12 [0:16383];
  reg [7:0] banks_4_mem_symbol13 [0:16383];
  reg [7:0] banks_4_mem_symbol14 [0:16383];
  reg [7:0] banks_4_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_4_memsymbol_read;
  reg [7:0] _zz_banks_4_memsymbol_read_1;
  reg [7:0] _zz_banks_4_memsymbol_read_2;
  reg [7:0] _zz_banks_4_memsymbol_read_3;
  reg [7:0] _zz_banks_4_memsymbol_read_4;
  reg [7:0] _zz_banks_4_memsymbol_read_5;
  reg [7:0] _zz_banks_4_memsymbol_read_6;
  reg [7:0] _zz_banks_4_memsymbol_read_7;
  reg [7:0] _zz_banks_4_memsymbol_read_8;
  reg [7:0] _zz_banks_4_memsymbol_read_9;
  reg [7:0] _zz_banks_4_memsymbol_read_10;
  reg [7:0] _zz_banks_4_memsymbol_read_11;
  reg [7:0] _zz_banks_4_memsymbol_read_12;
  reg [7:0] _zz_banks_4_memsymbol_read_13;
  reg [7:0] _zz_banks_4_memsymbol_read_14;
  reg [7:0] _zz_banks_4_memsymbol_read_15;
  reg [7:0] banks_5_mem_symbol0 [0:16383];
  reg [7:0] banks_5_mem_symbol1 [0:16383];
  reg [7:0] banks_5_mem_symbol2 [0:16383];
  reg [7:0] banks_5_mem_symbol3 [0:16383];
  reg [7:0] banks_5_mem_symbol4 [0:16383];
  reg [7:0] banks_5_mem_symbol5 [0:16383];
  reg [7:0] banks_5_mem_symbol6 [0:16383];
  reg [7:0] banks_5_mem_symbol7 [0:16383];
  reg [7:0] banks_5_mem_symbol8 [0:16383];
  reg [7:0] banks_5_mem_symbol9 [0:16383];
  reg [7:0] banks_5_mem_symbol10 [0:16383];
  reg [7:0] banks_5_mem_symbol11 [0:16383];
  reg [7:0] banks_5_mem_symbol12 [0:16383];
  reg [7:0] banks_5_mem_symbol13 [0:16383];
  reg [7:0] banks_5_mem_symbol14 [0:16383];
  reg [7:0] banks_5_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_5_memsymbol_read;
  reg [7:0] _zz_banks_5_memsymbol_read_1;
  reg [7:0] _zz_banks_5_memsymbol_read_2;
  reg [7:0] _zz_banks_5_memsymbol_read_3;
  reg [7:0] _zz_banks_5_memsymbol_read_4;
  reg [7:0] _zz_banks_5_memsymbol_read_5;
  reg [7:0] _zz_banks_5_memsymbol_read_6;
  reg [7:0] _zz_banks_5_memsymbol_read_7;
  reg [7:0] _zz_banks_5_memsymbol_read_8;
  reg [7:0] _zz_banks_5_memsymbol_read_9;
  reg [7:0] _zz_banks_5_memsymbol_read_10;
  reg [7:0] _zz_banks_5_memsymbol_read_11;
  reg [7:0] _zz_banks_5_memsymbol_read_12;
  reg [7:0] _zz_banks_5_memsymbol_read_13;
  reg [7:0] _zz_banks_5_memsymbol_read_14;
  reg [7:0] _zz_banks_5_memsymbol_read_15;
  reg [7:0] banks_6_mem_symbol0 [0:16383];
  reg [7:0] banks_6_mem_symbol1 [0:16383];
  reg [7:0] banks_6_mem_symbol2 [0:16383];
  reg [7:0] banks_6_mem_symbol3 [0:16383];
  reg [7:0] banks_6_mem_symbol4 [0:16383];
  reg [7:0] banks_6_mem_symbol5 [0:16383];
  reg [7:0] banks_6_mem_symbol6 [0:16383];
  reg [7:0] banks_6_mem_symbol7 [0:16383];
  reg [7:0] banks_6_mem_symbol8 [0:16383];
  reg [7:0] banks_6_mem_symbol9 [0:16383];
  reg [7:0] banks_6_mem_symbol10 [0:16383];
  reg [7:0] banks_6_mem_symbol11 [0:16383];
  reg [7:0] banks_6_mem_symbol12 [0:16383];
  reg [7:0] banks_6_mem_symbol13 [0:16383];
  reg [7:0] banks_6_mem_symbol14 [0:16383];
  reg [7:0] banks_6_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_6_memsymbol_read;
  reg [7:0] _zz_banks_6_memsymbol_read_1;
  reg [7:0] _zz_banks_6_memsymbol_read_2;
  reg [7:0] _zz_banks_6_memsymbol_read_3;
  reg [7:0] _zz_banks_6_memsymbol_read_4;
  reg [7:0] _zz_banks_6_memsymbol_read_5;
  reg [7:0] _zz_banks_6_memsymbol_read_6;
  reg [7:0] _zz_banks_6_memsymbol_read_7;
  reg [7:0] _zz_banks_6_memsymbol_read_8;
  reg [7:0] _zz_banks_6_memsymbol_read_9;
  reg [7:0] _zz_banks_6_memsymbol_read_10;
  reg [7:0] _zz_banks_6_memsymbol_read_11;
  reg [7:0] _zz_banks_6_memsymbol_read_12;
  reg [7:0] _zz_banks_6_memsymbol_read_13;
  reg [7:0] _zz_banks_6_memsymbol_read_14;
  reg [7:0] _zz_banks_6_memsymbol_read_15;
  reg [7:0] banks_7_mem_symbol0 [0:16383];
  reg [7:0] banks_7_mem_symbol1 [0:16383];
  reg [7:0] banks_7_mem_symbol2 [0:16383];
  reg [7:0] banks_7_mem_symbol3 [0:16383];
  reg [7:0] banks_7_mem_symbol4 [0:16383];
  reg [7:0] banks_7_mem_symbol5 [0:16383];
  reg [7:0] banks_7_mem_symbol6 [0:16383];
  reg [7:0] banks_7_mem_symbol7 [0:16383];
  reg [7:0] banks_7_mem_symbol8 [0:16383];
  reg [7:0] banks_7_mem_symbol9 [0:16383];
  reg [7:0] banks_7_mem_symbol10 [0:16383];
  reg [7:0] banks_7_mem_symbol11 [0:16383];
  reg [7:0] banks_7_mem_symbol12 [0:16383];
  reg [7:0] banks_7_mem_symbol13 [0:16383];
  reg [7:0] banks_7_mem_symbol14 [0:16383];
  reg [7:0] banks_7_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_7_memsymbol_read;
  reg [7:0] _zz_banks_7_memsymbol_read_1;
  reg [7:0] _zz_banks_7_memsymbol_read_2;
  reg [7:0] _zz_banks_7_memsymbol_read_3;
  reg [7:0] _zz_banks_7_memsymbol_read_4;
  reg [7:0] _zz_banks_7_memsymbol_read_5;
  reg [7:0] _zz_banks_7_memsymbol_read_6;
  reg [7:0] _zz_banks_7_memsymbol_read_7;
  reg [7:0] _zz_banks_7_memsymbol_read_8;
  reg [7:0] _zz_banks_7_memsymbol_read_9;
  reg [7:0] _zz_banks_7_memsymbol_read_10;
  reg [7:0] _zz_banks_7_memsymbol_read_11;
  reg [7:0] _zz_banks_7_memsymbol_read_12;
  reg [7:0] _zz_banks_7_memsymbol_read_13;
  reg [7:0] _zz_banks_7_memsymbol_read_14;
  reg [7:0] _zz_banks_7_memsymbol_read_15;
  reg [7:0] banks_8_mem_symbol0 [0:16383];
  reg [7:0] banks_8_mem_symbol1 [0:16383];
  reg [7:0] banks_8_mem_symbol2 [0:16383];
  reg [7:0] banks_8_mem_symbol3 [0:16383];
  reg [7:0] banks_8_mem_symbol4 [0:16383];
  reg [7:0] banks_8_mem_symbol5 [0:16383];
  reg [7:0] banks_8_mem_symbol6 [0:16383];
  reg [7:0] banks_8_mem_symbol7 [0:16383];
  reg [7:0] banks_8_mem_symbol8 [0:16383];
  reg [7:0] banks_8_mem_symbol9 [0:16383];
  reg [7:0] banks_8_mem_symbol10 [0:16383];
  reg [7:0] banks_8_mem_symbol11 [0:16383];
  reg [7:0] banks_8_mem_symbol12 [0:16383];
  reg [7:0] banks_8_mem_symbol13 [0:16383];
  reg [7:0] banks_8_mem_symbol14 [0:16383];
  reg [7:0] banks_8_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_8_memsymbol_read;
  reg [7:0] _zz_banks_8_memsymbol_read_1;
  reg [7:0] _zz_banks_8_memsymbol_read_2;
  reg [7:0] _zz_banks_8_memsymbol_read_3;
  reg [7:0] _zz_banks_8_memsymbol_read_4;
  reg [7:0] _zz_banks_8_memsymbol_read_5;
  reg [7:0] _zz_banks_8_memsymbol_read_6;
  reg [7:0] _zz_banks_8_memsymbol_read_7;
  reg [7:0] _zz_banks_8_memsymbol_read_8;
  reg [7:0] _zz_banks_8_memsymbol_read_9;
  reg [7:0] _zz_banks_8_memsymbol_read_10;
  reg [7:0] _zz_banks_8_memsymbol_read_11;
  reg [7:0] _zz_banks_8_memsymbol_read_12;
  reg [7:0] _zz_banks_8_memsymbol_read_13;
  reg [7:0] _zz_banks_8_memsymbol_read_14;
  reg [7:0] _zz_banks_8_memsymbol_read_15;
  reg [7:0] banks_9_mem_symbol0 [0:16383];
  reg [7:0] banks_9_mem_symbol1 [0:16383];
  reg [7:0] banks_9_mem_symbol2 [0:16383];
  reg [7:0] banks_9_mem_symbol3 [0:16383];
  reg [7:0] banks_9_mem_symbol4 [0:16383];
  reg [7:0] banks_9_mem_symbol5 [0:16383];
  reg [7:0] banks_9_mem_symbol6 [0:16383];
  reg [7:0] banks_9_mem_symbol7 [0:16383];
  reg [7:0] banks_9_mem_symbol8 [0:16383];
  reg [7:0] banks_9_mem_symbol9 [0:16383];
  reg [7:0] banks_9_mem_symbol10 [0:16383];
  reg [7:0] banks_9_mem_symbol11 [0:16383];
  reg [7:0] banks_9_mem_symbol12 [0:16383];
  reg [7:0] banks_9_mem_symbol13 [0:16383];
  reg [7:0] banks_9_mem_symbol14 [0:16383];
  reg [7:0] banks_9_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_9_memsymbol_read;
  reg [7:0] _zz_banks_9_memsymbol_read_1;
  reg [7:0] _zz_banks_9_memsymbol_read_2;
  reg [7:0] _zz_banks_9_memsymbol_read_3;
  reg [7:0] _zz_banks_9_memsymbol_read_4;
  reg [7:0] _zz_banks_9_memsymbol_read_5;
  reg [7:0] _zz_banks_9_memsymbol_read_6;
  reg [7:0] _zz_banks_9_memsymbol_read_7;
  reg [7:0] _zz_banks_9_memsymbol_read_8;
  reg [7:0] _zz_banks_9_memsymbol_read_9;
  reg [7:0] _zz_banks_9_memsymbol_read_10;
  reg [7:0] _zz_banks_9_memsymbol_read_11;
  reg [7:0] _zz_banks_9_memsymbol_read_12;
  reg [7:0] _zz_banks_9_memsymbol_read_13;
  reg [7:0] _zz_banks_9_memsymbol_read_14;
  reg [7:0] _zz_banks_9_memsymbol_read_15;
  reg [7:0] banks_10_mem_symbol0 [0:16383];
  reg [7:0] banks_10_mem_symbol1 [0:16383];
  reg [7:0] banks_10_mem_symbol2 [0:16383];
  reg [7:0] banks_10_mem_symbol3 [0:16383];
  reg [7:0] banks_10_mem_symbol4 [0:16383];
  reg [7:0] banks_10_mem_symbol5 [0:16383];
  reg [7:0] banks_10_mem_symbol6 [0:16383];
  reg [7:0] banks_10_mem_symbol7 [0:16383];
  reg [7:0] banks_10_mem_symbol8 [0:16383];
  reg [7:0] banks_10_mem_symbol9 [0:16383];
  reg [7:0] banks_10_mem_symbol10 [0:16383];
  reg [7:0] banks_10_mem_symbol11 [0:16383];
  reg [7:0] banks_10_mem_symbol12 [0:16383];
  reg [7:0] banks_10_mem_symbol13 [0:16383];
  reg [7:0] banks_10_mem_symbol14 [0:16383];
  reg [7:0] banks_10_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_10_memsymbol_read;
  reg [7:0] _zz_banks_10_memsymbol_read_1;
  reg [7:0] _zz_banks_10_memsymbol_read_2;
  reg [7:0] _zz_banks_10_memsymbol_read_3;
  reg [7:0] _zz_banks_10_memsymbol_read_4;
  reg [7:0] _zz_banks_10_memsymbol_read_5;
  reg [7:0] _zz_banks_10_memsymbol_read_6;
  reg [7:0] _zz_banks_10_memsymbol_read_7;
  reg [7:0] _zz_banks_10_memsymbol_read_8;
  reg [7:0] _zz_banks_10_memsymbol_read_9;
  reg [7:0] _zz_banks_10_memsymbol_read_10;
  reg [7:0] _zz_banks_10_memsymbol_read_11;
  reg [7:0] _zz_banks_10_memsymbol_read_12;
  reg [7:0] _zz_banks_10_memsymbol_read_13;
  reg [7:0] _zz_banks_10_memsymbol_read_14;
  reg [7:0] _zz_banks_10_memsymbol_read_15;
  reg [7:0] banks_11_mem_symbol0 [0:16383];
  reg [7:0] banks_11_mem_symbol1 [0:16383];
  reg [7:0] banks_11_mem_symbol2 [0:16383];
  reg [7:0] banks_11_mem_symbol3 [0:16383];
  reg [7:0] banks_11_mem_symbol4 [0:16383];
  reg [7:0] banks_11_mem_symbol5 [0:16383];
  reg [7:0] banks_11_mem_symbol6 [0:16383];
  reg [7:0] banks_11_mem_symbol7 [0:16383];
  reg [7:0] banks_11_mem_symbol8 [0:16383];
  reg [7:0] banks_11_mem_symbol9 [0:16383];
  reg [7:0] banks_11_mem_symbol10 [0:16383];
  reg [7:0] banks_11_mem_symbol11 [0:16383];
  reg [7:0] banks_11_mem_symbol12 [0:16383];
  reg [7:0] banks_11_mem_symbol13 [0:16383];
  reg [7:0] banks_11_mem_symbol14 [0:16383];
  reg [7:0] banks_11_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_11_memsymbol_read;
  reg [7:0] _zz_banks_11_memsymbol_read_1;
  reg [7:0] _zz_banks_11_memsymbol_read_2;
  reg [7:0] _zz_banks_11_memsymbol_read_3;
  reg [7:0] _zz_banks_11_memsymbol_read_4;
  reg [7:0] _zz_banks_11_memsymbol_read_5;
  reg [7:0] _zz_banks_11_memsymbol_read_6;
  reg [7:0] _zz_banks_11_memsymbol_read_7;
  reg [7:0] _zz_banks_11_memsymbol_read_8;
  reg [7:0] _zz_banks_11_memsymbol_read_9;
  reg [7:0] _zz_banks_11_memsymbol_read_10;
  reg [7:0] _zz_banks_11_memsymbol_read_11;
  reg [7:0] _zz_banks_11_memsymbol_read_12;
  reg [7:0] _zz_banks_11_memsymbol_read_13;
  reg [7:0] _zz_banks_11_memsymbol_read_14;
  reg [7:0] _zz_banks_11_memsymbol_read_15;
  reg [7:0] banks_12_mem_symbol0 [0:16383];
  reg [7:0] banks_12_mem_symbol1 [0:16383];
  reg [7:0] banks_12_mem_symbol2 [0:16383];
  reg [7:0] banks_12_mem_symbol3 [0:16383];
  reg [7:0] banks_12_mem_symbol4 [0:16383];
  reg [7:0] banks_12_mem_symbol5 [0:16383];
  reg [7:0] banks_12_mem_symbol6 [0:16383];
  reg [7:0] banks_12_mem_symbol7 [0:16383];
  reg [7:0] banks_12_mem_symbol8 [0:16383];
  reg [7:0] banks_12_mem_symbol9 [0:16383];
  reg [7:0] banks_12_mem_symbol10 [0:16383];
  reg [7:0] banks_12_mem_symbol11 [0:16383];
  reg [7:0] banks_12_mem_symbol12 [0:16383];
  reg [7:0] banks_12_mem_symbol13 [0:16383];
  reg [7:0] banks_12_mem_symbol14 [0:16383];
  reg [7:0] banks_12_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_12_memsymbol_read;
  reg [7:0] _zz_banks_12_memsymbol_read_1;
  reg [7:0] _zz_banks_12_memsymbol_read_2;
  reg [7:0] _zz_banks_12_memsymbol_read_3;
  reg [7:0] _zz_banks_12_memsymbol_read_4;
  reg [7:0] _zz_banks_12_memsymbol_read_5;
  reg [7:0] _zz_banks_12_memsymbol_read_6;
  reg [7:0] _zz_banks_12_memsymbol_read_7;
  reg [7:0] _zz_banks_12_memsymbol_read_8;
  reg [7:0] _zz_banks_12_memsymbol_read_9;
  reg [7:0] _zz_banks_12_memsymbol_read_10;
  reg [7:0] _zz_banks_12_memsymbol_read_11;
  reg [7:0] _zz_banks_12_memsymbol_read_12;
  reg [7:0] _zz_banks_12_memsymbol_read_13;
  reg [7:0] _zz_banks_12_memsymbol_read_14;
  reg [7:0] _zz_banks_12_memsymbol_read_15;
  reg [7:0] banks_13_mem_symbol0 [0:16383];
  reg [7:0] banks_13_mem_symbol1 [0:16383];
  reg [7:0] banks_13_mem_symbol2 [0:16383];
  reg [7:0] banks_13_mem_symbol3 [0:16383];
  reg [7:0] banks_13_mem_symbol4 [0:16383];
  reg [7:0] banks_13_mem_symbol5 [0:16383];
  reg [7:0] banks_13_mem_symbol6 [0:16383];
  reg [7:0] banks_13_mem_symbol7 [0:16383];
  reg [7:0] banks_13_mem_symbol8 [0:16383];
  reg [7:0] banks_13_mem_symbol9 [0:16383];
  reg [7:0] banks_13_mem_symbol10 [0:16383];
  reg [7:0] banks_13_mem_symbol11 [0:16383];
  reg [7:0] banks_13_mem_symbol12 [0:16383];
  reg [7:0] banks_13_mem_symbol13 [0:16383];
  reg [7:0] banks_13_mem_symbol14 [0:16383];
  reg [7:0] banks_13_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_13_memsymbol_read;
  reg [7:0] _zz_banks_13_memsymbol_read_1;
  reg [7:0] _zz_banks_13_memsymbol_read_2;
  reg [7:0] _zz_banks_13_memsymbol_read_3;
  reg [7:0] _zz_banks_13_memsymbol_read_4;
  reg [7:0] _zz_banks_13_memsymbol_read_5;
  reg [7:0] _zz_banks_13_memsymbol_read_6;
  reg [7:0] _zz_banks_13_memsymbol_read_7;
  reg [7:0] _zz_banks_13_memsymbol_read_8;
  reg [7:0] _zz_banks_13_memsymbol_read_9;
  reg [7:0] _zz_banks_13_memsymbol_read_10;
  reg [7:0] _zz_banks_13_memsymbol_read_11;
  reg [7:0] _zz_banks_13_memsymbol_read_12;
  reg [7:0] _zz_banks_13_memsymbol_read_13;
  reg [7:0] _zz_banks_13_memsymbol_read_14;
  reg [7:0] _zz_banks_13_memsymbol_read_15;
  reg [7:0] banks_14_mem_symbol0 [0:16383];
  reg [7:0] banks_14_mem_symbol1 [0:16383];
  reg [7:0] banks_14_mem_symbol2 [0:16383];
  reg [7:0] banks_14_mem_symbol3 [0:16383];
  reg [7:0] banks_14_mem_symbol4 [0:16383];
  reg [7:0] banks_14_mem_symbol5 [0:16383];
  reg [7:0] banks_14_mem_symbol6 [0:16383];
  reg [7:0] banks_14_mem_symbol7 [0:16383];
  reg [7:0] banks_14_mem_symbol8 [0:16383];
  reg [7:0] banks_14_mem_symbol9 [0:16383];
  reg [7:0] banks_14_mem_symbol10 [0:16383];
  reg [7:0] banks_14_mem_symbol11 [0:16383];
  reg [7:0] banks_14_mem_symbol12 [0:16383];
  reg [7:0] banks_14_mem_symbol13 [0:16383];
  reg [7:0] banks_14_mem_symbol14 [0:16383];
  reg [7:0] banks_14_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_14_memsymbol_read;
  reg [7:0] _zz_banks_14_memsymbol_read_1;
  reg [7:0] _zz_banks_14_memsymbol_read_2;
  reg [7:0] _zz_banks_14_memsymbol_read_3;
  reg [7:0] _zz_banks_14_memsymbol_read_4;
  reg [7:0] _zz_banks_14_memsymbol_read_5;
  reg [7:0] _zz_banks_14_memsymbol_read_6;
  reg [7:0] _zz_banks_14_memsymbol_read_7;
  reg [7:0] _zz_banks_14_memsymbol_read_8;
  reg [7:0] _zz_banks_14_memsymbol_read_9;
  reg [7:0] _zz_banks_14_memsymbol_read_10;
  reg [7:0] _zz_banks_14_memsymbol_read_11;
  reg [7:0] _zz_banks_14_memsymbol_read_12;
  reg [7:0] _zz_banks_14_memsymbol_read_13;
  reg [7:0] _zz_banks_14_memsymbol_read_14;
  reg [7:0] _zz_banks_14_memsymbol_read_15;
  reg [7:0] banks_15_mem_symbol0 [0:16383];
  reg [7:0] banks_15_mem_symbol1 [0:16383];
  reg [7:0] banks_15_mem_symbol2 [0:16383];
  reg [7:0] banks_15_mem_symbol3 [0:16383];
  reg [7:0] banks_15_mem_symbol4 [0:16383];
  reg [7:0] banks_15_mem_symbol5 [0:16383];
  reg [7:0] banks_15_mem_symbol6 [0:16383];
  reg [7:0] banks_15_mem_symbol7 [0:16383];
  reg [7:0] banks_15_mem_symbol8 [0:16383];
  reg [7:0] banks_15_mem_symbol9 [0:16383];
  reg [7:0] banks_15_mem_symbol10 [0:16383];
  reg [7:0] banks_15_mem_symbol11 [0:16383];
  reg [7:0] banks_15_mem_symbol12 [0:16383];
  reg [7:0] banks_15_mem_symbol13 [0:16383];
  reg [7:0] banks_15_mem_symbol14 [0:16383];
  reg [7:0] banks_15_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_15_memsymbol_read;
  reg [7:0] _zz_banks_15_memsymbol_read_1;
  reg [7:0] _zz_banks_15_memsymbol_read_2;
  reg [7:0] _zz_banks_15_memsymbol_read_3;
  reg [7:0] _zz_banks_15_memsymbol_read_4;
  reg [7:0] _zz_banks_15_memsymbol_read_5;
  reg [7:0] _zz_banks_15_memsymbol_read_6;
  reg [7:0] _zz_banks_15_memsymbol_read_7;
  reg [7:0] _zz_banks_15_memsymbol_read_8;
  reg [7:0] _zz_banks_15_memsymbol_read_9;
  reg [7:0] _zz_banks_15_memsymbol_read_10;
  reg [7:0] _zz_banks_15_memsymbol_read_11;
  reg [7:0] _zz_banks_15_memsymbol_read_12;
  reg [7:0] _zz_banks_15_memsymbol_read_13;
  reg [7:0] _zz_banks_15_memsymbol_read_14;
  reg [7:0] _zz_banks_15_memsymbol_read_15;
  reg [7:0] banks_16_mem_symbol0 [0:16383];
  reg [7:0] banks_16_mem_symbol1 [0:16383];
  reg [7:0] banks_16_mem_symbol2 [0:16383];
  reg [7:0] banks_16_mem_symbol3 [0:16383];
  reg [7:0] banks_16_mem_symbol4 [0:16383];
  reg [7:0] banks_16_mem_symbol5 [0:16383];
  reg [7:0] banks_16_mem_symbol6 [0:16383];
  reg [7:0] banks_16_mem_symbol7 [0:16383];
  reg [7:0] banks_16_mem_symbol8 [0:16383];
  reg [7:0] banks_16_mem_symbol9 [0:16383];
  reg [7:0] banks_16_mem_symbol10 [0:16383];
  reg [7:0] banks_16_mem_symbol11 [0:16383];
  reg [7:0] banks_16_mem_symbol12 [0:16383];
  reg [7:0] banks_16_mem_symbol13 [0:16383];
  reg [7:0] banks_16_mem_symbol14 [0:16383];
  reg [7:0] banks_16_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_16_memsymbol_read;
  reg [7:0] _zz_banks_16_memsymbol_read_1;
  reg [7:0] _zz_banks_16_memsymbol_read_2;
  reg [7:0] _zz_banks_16_memsymbol_read_3;
  reg [7:0] _zz_banks_16_memsymbol_read_4;
  reg [7:0] _zz_banks_16_memsymbol_read_5;
  reg [7:0] _zz_banks_16_memsymbol_read_6;
  reg [7:0] _zz_banks_16_memsymbol_read_7;
  reg [7:0] _zz_banks_16_memsymbol_read_8;
  reg [7:0] _zz_banks_16_memsymbol_read_9;
  reg [7:0] _zz_banks_16_memsymbol_read_10;
  reg [7:0] _zz_banks_16_memsymbol_read_11;
  reg [7:0] _zz_banks_16_memsymbol_read_12;
  reg [7:0] _zz_banks_16_memsymbol_read_13;
  reg [7:0] _zz_banks_16_memsymbol_read_14;
  reg [7:0] _zz_banks_16_memsymbol_read_15;
  reg [7:0] banks_17_mem_symbol0 [0:16383];
  reg [7:0] banks_17_mem_symbol1 [0:16383];
  reg [7:0] banks_17_mem_symbol2 [0:16383];
  reg [7:0] banks_17_mem_symbol3 [0:16383];
  reg [7:0] banks_17_mem_symbol4 [0:16383];
  reg [7:0] banks_17_mem_symbol5 [0:16383];
  reg [7:0] banks_17_mem_symbol6 [0:16383];
  reg [7:0] banks_17_mem_symbol7 [0:16383];
  reg [7:0] banks_17_mem_symbol8 [0:16383];
  reg [7:0] banks_17_mem_symbol9 [0:16383];
  reg [7:0] banks_17_mem_symbol10 [0:16383];
  reg [7:0] banks_17_mem_symbol11 [0:16383];
  reg [7:0] banks_17_mem_symbol12 [0:16383];
  reg [7:0] banks_17_mem_symbol13 [0:16383];
  reg [7:0] banks_17_mem_symbol14 [0:16383];
  reg [7:0] banks_17_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_17_memsymbol_read;
  reg [7:0] _zz_banks_17_memsymbol_read_1;
  reg [7:0] _zz_banks_17_memsymbol_read_2;
  reg [7:0] _zz_banks_17_memsymbol_read_3;
  reg [7:0] _zz_banks_17_memsymbol_read_4;
  reg [7:0] _zz_banks_17_memsymbol_read_5;
  reg [7:0] _zz_banks_17_memsymbol_read_6;
  reg [7:0] _zz_banks_17_memsymbol_read_7;
  reg [7:0] _zz_banks_17_memsymbol_read_8;
  reg [7:0] _zz_banks_17_memsymbol_read_9;
  reg [7:0] _zz_banks_17_memsymbol_read_10;
  reg [7:0] _zz_banks_17_memsymbol_read_11;
  reg [7:0] _zz_banks_17_memsymbol_read_12;
  reg [7:0] _zz_banks_17_memsymbol_read_13;
  reg [7:0] _zz_banks_17_memsymbol_read_14;
  reg [7:0] _zz_banks_17_memsymbol_read_15;
  reg [7:0] banks_18_mem_symbol0 [0:16383];
  reg [7:0] banks_18_mem_symbol1 [0:16383];
  reg [7:0] banks_18_mem_symbol2 [0:16383];
  reg [7:0] banks_18_mem_symbol3 [0:16383];
  reg [7:0] banks_18_mem_symbol4 [0:16383];
  reg [7:0] banks_18_mem_symbol5 [0:16383];
  reg [7:0] banks_18_mem_symbol6 [0:16383];
  reg [7:0] banks_18_mem_symbol7 [0:16383];
  reg [7:0] banks_18_mem_symbol8 [0:16383];
  reg [7:0] banks_18_mem_symbol9 [0:16383];
  reg [7:0] banks_18_mem_symbol10 [0:16383];
  reg [7:0] banks_18_mem_symbol11 [0:16383];
  reg [7:0] banks_18_mem_symbol12 [0:16383];
  reg [7:0] banks_18_mem_symbol13 [0:16383];
  reg [7:0] banks_18_mem_symbol14 [0:16383];
  reg [7:0] banks_18_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_18_memsymbol_read;
  reg [7:0] _zz_banks_18_memsymbol_read_1;
  reg [7:0] _zz_banks_18_memsymbol_read_2;
  reg [7:0] _zz_banks_18_memsymbol_read_3;
  reg [7:0] _zz_banks_18_memsymbol_read_4;
  reg [7:0] _zz_banks_18_memsymbol_read_5;
  reg [7:0] _zz_banks_18_memsymbol_read_6;
  reg [7:0] _zz_banks_18_memsymbol_read_7;
  reg [7:0] _zz_banks_18_memsymbol_read_8;
  reg [7:0] _zz_banks_18_memsymbol_read_9;
  reg [7:0] _zz_banks_18_memsymbol_read_10;
  reg [7:0] _zz_banks_18_memsymbol_read_11;
  reg [7:0] _zz_banks_18_memsymbol_read_12;
  reg [7:0] _zz_banks_18_memsymbol_read_13;
  reg [7:0] _zz_banks_18_memsymbol_read_14;
  reg [7:0] _zz_banks_18_memsymbol_read_15;
  reg [7:0] banks_19_mem_symbol0 [0:16383];
  reg [7:0] banks_19_mem_symbol1 [0:16383];
  reg [7:0] banks_19_mem_symbol2 [0:16383];
  reg [7:0] banks_19_mem_symbol3 [0:16383];
  reg [7:0] banks_19_mem_symbol4 [0:16383];
  reg [7:0] banks_19_mem_symbol5 [0:16383];
  reg [7:0] banks_19_mem_symbol6 [0:16383];
  reg [7:0] banks_19_mem_symbol7 [0:16383];
  reg [7:0] banks_19_mem_symbol8 [0:16383];
  reg [7:0] banks_19_mem_symbol9 [0:16383];
  reg [7:0] banks_19_mem_symbol10 [0:16383];
  reg [7:0] banks_19_mem_symbol11 [0:16383];
  reg [7:0] banks_19_mem_symbol12 [0:16383];
  reg [7:0] banks_19_mem_symbol13 [0:16383];
  reg [7:0] banks_19_mem_symbol14 [0:16383];
  reg [7:0] banks_19_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_19_memsymbol_read;
  reg [7:0] _zz_banks_19_memsymbol_read_1;
  reg [7:0] _zz_banks_19_memsymbol_read_2;
  reg [7:0] _zz_banks_19_memsymbol_read_3;
  reg [7:0] _zz_banks_19_memsymbol_read_4;
  reg [7:0] _zz_banks_19_memsymbol_read_5;
  reg [7:0] _zz_banks_19_memsymbol_read_6;
  reg [7:0] _zz_banks_19_memsymbol_read_7;
  reg [7:0] _zz_banks_19_memsymbol_read_8;
  reg [7:0] _zz_banks_19_memsymbol_read_9;
  reg [7:0] _zz_banks_19_memsymbol_read_10;
  reg [7:0] _zz_banks_19_memsymbol_read_11;
  reg [7:0] _zz_banks_19_memsymbol_read_12;
  reg [7:0] _zz_banks_19_memsymbol_read_13;
  reg [7:0] _zz_banks_19_memsymbol_read_14;
  reg [7:0] _zz_banks_19_memsymbol_read_15;
  reg [7:0] banks_20_mem_symbol0 [0:16383];
  reg [7:0] banks_20_mem_symbol1 [0:16383];
  reg [7:0] banks_20_mem_symbol2 [0:16383];
  reg [7:0] banks_20_mem_symbol3 [0:16383];
  reg [7:0] banks_20_mem_symbol4 [0:16383];
  reg [7:0] banks_20_mem_symbol5 [0:16383];
  reg [7:0] banks_20_mem_symbol6 [0:16383];
  reg [7:0] banks_20_mem_symbol7 [0:16383];
  reg [7:0] banks_20_mem_symbol8 [0:16383];
  reg [7:0] banks_20_mem_symbol9 [0:16383];
  reg [7:0] banks_20_mem_symbol10 [0:16383];
  reg [7:0] banks_20_mem_symbol11 [0:16383];
  reg [7:0] banks_20_mem_symbol12 [0:16383];
  reg [7:0] banks_20_mem_symbol13 [0:16383];
  reg [7:0] banks_20_mem_symbol14 [0:16383];
  reg [7:0] banks_20_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_20_memsymbol_read;
  reg [7:0] _zz_banks_20_memsymbol_read_1;
  reg [7:0] _zz_banks_20_memsymbol_read_2;
  reg [7:0] _zz_banks_20_memsymbol_read_3;
  reg [7:0] _zz_banks_20_memsymbol_read_4;
  reg [7:0] _zz_banks_20_memsymbol_read_5;
  reg [7:0] _zz_banks_20_memsymbol_read_6;
  reg [7:0] _zz_banks_20_memsymbol_read_7;
  reg [7:0] _zz_banks_20_memsymbol_read_8;
  reg [7:0] _zz_banks_20_memsymbol_read_9;
  reg [7:0] _zz_banks_20_memsymbol_read_10;
  reg [7:0] _zz_banks_20_memsymbol_read_11;
  reg [7:0] _zz_banks_20_memsymbol_read_12;
  reg [7:0] _zz_banks_20_memsymbol_read_13;
  reg [7:0] _zz_banks_20_memsymbol_read_14;
  reg [7:0] _zz_banks_20_memsymbol_read_15;
  reg [7:0] banks_21_mem_symbol0 [0:16383];
  reg [7:0] banks_21_mem_symbol1 [0:16383];
  reg [7:0] banks_21_mem_symbol2 [0:16383];
  reg [7:0] banks_21_mem_symbol3 [0:16383];
  reg [7:0] banks_21_mem_symbol4 [0:16383];
  reg [7:0] banks_21_mem_symbol5 [0:16383];
  reg [7:0] banks_21_mem_symbol6 [0:16383];
  reg [7:0] banks_21_mem_symbol7 [0:16383];
  reg [7:0] banks_21_mem_symbol8 [0:16383];
  reg [7:0] banks_21_mem_symbol9 [0:16383];
  reg [7:0] banks_21_mem_symbol10 [0:16383];
  reg [7:0] banks_21_mem_symbol11 [0:16383];
  reg [7:0] banks_21_mem_symbol12 [0:16383];
  reg [7:0] banks_21_mem_symbol13 [0:16383];
  reg [7:0] banks_21_mem_symbol14 [0:16383];
  reg [7:0] banks_21_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_21_memsymbol_read;
  reg [7:0] _zz_banks_21_memsymbol_read_1;
  reg [7:0] _zz_banks_21_memsymbol_read_2;
  reg [7:0] _zz_banks_21_memsymbol_read_3;
  reg [7:0] _zz_banks_21_memsymbol_read_4;
  reg [7:0] _zz_banks_21_memsymbol_read_5;
  reg [7:0] _zz_banks_21_memsymbol_read_6;
  reg [7:0] _zz_banks_21_memsymbol_read_7;
  reg [7:0] _zz_banks_21_memsymbol_read_8;
  reg [7:0] _zz_banks_21_memsymbol_read_9;
  reg [7:0] _zz_banks_21_memsymbol_read_10;
  reg [7:0] _zz_banks_21_memsymbol_read_11;
  reg [7:0] _zz_banks_21_memsymbol_read_12;
  reg [7:0] _zz_banks_21_memsymbol_read_13;
  reg [7:0] _zz_banks_21_memsymbol_read_14;
  reg [7:0] _zz_banks_21_memsymbol_read_15;
  reg [7:0] banks_22_mem_symbol0 [0:16383];
  reg [7:0] banks_22_mem_symbol1 [0:16383];
  reg [7:0] banks_22_mem_symbol2 [0:16383];
  reg [7:0] banks_22_mem_symbol3 [0:16383];
  reg [7:0] banks_22_mem_symbol4 [0:16383];
  reg [7:0] banks_22_mem_symbol5 [0:16383];
  reg [7:0] banks_22_mem_symbol6 [0:16383];
  reg [7:0] banks_22_mem_symbol7 [0:16383];
  reg [7:0] banks_22_mem_symbol8 [0:16383];
  reg [7:0] banks_22_mem_symbol9 [0:16383];
  reg [7:0] banks_22_mem_symbol10 [0:16383];
  reg [7:0] banks_22_mem_symbol11 [0:16383];
  reg [7:0] banks_22_mem_symbol12 [0:16383];
  reg [7:0] banks_22_mem_symbol13 [0:16383];
  reg [7:0] banks_22_mem_symbol14 [0:16383];
  reg [7:0] banks_22_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_22_memsymbol_read;
  reg [7:0] _zz_banks_22_memsymbol_read_1;
  reg [7:0] _zz_banks_22_memsymbol_read_2;
  reg [7:0] _zz_banks_22_memsymbol_read_3;
  reg [7:0] _zz_banks_22_memsymbol_read_4;
  reg [7:0] _zz_banks_22_memsymbol_read_5;
  reg [7:0] _zz_banks_22_memsymbol_read_6;
  reg [7:0] _zz_banks_22_memsymbol_read_7;
  reg [7:0] _zz_banks_22_memsymbol_read_8;
  reg [7:0] _zz_banks_22_memsymbol_read_9;
  reg [7:0] _zz_banks_22_memsymbol_read_10;
  reg [7:0] _zz_banks_22_memsymbol_read_11;
  reg [7:0] _zz_banks_22_memsymbol_read_12;
  reg [7:0] _zz_banks_22_memsymbol_read_13;
  reg [7:0] _zz_banks_22_memsymbol_read_14;
  reg [7:0] _zz_banks_22_memsymbol_read_15;
  reg [7:0] banks_23_mem_symbol0 [0:16383];
  reg [7:0] banks_23_mem_symbol1 [0:16383];
  reg [7:0] banks_23_mem_symbol2 [0:16383];
  reg [7:0] banks_23_mem_symbol3 [0:16383];
  reg [7:0] banks_23_mem_symbol4 [0:16383];
  reg [7:0] banks_23_mem_symbol5 [0:16383];
  reg [7:0] banks_23_mem_symbol6 [0:16383];
  reg [7:0] banks_23_mem_symbol7 [0:16383];
  reg [7:0] banks_23_mem_symbol8 [0:16383];
  reg [7:0] banks_23_mem_symbol9 [0:16383];
  reg [7:0] banks_23_mem_symbol10 [0:16383];
  reg [7:0] banks_23_mem_symbol11 [0:16383];
  reg [7:0] banks_23_mem_symbol12 [0:16383];
  reg [7:0] banks_23_mem_symbol13 [0:16383];
  reg [7:0] banks_23_mem_symbol14 [0:16383];
  reg [7:0] banks_23_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_23_memsymbol_read;
  reg [7:0] _zz_banks_23_memsymbol_read_1;
  reg [7:0] _zz_banks_23_memsymbol_read_2;
  reg [7:0] _zz_banks_23_memsymbol_read_3;
  reg [7:0] _zz_banks_23_memsymbol_read_4;
  reg [7:0] _zz_banks_23_memsymbol_read_5;
  reg [7:0] _zz_banks_23_memsymbol_read_6;
  reg [7:0] _zz_banks_23_memsymbol_read_7;
  reg [7:0] _zz_banks_23_memsymbol_read_8;
  reg [7:0] _zz_banks_23_memsymbol_read_9;
  reg [7:0] _zz_banks_23_memsymbol_read_10;
  reg [7:0] _zz_banks_23_memsymbol_read_11;
  reg [7:0] _zz_banks_23_memsymbol_read_12;
  reg [7:0] _zz_banks_23_memsymbol_read_13;
  reg [7:0] _zz_banks_23_memsymbol_read_14;
  reg [7:0] _zz_banks_23_memsymbol_read_15;
  reg [7:0] banks_24_mem_symbol0 [0:16383];
  reg [7:0] banks_24_mem_symbol1 [0:16383];
  reg [7:0] banks_24_mem_symbol2 [0:16383];
  reg [7:0] banks_24_mem_symbol3 [0:16383];
  reg [7:0] banks_24_mem_symbol4 [0:16383];
  reg [7:0] banks_24_mem_symbol5 [0:16383];
  reg [7:0] banks_24_mem_symbol6 [0:16383];
  reg [7:0] banks_24_mem_symbol7 [0:16383];
  reg [7:0] banks_24_mem_symbol8 [0:16383];
  reg [7:0] banks_24_mem_symbol9 [0:16383];
  reg [7:0] banks_24_mem_symbol10 [0:16383];
  reg [7:0] banks_24_mem_symbol11 [0:16383];
  reg [7:0] banks_24_mem_symbol12 [0:16383];
  reg [7:0] banks_24_mem_symbol13 [0:16383];
  reg [7:0] banks_24_mem_symbol14 [0:16383];
  reg [7:0] banks_24_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_24_memsymbol_read;
  reg [7:0] _zz_banks_24_memsymbol_read_1;
  reg [7:0] _zz_banks_24_memsymbol_read_2;
  reg [7:0] _zz_banks_24_memsymbol_read_3;
  reg [7:0] _zz_banks_24_memsymbol_read_4;
  reg [7:0] _zz_banks_24_memsymbol_read_5;
  reg [7:0] _zz_banks_24_memsymbol_read_6;
  reg [7:0] _zz_banks_24_memsymbol_read_7;
  reg [7:0] _zz_banks_24_memsymbol_read_8;
  reg [7:0] _zz_banks_24_memsymbol_read_9;
  reg [7:0] _zz_banks_24_memsymbol_read_10;
  reg [7:0] _zz_banks_24_memsymbol_read_11;
  reg [7:0] _zz_banks_24_memsymbol_read_12;
  reg [7:0] _zz_banks_24_memsymbol_read_13;
  reg [7:0] _zz_banks_24_memsymbol_read_14;
  reg [7:0] _zz_banks_24_memsymbol_read_15;
  reg [7:0] banks_25_mem_symbol0 [0:16383];
  reg [7:0] banks_25_mem_symbol1 [0:16383];
  reg [7:0] banks_25_mem_symbol2 [0:16383];
  reg [7:0] banks_25_mem_symbol3 [0:16383];
  reg [7:0] banks_25_mem_symbol4 [0:16383];
  reg [7:0] banks_25_mem_symbol5 [0:16383];
  reg [7:0] banks_25_mem_symbol6 [0:16383];
  reg [7:0] banks_25_mem_symbol7 [0:16383];
  reg [7:0] banks_25_mem_symbol8 [0:16383];
  reg [7:0] banks_25_mem_symbol9 [0:16383];
  reg [7:0] banks_25_mem_symbol10 [0:16383];
  reg [7:0] banks_25_mem_symbol11 [0:16383];
  reg [7:0] banks_25_mem_symbol12 [0:16383];
  reg [7:0] banks_25_mem_symbol13 [0:16383];
  reg [7:0] banks_25_mem_symbol14 [0:16383];
  reg [7:0] banks_25_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_25_memsymbol_read;
  reg [7:0] _zz_banks_25_memsymbol_read_1;
  reg [7:0] _zz_banks_25_memsymbol_read_2;
  reg [7:0] _zz_banks_25_memsymbol_read_3;
  reg [7:0] _zz_banks_25_memsymbol_read_4;
  reg [7:0] _zz_banks_25_memsymbol_read_5;
  reg [7:0] _zz_banks_25_memsymbol_read_6;
  reg [7:0] _zz_banks_25_memsymbol_read_7;
  reg [7:0] _zz_banks_25_memsymbol_read_8;
  reg [7:0] _zz_banks_25_memsymbol_read_9;
  reg [7:0] _zz_banks_25_memsymbol_read_10;
  reg [7:0] _zz_banks_25_memsymbol_read_11;
  reg [7:0] _zz_banks_25_memsymbol_read_12;
  reg [7:0] _zz_banks_25_memsymbol_read_13;
  reg [7:0] _zz_banks_25_memsymbol_read_14;
  reg [7:0] _zz_banks_25_memsymbol_read_15;
  reg [7:0] banks_26_mem_symbol0 [0:16383];
  reg [7:0] banks_26_mem_symbol1 [0:16383];
  reg [7:0] banks_26_mem_symbol2 [0:16383];
  reg [7:0] banks_26_mem_symbol3 [0:16383];
  reg [7:0] banks_26_mem_symbol4 [0:16383];
  reg [7:0] banks_26_mem_symbol5 [0:16383];
  reg [7:0] banks_26_mem_symbol6 [0:16383];
  reg [7:0] banks_26_mem_symbol7 [0:16383];
  reg [7:0] banks_26_mem_symbol8 [0:16383];
  reg [7:0] banks_26_mem_symbol9 [0:16383];
  reg [7:0] banks_26_mem_symbol10 [0:16383];
  reg [7:0] banks_26_mem_symbol11 [0:16383];
  reg [7:0] banks_26_mem_symbol12 [0:16383];
  reg [7:0] banks_26_mem_symbol13 [0:16383];
  reg [7:0] banks_26_mem_symbol14 [0:16383];
  reg [7:0] banks_26_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_26_memsymbol_read;
  reg [7:0] _zz_banks_26_memsymbol_read_1;
  reg [7:0] _zz_banks_26_memsymbol_read_2;
  reg [7:0] _zz_banks_26_memsymbol_read_3;
  reg [7:0] _zz_banks_26_memsymbol_read_4;
  reg [7:0] _zz_banks_26_memsymbol_read_5;
  reg [7:0] _zz_banks_26_memsymbol_read_6;
  reg [7:0] _zz_banks_26_memsymbol_read_7;
  reg [7:0] _zz_banks_26_memsymbol_read_8;
  reg [7:0] _zz_banks_26_memsymbol_read_9;
  reg [7:0] _zz_banks_26_memsymbol_read_10;
  reg [7:0] _zz_banks_26_memsymbol_read_11;
  reg [7:0] _zz_banks_26_memsymbol_read_12;
  reg [7:0] _zz_banks_26_memsymbol_read_13;
  reg [7:0] _zz_banks_26_memsymbol_read_14;
  reg [7:0] _zz_banks_26_memsymbol_read_15;
  reg [7:0] banks_27_mem_symbol0 [0:16383];
  reg [7:0] banks_27_mem_symbol1 [0:16383];
  reg [7:0] banks_27_mem_symbol2 [0:16383];
  reg [7:0] banks_27_mem_symbol3 [0:16383];
  reg [7:0] banks_27_mem_symbol4 [0:16383];
  reg [7:0] banks_27_mem_symbol5 [0:16383];
  reg [7:0] banks_27_mem_symbol6 [0:16383];
  reg [7:0] banks_27_mem_symbol7 [0:16383];
  reg [7:0] banks_27_mem_symbol8 [0:16383];
  reg [7:0] banks_27_mem_symbol9 [0:16383];
  reg [7:0] banks_27_mem_symbol10 [0:16383];
  reg [7:0] banks_27_mem_symbol11 [0:16383];
  reg [7:0] banks_27_mem_symbol12 [0:16383];
  reg [7:0] banks_27_mem_symbol13 [0:16383];
  reg [7:0] banks_27_mem_symbol14 [0:16383];
  reg [7:0] banks_27_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_27_memsymbol_read;
  reg [7:0] _zz_banks_27_memsymbol_read_1;
  reg [7:0] _zz_banks_27_memsymbol_read_2;
  reg [7:0] _zz_banks_27_memsymbol_read_3;
  reg [7:0] _zz_banks_27_memsymbol_read_4;
  reg [7:0] _zz_banks_27_memsymbol_read_5;
  reg [7:0] _zz_banks_27_memsymbol_read_6;
  reg [7:0] _zz_banks_27_memsymbol_read_7;
  reg [7:0] _zz_banks_27_memsymbol_read_8;
  reg [7:0] _zz_banks_27_memsymbol_read_9;
  reg [7:0] _zz_banks_27_memsymbol_read_10;
  reg [7:0] _zz_banks_27_memsymbol_read_11;
  reg [7:0] _zz_banks_27_memsymbol_read_12;
  reg [7:0] _zz_banks_27_memsymbol_read_13;
  reg [7:0] _zz_banks_27_memsymbol_read_14;
  reg [7:0] _zz_banks_27_memsymbol_read_15;
  reg [7:0] banks_28_mem_symbol0 [0:16383];
  reg [7:0] banks_28_mem_symbol1 [0:16383];
  reg [7:0] banks_28_mem_symbol2 [0:16383];
  reg [7:0] banks_28_mem_symbol3 [0:16383];
  reg [7:0] banks_28_mem_symbol4 [0:16383];
  reg [7:0] banks_28_mem_symbol5 [0:16383];
  reg [7:0] banks_28_mem_symbol6 [0:16383];
  reg [7:0] banks_28_mem_symbol7 [0:16383];
  reg [7:0] banks_28_mem_symbol8 [0:16383];
  reg [7:0] banks_28_mem_symbol9 [0:16383];
  reg [7:0] banks_28_mem_symbol10 [0:16383];
  reg [7:0] banks_28_mem_symbol11 [0:16383];
  reg [7:0] banks_28_mem_symbol12 [0:16383];
  reg [7:0] banks_28_mem_symbol13 [0:16383];
  reg [7:0] banks_28_mem_symbol14 [0:16383];
  reg [7:0] banks_28_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_28_memsymbol_read;
  reg [7:0] _zz_banks_28_memsymbol_read_1;
  reg [7:0] _zz_banks_28_memsymbol_read_2;
  reg [7:0] _zz_banks_28_memsymbol_read_3;
  reg [7:0] _zz_banks_28_memsymbol_read_4;
  reg [7:0] _zz_banks_28_memsymbol_read_5;
  reg [7:0] _zz_banks_28_memsymbol_read_6;
  reg [7:0] _zz_banks_28_memsymbol_read_7;
  reg [7:0] _zz_banks_28_memsymbol_read_8;
  reg [7:0] _zz_banks_28_memsymbol_read_9;
  reg [7:0] _zz_banks_28_memsymbol_read_10;
  reg [7:0] _zz_banks_28_memsymbol_read_11;
  reg [7:0] _zz_banks_28_memsymbol_read_12;
  reg [7:0] _zz_banks_28_memsymbol_read_13;
  reg [7:0] _zz_banks_28_memsymbol_read_14;
  reg [7:0] _zz_banks_28_memsymbol_read_15;
  reg [7:0] banks_29_mem_symbol0 [0:16383];
  reg [7:0] banks_29_mem_symbol1 [0:16383];
  reg [7:0] banks_29_mem_symbol2 [0:16383];
  reg [7:0] banks_29_mem_symbol3 [0:16383];
  reg [7:0] banks_29_mem_symbol4 [0:16383];
  reg [7:0] banks_29_mem_symbol5 [0:16383];
  reg [7:0] banks_29_mem_symbol6 [0:16383];
  reg [7:0] banks_29_mem_symbol7 [0:16383];
  reg [7:0] banks_29_mem_symbol8 [0:16383];
  reg [7:0] banks_29_mem_symbol9 [0:16383];
  reg [7:0] banks_29_mem_symbol10 [0:16383];
  reg [7:0] banks_29_mem_symbol11 [0:16383];
  reg [7:0] banks_29_mem_symbol12 [0:16383];
  reg [7:0] banks_29_mem_symbol13 [0:16383];
  reg [7:0] banks_29_mem_symbol14 [0:16383];
  reg [7:0] banks_29_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_29_memsymbol_read;
  reg [7:0] _zz_banks_29_memsymbol_read_1;
  reg [7:0] _zz_banks_29_memsymbol_read_2;
  reg [7:0] _zz_banks_29_memsymbol_read_3;
  reg [7:0] _zz_banks_29_memsymbol_read_4;
  reg [7:0] _zz_banks_29_memsymbol_read_5;
  reg [7:0] _zz_banks_29_memsymbol_read_6;
  reg [7:0] _zz_banks_29_memsymbol_read_7;
  reg [7:0] _zz_banks_29_memsymbol_read_8;
  reg [7:0] _zz_banks_29_memsymbol_read_9;
  reg [7:0] _zz_banks_29_memsymbol_read_10;
  reg [7:0] _zz_banks_29_memsymbol_read_11;
  reg [7:0] _zz_banks_29_memsymbol_read_12;
  reg [7:0] _zz_banks_29_memsymbol_read_13;
  reg [7:0] _zz_banks_29_memsymbol_read_14;
  reg [7:0] _zz_banks_29_memsymbol_read_15;
  reg [7:0] banks_30_mem_symbol0 [0:16383];
  reg [7:0] banks_30_mem_symbol1 [0:16383];
  reg [7:0] banks_30_mem_symbol2 [0:16383];
  reg [7:0] banks_30_mem_symbol3 [0:16383];
  reg [7:0] banks_30_mem_symbol4 [0:16383];
  reg [7:0] banks_30_mem_symbol5 [0:16383];
  reg [7:0] banks_30_mem_symbol6 [0:16383];
  reg [7:0] banks_30_mem_symbol7 [0:16383];
  reg [7:0] banks_30_mem_symbol8 [0:16383];
  reg [7:0] banks_30_mem_symbol9 [0:16383];
  reg [7:0] banks_30_mem_symbol10 [0:16383];
  reg [7:0] banks_30_mem_symbol11 [0:16383];
  reg [7:0] banks_30_mem_symbol12 [0:16383];
  reg [7:0] banks_30_mem_symbol13 [0:16383];
  reg [7:0] banks_30_mem_symbol14 [0:16383];
  reg [7:0] banks_30_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_30_memsymbol_read;
  reg [7:0] _zz_banks_30_memsymbol_read_1;
  reg [7:0] _zz_banks_30_memsymbol_read_2;
  reg [7:0] _zz_banks_30_memsymbol_read_3;
  reg [7:0] _zz_banks_30_memsymbol_read_4;
  reg [7:0] _zz_banks_30_memsymbol_read_5;
  reg [7:0] _zz_banks_30_memsymbol_read_6;
  reg [7:0] _zz_banks_30_memsymbol_read_7;
  reg [7:0] _zz_banks_30_memsymbol_read_8;
  reg [7:0] _zz_banks_30_memsymbol_read_9;
  reg [7:0] _zz_banks_30_memsymbol_read_10;
  reg [7:0] _zz_banks_30_memsymbol_read_11;
  reg [7:0] _zz_banks_30_memsymbol_read_12;
  reg [7:0] _zz_banks_30_memsymbol_read_13;
  reg [7:0] _zz_banks_30_memsymbol_read_14;
  reg [7:0] _zz_banks_30_memsymbol_read_15;
  reg [7:0] banks_31_mem_symbol0 [0:16383];
  reg [7:0] banks_31_mem_symbol1 [0:16383];
  reg [7:0] banks_31_mem_symbol2 [0:16383];
  reg [7:0] banks_31_mem_symbol3 [0:16383];
  reg [7:0] banks_31_mem_symbol4 [0:16383];
  reg [7:0] banks_31_mem_symbol5 [0:16383];
  reg [7:0] banks_31_mem_symbol6 [0:16383];
  reg [7:0] banks_31_mem_symbol7 [0:16383];
  reg [7:0] banks_31_mem_symbol8 [0:16383];
  reg [7:0] banks_31_mem_symbol9 [0:16383];
  reg [7:0] banks_31_mem_symbol10 [0:16383];
  reg [7:0] banks_31_mem_symbol11 [0:16383];
  reg [7:0] banks_31_mem_symbol12 [0:16383];
  reg [7:0] banks_31_mem_symbol13 [0:16383];
  reg [7:0] banks_31_mem_symbol14 [0:16383];
  reg [7:0] banks_31_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_31_memsymbol_read;
  reg [7:0] _zz_banks_31_memsymbol_read_1;
  reg [7:0] _zz_banks_31_memsymbol_read_2;
  reg [7:0] _zz_banks_31_memsymbol_read_3;
  reg [7:0] _zz_banks_31_memsymbol_read_4;
  reg [7:0] _zz_banks_31_memsymbol_read_5;
  reg [7:0] _zz_banks_31_memsymbol_read_6;
  reg [7:0] _zz_banks_31_memsymbol_read_7;
  reg [7:0] _zz_banks_31_memsymbol_read_8;
  reg [7:0] _zz_banks_31_memsymbol_read_9;
  reg [7:0] _zz_banks_31_memsymbol_read_10;
  reg [7:0] _zz_banks_31_memsymbol_read_11;
  reg [7:0] _zz_banks_31_memsymbol_read_12;
  reg [7:0] _zz_banks_31_memsymbol_read_13;
  reg [7:0] _zz_banks_31_memsymbol_read_14;
  reg [7:0] _zz_banks_31_memsymbol_read_15;

  assign _zz_banks_0_rdData = 1'b1;
  assign _zz_banks_1_rdData = 1'b1;
  assign _zz_banks_2_rdData = 1'b1;
  assign _zz_banks_3_rdData = 1'b1;
  assign _zz_banks_4_rdData = 1'b1;
  assign _zz_banks_5_rdData = 1'b1;
  assign _zz_banks_6_rdData = 1'b1;
  assign _zz_banks_7_rdData = 1'b1;
  assign _zz_banks_8_rdData = 1'b1;
  assign _zz_banks_9_rdData = 1'b1;
  assign _zz_banks_10_rdData = 1'b1;
  assign _zz_banks_11_rdData = 1'b1;
  assign _zz_banks_12_rdData = 1'b1;
  assign _zz_banks_13_rdData = 1'b1;
  assign _zz_banks_14_rdData = 1'b1;
  assign _zz_banks_15_rdData = 1'b1;
  assign _zz_banks_16_rdData = 1'b1;
  assign _zz_banks_17_rdData = 1'b1;
  assign _zz_banks_18_rdData = 1'b1;
  assign _zz_banks_19_rdData = 1'b1;
  assign _zz_banks_20_rdData = 1'b1;
  assign _zz_banks_21_rdData = 1'b1;
  assign _zz_banks_22_rdData = 1'b1;
  assign _zz_banks_23_rdData = 1'b1;
  assign _zz_banks_24_rdData = 1'b1;
  assign _zz_banks_25_rdData = 1'b1;
  assign _zz_banks_26_rdData = 1'b1;
  assign _zz_banks_27_rdData = 1'b1;
  assign _zz_banks_28_rdData = 1'b1;
  assign _zz_banks_29_rdData = 1'b1;
  assign _zz_banks_30_rdData = 1'b1;
  assign _zz_banks_31_rdData = 1'b1;
  always @(*) begin
    banks_0_mem_spinal_port0 = {_zz_banks_0_memsymbol_read_15, _zz_banks_0_memsymbol_read_14, _zz_banks_0_memsymbol_read_13, _zz_banks_0_memsymbol_read_12, _zz_banks_0_memsymbol_read_11, _zz_banks_0_memsymbol_read_10, _zz_banks_0_memsymbol_read_9, _zz_banks_0_memsymbol_read_8, _zz_banks_0_memsymbol_read_7, _zz_banks_0_memsymbol_read_6, _zz_banks_0_memsymbol_read_5, _zz_banks_0_memsymbol_read_4, _zz_banks_0_memsymbol_read_3, _zz_banks_0_memsymbol_read_2, _zz_banks_0_memsymbol_read_1, _zz_banks_0_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_0_rdData) begin
      _zz_banks_0_memsymbol_read <= banks_0_mem_symbol0[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_1 <= banks_0_mem_symbol1[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_2 <= banks_0_mem_symbol2[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_3 <= banks_0_mem_symbol3[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_4 <= banks_0_mem_symbol4[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_5 <= banks_0_mem_symbol5[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_6 <= banks_0_mem_symbol6[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_7 <= banks_0_mem_symbol7[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_8 <= banks_0_mem_symbol8[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_9 <= banks_0_mem_symbol9[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_10 <= banks_0_mem_symbol10[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_11 <= banks_0_mem_symbol11[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_12 <= banks_0_mem_symbol12[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_13 <= banks_0_mem_symbol13[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_14 <= banks_0_mem_symbol14[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_15 <= banks_0_mem_symbol15[banks_0_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_0_sramWrMask[0] && _zz_64) begin
      banks_0_mem_symbol0[banks_0_sramAddr] <= banks_0_sramWrData[7 : 0];
    end
    if(banks_0_sramWrMask[1] && _zz_64) begin
      banks_0_mem_symbol1[banks_0_sramAddr] <= banks_0_sramWrData[15 : 8];
    end
    if(banks_0_sramWrMask[2] && _zz_64) begin
      banks_0_mem_symbol2[banks_0_sramAddr] <= banks_0_sramWrData[23 : 16];
    end
    if(banks_0_sramWrMask[3] && _zz_64) begin
      banks_0_mem_symbol3[banks_0_sramAddr] <= banks_0_sramWrData[31 : 24];
    end
    if(banks_0_sramWrMask[4] && _zz_64) begin
      banks_0_mem_symbol4[banks_0_sramAddr] <= banks_0_sramWrData[39 : 32];
    end
    if(banks_0_sramWrMask[5] && _zz_64) begin
      banks_0_mem_symbol5[banks_0_sramAddr] <= banks_0_sramWrData[47 : 40];
    end
    if(banks_0_sramWrMask[6] && _zz_64) begin
      banks_0_mem_symbol6[banks_0_sramAddr] <= banks_0_sramWrData[55 : 48];
    end
    if(banks_0_sramWrMask[7] && _zz_64) begin
      banks_0_mem_symbol7[banks_0_sramAddr] <= banks_0_sramWrData[63 : 56];
    end
    if(banks_0_sramWrMask[8] && _zz_64) begin
      banks_0_mem_symbol8[banks_0_sramAddr] <= banks_0_sramWrData[71 : 64];
    end
    if(banks_0_sramWrMask[9] && _zz_64) begin
      banks_0_mem_symbol9[banks_0_sramAddr] <= banks_0_sramWrData[79 : 72];
    end
    if(banks_0_sramWrMask[10] && _zz_64) begin
      banks_0_mem_symbol10[banks_0_sramAddr] <= banks_0_sramWrData[87 : 80];
    end
    if(banks_0_sramWrMask[11] && _zz_64) begin
      banks_0_mem_symbol11[banks_0_sramAddr] <= banks_0_sramWrData[95 : 88];
    end
    if(banks_0_sramWrMask[12] && _zz_64) begin
      banks_0_mem_symbol12[banks_0_sramAddr] <= banks_0_sramWrData[103 : 96];
    end
    if(banks_0_sramWrMask[13] && _zz_64) begin
      banks_0_mem_symbol13[banks_0_sramAddr] <= banks_0_sramWrData[111 : 104];
    end
    if(banks_0_sramWrMask[14] && _zz_64) begin
      banks_0_mem_symbol14[banks_0_sramAddr] <= banks_0_sramWrData[119 : 112];
    end
    if(banks_0_sramWrMask[15] && _zz_64) begin
      banks_0_mem_symbol15[banks_0_sramAddr] <= banks_0_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_63) begin
      banks_0_mem_symbol0[banks_0_sramAddr] <= banks_0_sramWrData[7 : 0];
    end
    if(_zz_63) begin
      banks_0_mem_symbol1[banks_0_sramAddr] <= banks_0_sramWrData[15 : 8];
    end
    if(_zz_63) begin
      banks_0_mem_symbol2[banks_0_sramAddr] <= banks_0_sramWrData[23 : 16];
    end
    if(_zz_63) begin
      banks_0_mem_symbol3[banks_0_sramAddr] <= banks_0_sramWrData[31 : 24];
    end
    if(_zz_63) begin
      banks_0_mem_symbol4[banks_0_sramAddr] <= banks_0_sramWrData[39 : 32];
    end
    if(_zz_63) begin
      banks_0_mem_symbol5[banks_0_sramAddr] <= banks_0_sramWrData[47 : 40];
    end
    if(_zz_63) begin
      banks_0_mem_symbol6[banks_0_sramAddr] <= banks_0_sramWrData[55 : 48];
    end
    if(_zz_63) begin
      banks_0_mem_symbol7[banks_0_sramAddr] <= banks_0_sramWrData[63 : 56];
    end
    if(_zz_63) begin
      banks_0_mem_symbol8[banks_0_sramAddr] <= banks_0_sramWrData[71 : 64];
    end
    if(_zz_63) begin
      banks_0_mem_symbol9[banks_0_sramAddr] <= banks_0_sramWrData[79 : 72];
    end
    if(_zz_63) begin
      banks_0_mem_symbol10[banks_0_sramAddr] <= banks_0_sramWrData[87 : 80];
    end
    if(_zz_63) begin
      banks_0_mem_symbol11[banks_0_sramAddr] <= banks_0_sramWrData[95 : 88];
    end
    if(_zz_63) begin
      banks_0_mem_symbol12[banks_0_sramAddr] <= banks_0_sramWrData[103 : 96];
    end
    if(_zz_63) begin
      banks_0_mem_symbol13[banks_0_sramAddr] <= banks_0_sramWrData[111 : 104];
    end
    if(_zz_63) begin
      banks_0_mem_symbol14[banks_0_sramAddr] <= banks_0_sramWrData[119 : 112];
    end
    if(_zz_63) begin
      banks_0_mem_symbol15[banks_0_sramAddr] <= banks_0_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_1_mem_spinal_port0 = {_zz_banks_1_memsymbol_read_15, _zz_banks_1_memsymbol_read_14, _zz_banks_1_memsymbol_read_13, _zz_banks_1_memsymbol_read_12, _zz_banks_1_memsymbol_read_11, _zz_banks_1_memsymbol_read_10, _zz_banks_1_memsymbol_read_9, _zz_banks_1_memsymbol_read_8, _zz_banks_1_memsymbol_read_7, _zz_banks_1_memsymbol_read_6, _zz_banks_1_memsymbol_read_5, _zz_banks_1_memsymbol_read_4, _zz_banks_1_memsymbol_read_3, _zz_banks_1_memsymbol_read_2, _zz_banks_1_memsymbol_read_1, _zz_banks_1_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_1_rdData) begin
      _zz_banks_1_memsymbol_read <= banks_1_mem_symbol0[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_1 <= banks_1_mem_symbol1[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_2 <= banks_1_mem_symbol2[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_3 <= banks_1_mem_symbol3[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_4 <= banks_1_mem_symbol4[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_5 <= banks_1_mem_symbol5[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_6 <= banks_1_mem_symbol6[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_7 <= banks_1_mem_symbol7[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_8 <= banks_1_mem_symbol8[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_9 <= banks_1_mem_symbol9[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_10 <= banks_1_mem_symbol10[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_11 <= banks_1_mem_symbol11[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_12 <= banks_1_mem_symbol12[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_13 <= banks_1_mem_symbol13[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_14 <= banks_1_mem_symbol14[banks_1_sramAddr];
      _zz_banks_1_memsymbol_read_15 <= banks_1_mem_symbol15[banks_1_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_1_sramWrMask[0] && _zz_62) begin
      banks_1_mem_symbol0[banks_1_sramAddr] <= banks_1_sramWrData[7 : 0];
    end
    if(banks_1_sramWrMask[1] && _zz_62) begin
      banks_1_mem_symbol1[banks_1_sramAddr] <= banks_1_sramWrData[15 : 8];
    end
    if(banks_1_sramWrMask[2] && _zz_62) begin
      banks_1_mem_symbol2[banks_1_sramAddr] <= banks_1_sramWrData[23 : 16];
    end
    if(banks_1_sramWrMask[3] && _zz_62) begin
      banks_1_mem_symbol3[banks_1_sramAddr] <= banks_1_sramWrData[31 : 24];
    end
    if(banks_1_sramWrMask[4] && _zz_62) begin
      banks_1_mem_symbol4[banks_1_sramAddr] <= banks_1_sramWrData[39 : 32];
    end
    if(banks_1_sramWrMask[5] && _zz_62) begin
      banks_1_mem_symbol5[banks_1_sramAddr] <= banks_1_sramWrData[47 : 40];
    end
    if(banks_1_sramWrMask[6] && _zz_62) begin
      banks_1_mem_symbol6[banks_1_sramAddr] <= banks_1_sramWrData[55 : 48];
    end
    if(banks_1_sramWrMask[7] && _zz_62) begin
      banks_1_mem_symbol7[banks_1_sramAddr] <= banks_1_sramWrData[63 : 56];
    end
    if(banks_1_sramWrMask[8] && _zz_62) begin
      banks_1_mem_symbol8[banks_1_sramAddr] <= banks_1_sramWrData[71 : 64];
    end
    if(banks_1_sramWrMask[9] && _zz_62) begin
      banks_1_mem_symbol9[banks_1_sramAddr] <= banks_1_sramWrData[79 : 72];
    end
    if(banks_1_sramWrMask[10] && _zz_62) begin
      banks_1_mem_symbol10[banks_1_sramAddr] <= banks_1_sramWrData[87 : 80];
    end
    if(banks_1_sramWrMask[11] && _zz_62) begin
      banks_1_mem_symbol11[banks_1_sramAddr] <= banks_1_sramWrData[95 : 88];
    end
    if(banks_1_sramWrMask[12] && _zz_62) begin
      banks_1_mem_symbol12[banks_1_sramAddr] <= banks_1_sramWrData[103 : 96];
    end
    if(banks_1_sramWrMask[13] && _zz_62) begin
      banks_1_mem_symbol13[banks_1_sramAddr] <= banks_1_sramWrData[111 : 104];
    end
    if(banks_1_sramWrMask[14] && _zz_62) begin
      banks_1_mem_symbol14[banks_1_sramAddr] <= banks_1_sramWrData[119 : 112];
    end
    if(banks_1_sramWrMask[15] && _zz_62) begin
      banks_1_mem_symbol15[banks_1_sramAddr] <= banks_1_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_61) begin
      banks_1_mem_symbol0[banks_1_sramAddr] <= banks_1_sramWrData[7 : 0];
    end
    if(_zz_61) begin
      banks_1_mem_symbol1[banks_1_sramAddr] <= banks_1_sramWrData[15 : 8];
    end
    if(_zz_61) begin
      banks_1_mem_symbol2[banks_1_sramAddr] <= banks_1_sramWrData[23 : 16];
    end
    if(_zz_61) begin
      banks_1_mem_symbol3[banks_1_sramAddr] <= banks_1_sramWrData[31 : 24];
    end
    if(_zz_61) begin
      banks_1_mem_symbol4[banks_1_sramAddr] <= banks_1_sramWrData[39 : 32];
    end
    if(_zz_61) begin
      banks_1_mem_symbol5[banks_1_sramAddr] <= banks_1_sramWrData[47 : 40];
    end
    if(_zz_61) begin
      banks_1_mem_symbol6[banks_1_sramAddr] <= banks_1_sramWrData[55 : 48];
    end
    if(_zz_61) begin
      banks_1_mem_symbol7[banks_1_sramAddr] <= banks_1_sramWrData[63 : 56];
    end
    if(_zz_61) begin
      banks_1_mem_symbol8[banks_1_sramAddr] <= banks_1_sramWrData[71 : 64];
    end
    if(_zz_61) begin
      banks_1_mem_symbol9[banks_1_sramAddr] <= banks_1_sramWrData[79 : 72];
    end
    if(_zz_61) begin
      banks_1_mem_symbol10[banks_1_sramAddr] <= banks_1_sramWrData[87 : 80];
    end
    if(_zz_61) begin
      banks_1_mem_symbol11[banks_1_sramAddr] <= banks_1_sramWrData[95 : 88];
    end
    if(_zz_61) begin
      banks_1_mem_symbol12[banks_1_sramAddr] <= banks_1_sramWrData[103 : 96];
    end
    if(_zz_61) begin
      banks_1_mem_symbol13[banks_1_sramAddr] <= banks_1_sramWrData[111 : 104];
    end
    if(_zz_61) begin
      banks_1_mem_symbol14[banks_1_sramAddr] <= banks_1_sramWrData[119 : 112];
    end
    if(_zz_61) begin
      banks_1_mem_symbol15[banks_1_sramAddr] <= banks_1_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_2_mem_spinal_port0 = {_zz_banks_2_memsymbol_read_15, _zz_banks_2_memsymbol_read_14, _zz_banks_2_memsymbol_read_13, _zz_banks_2_memsymbol_read_12, _zz_banks_2_memsymbol_read_11, _zz_banks_2_memsymbol_read_10, _zz_banks_2_memsymbol_read_9, _zz_banks_2_memsymbol_read_8, _zz_banks_2_memsymbol_read_7, _zz_banks_2_memsymbol_read_6, _zz_banks_2_memsymbol_read_5, _zz_banks_2_memsymbol_read_4, _zz_banks_2_memsymbol_read_3, _zz_banks_2_memsymbol_read_2, _zz_banks_2_memsymbol_read_1, _zz_banks_2_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_2_rdData) begin
      _zz_banks_2_memsymbol_read <= banks_2_mem_symbol0[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_1 <= banks_2_mem_symbol1[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_2 <= banks_2_mem_symbol2[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_3 <= banks_2_mem_symbol3[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_4 <= banks_2_mem_symbol4[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_5 <= banks_2_mem_symbol5[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_6 <= banks_2_mem_symbol6[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_7 <= banks_2_mem_symbol7[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_8 <= banks_2_mem_symbol8[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_9 <= banks_2_mem_symbol9[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_10 <= banks_2_mem_symbol10[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_11 <= banks_2_mem_symbol11[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_12 <= banks_2_mem_symbol12[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_13 <= banks_2_mem_symbol13[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_14 <= banks_2_mem_symbol14[banks_2_sramAddr];
      _zz_banks_2_memsymbol_read_15 <= banks_2_mem_symbol15[banks_2_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_2_sramWrMask[0] && _zz_60) begin
      banks_2_mem_symbol0[banks_2_sramAddr] <= banks_2_sramWrData[7 : 0];
    end
    if(banks_2_sramWrMask[1] && _zz_60) begin
      banks_2_mem_symbol1[banks_2_sramAddr] <= banks_2_sramWrData[15 : 8];
    end
    if(banks_2_sramWrMask[2] && _zz_60) begin
      banks_2_mem_symbol2[banks_2_sramAddr] <= banks_2_sramWrData[23 : 16];
    end
    if(banks_2_sramWrMask[3] && _zz_60) begin
      banks_2_mem_symbol3[banks_2_sramAddr] <= banks_2_sramWrData[31 : 24];
    end
    if(banks_2_sramWrMask[4] && _zz_60) begin
      banks_2_mem_symbol4[banks_2_sramAddr] <= banks_2_sramWrData[39 : 32];
    end
    if(banks_2_sramWrMask[5] && _zz_60) begin
      banks_2_mem_symbol5[banks_2_sramAddr] <= banks_2_sramWrData[47 : 40];
    end
    if(banks_2_sramWrMask[6] && _zz_60) begin
      banks_2_mem_symbol6[banks_2_sramAddr] <= banks_2_sramWrData[55 : 48];
    end
    if(banks_2_sramWrMask[7] && _zz_60) begin
      banks_2_mem_symbol7[banks_2_sramAddr] <= banks_2_sramWrData[63 : 56];
    end
    if(banks_2_sramWrMask[8] && _zz_60) begin
      banks_2_mem_symbol8[banks_2_sramAddr] <= banks_2_sramWrData[71 : 64];
    end
    if(banks_2_sramWrMask[9] && _zz_60) begin
      banks_2_mem_symbol9[banks_2_sramAddr] <= banks_2_sramWrData[79 : 72];
    end
    if(banks_2_sramWrMask[10] && _zz_60) begin
      banks_2_mem_symbol10[banks_2_sramAddr] <= banks_2_sramWrData[87 : 80];
    end
    if(banks_2_sramWrMask[11] && _zz_60) begin
      banks_2_mem_symbol11[banks_2_sramAddr] <= banks_2_sramWrData[95 : 88];
    end
    if(banks_2_sramWrMask[12] && _zz_60) begin
      banks_2_mem_symbol12[banks_2_sramAddr] <= banks_2_sramWrData[103 : 96];
    end
    if(banks_2_sramWrMask[13] && _zz_60) begin
      banks_2_mem_symbol13[banks_2_sramAddr] <= banks_2_sramWrData[111 : 104];
    end
    if(banks_2_sramWrMask[14] && _zz_60) begin
      banks_2_mem_symbol14[banks_2_sramAddr] <= banks_2_sramWrData[119 : 112];
    end
    if(banks_2_sramWrMask[15] && _zz_60) begin
      banks_2_mem_symbol15[banks_2_sramAddr] <= banks_2_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_59) begin
      banks_2_mem_symbol0[banks_2_sramAddr] <= banks_2_sramWrData[7 : 0];
    end
    if(_zz_59) begin
      banks_2_mem_symbol1[banks_2_sramAddr] <= banks_2_sramWrData[15 : 8];
    end
    if(_zz_59) begin
      banks_2_mem_symbol2[banks_2_sramAddr] <= banks_2_sramWrData[23 : 16];
    end
    if(_zz_59) begin
      banks_2_mem_symbol3[banks_2_sramAddr] <= banks_2_sramWrData[31 : 24];
    end
    if(_zz_59) begin
      banks_2_mem_symbol4[banks_2_sramAddr] <= banks_2_sramWrData[39 : 32];
    end
    if(_zz_59) begin
      banks_2_mem_symbol5[banks_2_sramAddr] <= banks_2_sramWrData[47 : 40];
    end
    if(_zz_59) begin
      banks_2_mem_symbol6[banks_2_sramAddr] <= banks_2_sramWrData[55 : 48];
    end
    if(_zz_59) begin
      banks_2_mem_symbol7[banks_2_sramAddr] <= banks_2_sramWrData[63 : 56];
    end
    if(_zz_59) begin
      banks_2_mem_symbol8[banks_2_sramAddr] <= banks_2_sramWrData[71 : 64];
    end
    if(_zz_59) begin
      banks_2_mem_symbol9[banks_2_sramAddr] <= banks_2_sramWrData[79 : 72];
    end
    if(_zz_59) begin
      banks_2_mem_symbol10[banks_2_sramAddr] <= banks_2_sramWrData[87 : 80];
    end
    if(_zz_59) begin
      banks_2_mem_symbol11[banks_2_sramAddr] <= banks_2_sramWrData[95 : 88];
    end
    if(_zz_59) begin
      banks_2_mem_symbol12[banks_2_sramAddr] <= banks_2_sramWrData[103 : 96];
    end
    if(_zz_59) begin
      banks_2_mem_symbol13[banks_2_sramAddr] <= banks_2_sramWrData[111 : 104];
    end
    if(_zz_59) begin
      banks_2_mem_symbol14[banks_2_sramAddr] <= banks_2_sramWrData[119 : 112];
    end
    if(_zz_59) begin
      banks_2_mem_symbol15[banks_2_sramAddr] <= banks_2_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_3_mem_spinal_port0 = {_zz_banks_3_memsymbol_read_15, _zz_banks_3_memsymbol_read_14, _zz_banks_3_memsymbol_read_13, _zz_banks_3_memsymbol_read_12, _zz_banks_3_memsymbol_read_11, _zz_banks_3_memsymbol_read_10, _zz_banks_3_memsymbol_read_9, _zz_banks_3_memsymbol_read_8, _zz_banks_3_memsymbol_read_7, _zz_banks_3_memsymbol_read_6, _zz_banks_3_memsymbol_read_5, _zz_banks_3_memsymbol_read_4, _zz_banks_3_memsymbol_read_3, _zz_banks_3_memsymbol_read_2, _zz_banks_3_memsymbol_read_1, _zz_banks_3_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_3_rdData) begin
      _zz_banks_3_memsymbol_read <= banks_3_mem_symbol0[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_1 <= banks_3_mem_symbol1[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_2 <= banks_3_mem_symbol2[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_3 <= banks_3_mem_symbol3[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_4 <= banks_3_mem_symbol4[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_5 <= banks_3_mem_symbol5[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_6 <= banks_3_mem_symbol6[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_7 <= banks_3_mem_symbol7[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_8 <= banks_3_mem_symbol8[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_9 <= banks_3_mem_symbol9[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_10 <= banks_3_mem_symbol10[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_11 <= banks_3_mem_symbol11[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_12 <= banks_3_mem_symbol12[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_13 <= banks_3_mem_symbol13[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_14 <= banks_3_mem_symbol14[banks_3_sramAddr];
      _zz_banks_3_memsymbol_read_15 <= banks_3_mem_symbol15[banks_3_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_3_sramWrMask[0] && _zz_58) begin
      banks_3_mem_symbol0[banks_3_sramAddr] <= banks_3_sramWrData[7 : 0];
    end
    if(banks_3_sramWrMask[1] && _zz_58) begin
      banks_3_mem_symbol1[banks_3_sramAddr] <= banks_3_sramWrData[15 : 8];
    end
    if(banks_3_sramWrMask[2] && _zz_58) begin
      banks_3_mem_symbol2[banks_3_sramAddr] <= banks_3_sramWrData[23 : 16];
    end
    if(banks_3_sramWrMask[3] && _zz_58) begin
      banks_3_mem_symbol3[banks_3_sramAddr] <= banks_3_sramWrData[31 : 24];
    end
    if(banks_3_sramWrMask[4] && _zz_58) begin
      banks_3_mem_symbol4[banks_3_sramAddr] <= banks_3_sramWrData[39 : 32];
    end
    if(banks_3_sramWrMask[5] && _zz_58) begin
      banks_3_mem_symbol5[banks_3_sramAddr] <= banks_3_sramWrData[47 : 40];
    end
    if(banks_3_sramWrMask[6] && _zz_58) begin
      banks_3_mem_symbol6[banks_3_sramAddr] <= banks_3_sramWrData[55 : 48];
    end
    if(banks_3_sramWrMask[7] && _zz_58) begin
      banks_3_mem_symbol7[banks_3_sramAddr] <= banks_3_sramWrData[63 : 56];
    end
    if(banks_3_sramWrMask[8] && _zz_58) begin
      banks_3_mem_symbol8[banks_3_sramAddr] <= banks_3_sramWrData[71 : 64];
    end
    if(banks_3_sramWrMask[9] && _zz_58) begin
      banks_3_mem_symbol9[banks_3_sramAddr] <= banks_3_sramWrData[79 : 72];
    end
    if(banks_3_sramWrMask[10] && _zz_58) begin
      banks_3_mem_symbol10[banks_3_sramAddr] <= banks_3_sramWrData[87 : 80];
    end
    if(banks_3_sramWrMask[11] && _zz_58) begin
      banks_3_mem_symbol11[banks_3_sramAddr] <= banks_3_sramWrData[95 : 88];
    end
    if(banks_3_sramWrMask[12] && _zz_58) begin
      banks_3_mem_symbol12[banks_3_sramAddr] <= banks_3_sramWrData[103 : 96];
    end
    if(banks_3_sramWrMask[13] && _zz_58) begin
      banks_3_mem_symbol13[banks_3_sramAddr] <= banks_3_sramWrData[111 : 104];
    end
    if(banks_3_sramWrMask[14] && _zz_58) begin
      banks_3_mem_symbol14[banks_3_sramAddr] <= banks_3_sramWrData[119 : 112];
    end
    if(banks_3_sramWrMask[15] && _zz_58) begin
      banks_3_mem_symbol15[banks_3_sramAddr] <= banks_3_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_57) begin
      banks_3_mem_symbol0[banks_3_sramAddr] <= banks_3_sramWrData[7 : 0];
    end
    if(_zz_57) begin
      banks_3_mem_symbol1[banks_3_sramAddr] <= banks_3_sramWrData[15 : 8];
    end
    if(_zz_57) begin
      banks_3_mem_symbol2[banks_3_sramAddr] <= banks_3_sramWrData[23 : 16];
    end
    if(_zz_57) begin
      banks_3_mem_symbol3[banks_3_sramAddr] <= banks_3_sramWrData[31 : 24];
    end
    if(_zz_57) begin
      banks_3_mem_symbol4[banks_3_sramAddr] <= banks_3_sramWrData[39 : 32];
    end
    if(_zz_57) begin
      banks_3_mem_symbol5[banks_3_sramAddr] <= banks_3_sramWrData[47 : 40];
    end
    if(_zz_57) begin
      banks_3_mem_symbol6[banks_3_sramAddr] <= banks_3_sramWrData[55 : 48];
    end
    if(_zz_57) begin
      banks_3_mem_symbol7[banks_3_sramAddr] <= banks_3_sramWrData[63 : 56];
    end
    if(_zz_57) begin
      banks_3_mem_symbol8[banks_3_sramAddr] <= banks_3_sramWrData[71 : 64];
    end
    if(_zz_57) begin
      banks_3_mem_symbol9[banks_3_sramAddr] <= banks_3_sramWrData[79 : 72];
    end
    if(_zz_57) begin
      banks_3_mem_symbol10[banks_3_sramAddr] <= banks_3_sramWrData[87 : 80];
    end
    if(_zz_57) begin
      banks_3_mem_symbol11[banks_3_sramAddr] <= banks_3_sramWrData[95 : 88];
    end
    if(_zz_57) begin
      banks_3_mem_symbol12[banks_3_sramAddr] <= banks_3_sramWrData[103 : 96];
    end
    if(_zz_57) begin
      banks_3_mem_symbol13[banks_3_sramAddr] <= banks_3_sramWrData[111 : 104];
    end
    if(_zz_57) begin
      banks_3_mem_symbol14[banks_3_sramAddr] <= banks_3_sramWrData[119 : 112];
    end
    if(_zz_57) begin
      banks_3_mem_symbol15[banks_3_sramAddr] <= banks_3_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_4_mem_spinal_port0 = {_zz_banks_4_memsymbol_read_15, _zz_banks_4_memsymbol_read_14, _zz_banks_4_memsymbol_read_13, _zz_banks_4_memsymbol_read_12, _zz_banks_4_memsymbol_read_11, _zz_banks_4_memsymbol_read_10, _zz_banks_4_memsymbol_read_9, _zz_banks_4_memsymbol_read_8, _zz_banks_4_memsymbol_read_7, _zz_banks_4_memsymbol_read_6, _zz_banks_4_memsymbol_read_5, _zz_banks_4_memsymbol_read_4, _zz_banks_4_memsymbol_read_3, _zz_banks_4_memsymbol_read_2, _zz_banks_4_memsymbol_read_1, _zz_banks_4_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_4_rdData) begin
      _zz_banks_4_memsymbol_read <= banks_4_mem_symbol0[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_1 <= banks_4_mem_symbol1[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_2 <= banks_4_mem_symbol2[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_3 <= banks_4_mem_symbol3[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_4 <= banks_4_mem_symbol4[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_5 <= banks_4_mem_symbol5[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_6 <= banks_4_mem_symbol6[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_7 <= banks_4_mem_symbol7[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_8 <= banks_4_mem_symbol8[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_9 <= banks_4_mem_symbol9[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_10 <= banks_4_mem_symbol10[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_11 <= banks_4_mem_symbol11[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_12 <= banks_4_mem_symbol12[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_13 <= banks_4_mem_symbol13[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_14 <= banks_4_mem_symbol14[banks_4_sramAddr];
      _zz_banks_4_memsymbol_read_15 <= banks_4_mem_symbol15[banks_4_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_4_sramWrMask[0] && _zz_56) begin
      banks_4_mem_symbol0[banks_4_sramAddr] <= banks_4_sramWrData[7 : 0];
    end
    if(banks_4_sramWrMask[1] && _zz_56) begin
      banks_4_mem_symbol1[banks_4_sramAddr] <= banks_4_sramWrData[15 : 8];
    end
    if(banks_4_sramWrMask[2] && _zz_56) begin
      banks_4_mem_symbol2[banks_4_sramAddr] <= banks_4_sramWrData[23 : 16];
    end
    if(banks_4_sramWrMask[3] && _zz_56) begin
      banks_4_mem_symbol3[banks_4_sramAddr] <= banks_4_sramWrData[31 : 24];
    end
    if(banks_4_sramWrMask[4] && _zz_56) begin
      banks_4_mem_symbol4[banks_4_sramAddr] <= banks_4_sramWrData[39 : 32];
    end
    if(banks_4_sramWrMask[5] && _zz_56) begin
      banks_4_mem_symbol5[banks_4_sramAddr] <= banks_4_sramWrData[47 : 40];
    end
    if(banks_4_sramWrMask[6] && _zz_56) begin
      banks_4_mem_symbol6[banks_4_sramAddr] <= banks_4_sramWrData[55 : 48];
    end
    if(banks_4_sramWrMask[7] && _zz_56) begin
      banks_4_mem_symbol7[banks_4_sramAddr] <= banks_4_sramWrData[63 : 56];
    end
    if(banks_4_sramWrMask[8] && _zz_56) begin
      banks_4_mem_symbol8[banks_4_sramAddr] <= banks_4_sramWrData[71 : 64];
    end
    if(banks_4_sramWrMask[9] && _zz_56) begin
      banks_4_mem_symbol9[banks_4_sramAddr] <= banks_4_sramWrData[79 : 72];
    end
    if(banks_4_sramWrMask[10] && _zz_56) begin
      banks_4_mem_symbol10[banks_4_sramAddr] <= banks_4_sramWrData[87 : 80];
    end
    if(banks_4_sramWrMask[11] && _zz_56) begin
      banks_4_mem_symbol11[banks_4_sramAddr] <= banks_4_sramWrData[95 : 88];
    end
    if(banks_4_sramWrMask[12] && _zz_56) begin
      banks_4_mem_symbol12[banks_4_sramAddr] <= banks_4_sramWrData[103 : 96];
    end
    if(banks_4_sramWrMask[13] && _zz_56) begin
      banks_4_mem_symbol13[banks_4_sramAddr] <= banks_4_sramWrData[111 : 104];
    end
    if(banks_4_sramWrMask[14] && _zz_56) begin
      banks_4_mem_symbol14[banks_4_sramAddr] <= banks_4_sramWrData[119 : 112];
    end
    if(banks_4_sramWrMask[15] && _zz_56) begin
      banks_4_mem_symbol15[banks_4_sramAddr] <= banks_4_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_55) begin
      banks_4_mem_symbol0[banks_4_sramAddr] <= banks_4_sramWrData[7 : 0];
    end
    if(_zz_55) begin
      banks_4_mem_symbol1[banks_4_sramAddr] <= banks_4_sramWrData[15 : 8];
    end
    if(_zz_55) begin
      banks_4_mem_symbol2[banks_4_sramAddr] <= banks_4_sramWrData[23 : 16];
    end
    if(_zz_55) begin
      banks_4_mem_symbol3[banks_4_sramAddr] <= banks_4_sramWrData[31 : 24];
    end
    if(_zz_55) begin
      banks_4_mem_symbol4[banks_4_sramAddr] <= banks_4_sramWrData[39 : 32];
    end
    if(_zz_55) begin
      banks_4_mem_symbol5[banks_4_sramAddr] <= banks_4_sramWrData[47 : 40];
    end
    if(_zz_55) begin
      banks_4_mem_symbol6[banks_4_sramAddr] <= banks_4_sramWrData[55 : 48];
    end
    if(_zz_55) begin
      banks_4_mem_symbol7[banks_4_sramAddr] <= banks_4_sramWrData[63 : 56];
    end
    if(_zz_55) begin
      banks_4_mem_symbol8[banks_4_sramAddr] <= banks_4_sramWrData[71 : 64];
    end
    if(_zz_55) begin
      banks_4_mem_symbol9[banks_4_sramAddr] <= banks_4_sramWrData[79 : 72];
    end
    if(_zz_55) begin
      banks_4_mem_symbol10[banks_4_sramAddr] <= banks_4_sramWrData[87 : 80];
    end
    if(_zz_55) begin
      banks_4_mem_symbol11[banks_4_sramAddr] <= banks_4_sramWrData[95 : 88];
    end
    if(_zz_55) begin
      banks_4_mem_symbol12[banks_4_sramAddr] <= banks_4_sramWrData[103 : 96];
    end
    if(_zz_55) begin
      banks_4_mem_symbol13[banks_4_sramAddr] <= banks_4_sramWrData[111 : 104];
    end
    if(_zz_55) begin
      banks_4_mem_symbol14[banks_4_sramAddr] <= banks_4_sramWrData[119 : 112];
    end
    if(_zz_55) begin
      banks_4_mem_symbol15[banks_4_sramAddr] <= banks_4_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_5_mem_spinal_port0 = {_zz_banks_5_memsymbol_read_15, _zz_banks_5_memsymbol_read_14, _zz_banks_5_memsymbol_read_13, _zz_banks_5_memsymbol_read_12, _zz_banks_5_memsymbol_read_11, _zz_banks_5_memsymbol_read_10, _zz_banks_5_memsymbol_read_9, _zz_banks_5_memsymbol_read_8, _zz_banks_5_memsymbol_read_7, _zz_banks_5_memsymbol_read_6, _zz_banks_5_memsymbol_read_5, _zz_banks_5_memsymbol_read_4, _zz_banks_5_memsymbol_read_3, _zz_banks_5_memsymbol_read_2, _zz_banks_5_memsymbol_read_1, _zz_banks_5_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_5_rdData) begin
      _zz_banks_5_memsymbol_read <= banks_5_mem_symbol0[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_1 <= banks_5_mem_symbol1[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_2 <= banks_5_mem_symbol2[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_3 <= banks_5_mem_symbol3[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_4 <= banks_5_mem_symbol4[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_5 <= banks_5_mem_symbol5[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_6 <= banks_5_mem_symbol6[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_7 <= banks_5_mem_symbol7[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_8 <= banks_5_mem_symbol8[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_9 <= banks_5_mem_symbol9[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_10 <= banks_5_mem_symbol10[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_11 <= banks_5_mem_symbol11[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_12 <= banks_5_mem_symbol12[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_13 <= banks_5_mem_symbol13[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_14 <= banks_5_mem_symbol14[banks_5_sramAddr];
      _zz_banks_5_memsymbol_read_15 <= banks_5_mem_symbol15[banks_5_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_5_sramWrMask[0] && _zz_54) begin
      banks_5_mem_symbol0[banks_5_sramAddr] <= banks_5_sramWrData[7 : 0];
    end
    if(banks_5_sramWrMask[1] && _zz_54) begin
      banks_5_mem_symbol1[banks_5_sramAddr] <= banks_5_sramWrData[15 : 8];
    end
    if(banks_5_sramWrMask[2] && _zz_54) begin
      banks_5_mem_symbol2[banks_5_sramAddr] <= banks_5_sramWrData[23 : 16];
    end
    if(banks_5_sramWrMask[3] && _zz_54) begin
      banks_5_mem_symbol3[banks_5_sramAddr] <= banks_5_sramWrData[31 : 24];
    end
    if(banks_5_sramWrMask[4] && _zz_54) begin
      banks_5_mem_symbol4[banks_5_sramAddr] <= banks_5_sramWrData[39 : 32];
    end
    if(banks_5_sramWrMask[5] && _zz_54) begin
      banks_5_mem_symbol5[banks_5_sramAddr] <= banks_5_sramWrData[47 : 40];
    end
    if(banks_5_sramWrMask[6] && _zz_54) begin
      banks_5_mem_symbol6[banks_5_sramAddr] <= banks_5_sramWrData[55 : 48];
    end
    if(banks_5_sramWrMask[7] && _zz_54) begin
      banks_5_mem_symbol7[banks_5_sramAddr] <= banks_5_sramWrData[63 : 56];
    end
    if(banks_5_sramWrMask[8] && _zz_54) begin
      banks_5_mem_symbol8[banks_5_sramAddr] <= banks_5_sramWrData[71 : 64];
    end
    if(banks_5_sramWrMask[9] && _zz_54) begin
      banks_5_mem_symbol9[banks_5_sramAddr] <= banks_5_sramWrData[79 : 72];
    end
    if(banks_5_sramWrMask[10] && _zz_54) begin
      banks_5_mem_symbol10[banks_5_sramAddr] <= banks_5_sramWrData[87 : 80];
    end
    if(banks_5_sramWrMask[11] && _zz_54) begin
      banks_5_mem_symbol11[banks_5_sramAddr] <= banks_5_sramWrData[95 : 88];
    end
    if(banks_5_sramWrMask[12] && _zz_54) begin
      banks_5_mem_symbol12[banks_5_sramAddr] <= banks_5_sramWrData[103 : 96];
    end
    if(banks_5_sramWrMask[13] && _zz_54) begin
      banks_5_mem_symbol13[banks_5_sramAddr] <= banks_5_sramWrData[111 : 104];
    end
    if(banks_5_sramWrMask[14] && _zz_54) begin
      banks_5_mem_symbol14[banks_5_sramAddr] <= banks_5_sramWrData[119 : 112];
    end
    if(banks_5_sramWrMask[15] && _zz_54) begin
      banks_5_mem_symbol15[banks_5_sramAddr] <= banks_5_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_53) begin
      banks_5_mem_symbol0[banks_5_sramAddr] <= banks_5_sramWrData[7 : 0];
    end
    if(_zz_53) begin
      banks_5_mem_symbol1[banks_5_sramAddr] <= banks_5_sramWrData[15 : 8];
    end
    if(_zz_53) begin
      banks_5_mem_symbol2[banks_5_sramAddr] <= banks_5_sramWrData[23 : 16];
    end
    if(_zz_53) begin
      banks_5_mem_symbol3[banks_5_sramAddr] <= banks_5_sramWrData[31 : 24];
    end
    if(_zz_53) begin
      banks_5_mem_symbol4[banks_5_sramAddr] <= banks_5_sramWrData[39 : 32];
    end
    if(_zz_53) begin
      banks_5_mem_symbol5[banks_5_sramAddr] <= banks_5_sramWrData[47 : 40];
    end
    if(_zz_53) begin
      banks_5_mem_symbol6[banks_5_sramAddr] <= banks_5_sramWrData[55 : 48];
    end
    if(_zz_53) begin
      banks_5_mem_symbol7[banks_5_sramAddr] <= banks_5_sramWrData[63 : 56];
    end
    if(_zz_53) begin
      banks_5_mem_symbol8[banks_5_sramAddr] <= banks_5_sramWrData[71 : 64];
    end
    if(_zz_53) begin
      banks_5_mem_symbol9[banks_5_sramAddr] <= banks_5_sramWrData[79 : 72];
    end
    if(_zz_53) begin
      banks_5_mem_symbol10[banks_5_sramAddr] <= banks_5_sramWrData[87 : 80];
    end
    if(_zz_53) begin
      banks_5_mem_symbol11[banks_5_sramAddr] <= banks_5_sramWrData[95 : 88];
    end
    if(_zz_53) begin
      banks_5_mem_symbol12[banks_5_sramAddr] <= banks_5_sramWrData[103 : 96];
    end
    if(_zz_53) begin
      banks_5_mem_symbol13[banks_5_sramAddr] <= banks_5_sramWrData[111 : 104];
    end
    if(_zz_53) begin
      banks_5_mem_symbol14[banks_5_sramAddr] <= banks_5_sramWrData[119 : 112];
    end
    if(_zz_53) begin
      banks_5_mem_symbol15[banks_5_sramAddr] <= banks_5_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_6_mem_spinal_port0 = {_zz_banks_6_memsymbol_read_15, _zz_banks_6_memsymbol_read_14, _zz_banks_6_memsymbol_read_13, _zz_banks_6_memsymbol_read_12, _zz_banks_6_memsymbol_read_11, _zz_banks_6_memsymbol_read_10, _zz_banks_6_memsymbol_read_9, _zz_banks_6_memsymbol_read_8, _zz_banks_6_memsymbol_read_7, _zz_banks_6_memsymbol_read_6, _zz_banks_6_memsymbol_read_5, _zz_banks_6_memsymbol_read_4, _zz_banks_6_memsymbol_read_3, _zz_banks_6_memsymbol_read_2, _zz_banks_6_memsymbol_read_1, _zz_banks_6_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_6_rdData) begin
      _zz_banks_6_memsymbol_read <= banks_6_mem_symbol0[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_1 <= banks_6_mem_symbol1[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_2 <= banks_6_mem_symbol2[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_3 <= banks_6_mem_symbol3[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_4 <= banks_6_mem_symbol4[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_5 <= banks_6_mem_symbol5[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_6 <= banks_6_mem_symbol6[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_7 <= banks_6_mem_symbol7[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_8 <= banks_6_mem_symbol8[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_9 <= banks_6_mem_symbol9[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_10 <= banks_6_mem_symbol10[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_11 <= banks_6_mem_symbol11[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_12 <= banks_6_mem_symbol12[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_13 <= banks_6_mem_symbol13[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_14 <= banks_6_mem_symbol14[banks_6_sramAddr];
      _zz_banks_6_memsymbol_read_15 <= banks_6_mem_symbol15[banks_6_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_6_sramWrMask[0] && _zz_52) begin
      banks_6_mem_symbol0[banks_6_sramAddr] <= banks_6_sramWrData[7 : 0];
    end
    if(banks_6_sramWrMask[1] && _zz_52) begin
      banks_6_mem_symbol1[banks_6_sramAddr] <= banks_6_sramWrData[15 : 8];
    end
    if(banks_6_sramWrMask[2] && _zz_52) begin
      banks_6_mem_symbol2[banks_6_sramAddr] <= banks_6_sramWrData[23 : 16];
    end
    if(banks_6_sramWrMask[3] && _zz_52) begin
      banks_6_mem_symbol3[banks_6_sramAddr] <= banks_6_sramWrData[31 : 24];
    end
    if(banks_6_sramWrMask[4] && _zz_52) begin
      banks_6_mem_symbol4[banks_6_sramAddr] <= banks_6_sramWrData[39 : 32];
    end
    if(banks_6_sramWrMask[5] && _zz_52) begin
      banks_6_mem_symbol5[banks_6_sramAddr] <= banks_6_sramWrData[47 : 40];
    end
    if(banks_6_sramWrMask[6] && _zz_52) begin
      banks_6_mem_symbol6[banks_6_sramAddr] <= banks_6_sramWrData[55 : 48];
    end
    if(banks_6_sramWrMask[7] && _zz_52) begin
      banks_6_mem_symbol7[banks_6_sramAddr] <= banks_6_sramWrData[63 : 56];
    end
    if(banks_6_sramWrMask[8] && _zz_52) begin
      banks_6_mem_symbol8[banks_6_sramAddr] <= banks_6_sramWrData[71 : 64];
    end
    if(banks_6_sramWrMask[9] && _zz_52) begin
      banks_6_mem_symbol9[banks_6_sramAddr] <= banks_6_sramWrData[79 : 72];
    end
    if(banks_6_sramWrMask[10] && _zz_52) begin
      banks_6_mem_symbol10[banks_6_sramAddr] <= banks_6_sramWrData[87 : 80];
    end
    if(banks_6_sramWrMask[11] && _zz_52) begin
      banks_6_mem_symbol11[banks_6_sramAddr] <= banks_6_sramWrData[95 : 88];
    end
    if(banks_6_sramWrMask[12] && _zz_52) begin
      banks_6_mem_symbol12[banks_6_sramAddr] <= banks_6_sramWrData[103 : 96];
    end
    if(banks_6_sramWrMask[13] && _zz_52) begin
      banks_6_mem_symbol13[banks_6_sramAddr] <= banks_6_sramWrData[111 : 104];
    end
    if(banks_6_sramWrMask[14] && _zz_52) begin
      banks_6_mem_symbol14[banks_6_sramAddr] <= banks_6_sramWrData[119 : 112];
    end
    if(banks_6_sramWrMask[15] && _zz_52) begin
      banks_6_mem_symbol15[banks_6_sramAddr] <= banks_6_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_51) begin
      banks_6_mem_symbol0[banks_6_sramAddr] <= banks_6_sramWrData[7 : 0];
    end
    if(_zz_51) begin
      banks_6_mem_symbol1[banks_6_sramAddr] <= banks_6_sramWrData[15 : 8];
    end
    if(_zz_51) begin
      banks_6_mem_symbol2[banks_6_sramAddr] <= banks_6_sramWrData[23 : 16];
    end
    if(_zz_51) begin
      banks_6_mem_symbol3[banks_6_sramAddr] <= banks_6_sramWrData[31 : 24];
    end
    if(_zz_51) begin
      banks_6_mem_symbol4[banks_6_sramAddr] <= banks_6_sramWrData[39 : 32];
    end
    if(_zz_51) begin
      banks_6_mem_symbol5[banks_6_sramAddr] <= banks_6_sramWrData[47 : 40];
    end
    if(_zz_51) begin
      banks_6_mem_symbol6[banks_6_sramAddr] <= banks_6_sramWrData[55 : 48];
    end
    if(_zz_51) begin
      banks_6_mem_symbol7[banks_6_sramAddr] <= banks_6_sramWrData[63 : 56];
    end
    if(_zz_51) begin
      banks_6_mem_symbol8[banks_6_sramAddr] <= banks_6_sramWrData[71 : 64];
    end
    if(_zz_51) begin
      banks_6_mem_symbol9[banks_6_sramAddr] <= banks_6_sramWrData[79 : 72];
    end
    if(_zz_51) begin
      banks_6_mem_symbol10[banks_6_sramAddr] <= banks_6_sramWrData[87 : 80];
    end
    if(_zz_51) begin
      banks_6_mem_symbol11[banks_6_sramAddr] <= banks_6_sramWrData[95 : 88];
    end
    if(_zz_51) begin
      banks_6_mem_symbol12[banks_6_sramAddr] <= banks_6_sramWrData[103 : 96];
    end
    if(_zz_51) begin
      banks_6_mem_symbol13[banks_6_sramAddr] <= banks_6_sramWrData[111 : 104];
    end
    if(_zz_51) begin
      banks_6_mem_symbol14[banks_6_sramAddr] <= banks_6_sramWrData[119 : 112];
    end
    if(_zz_51) begin
      banks_6_mem_symbol15[banks_6_sramAddr] <= banks_6_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_7_mem_spinal_port0 = {_zz_banks_7_memsymbol_read_15, _zz_banks_7_memsymbol_read_14, _zz_banks_7_memsymbol_read_13, _zz_banks_7_memsymbol_read_12, _zz_banks_7_memsymbol_read_11, _zz_banks_7_memsymbol_read_10, _zz_banks_7_memsymbol_read_9, _zz_banks_7_memsymbol_read_8, _zz_banks_7_memsymbol_read_7, _zz_banks_7_memsymbol_read_6, _zz_banks_7_memsymbol_read_5, _zz_banks_7_memsymbol_read_4, _zz_banks_7_memsymbol_read_3, _zz_banks_7_memsymbol_read_2, _zz_banks_7_memsymbol_read_1, _zz_banks_7_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_7_rdData) begin
      _zz_banks_7_memsymbol_read <= banks_7_mem_symbol0[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_1 <= banks_7_mem_symbol1[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_2 <= banks_7_mem_symbol2[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_3 <= banks_7_mem_symbol3[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_4 <= banks_7_mem_symbol4[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_5 <= banks_7_mem_symbol5[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_6 <= banks_7_mem_symbol6[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_7 <= banks_7_mem_symbol7[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_8 <= banks_7_mem_symbol8[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_9 <= banks_7_mem_symbol9[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_10 <= banks_7_mem_symbol10[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_11 <= banks_7_mem_symbol11[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_12 <= banks_7_mem_symbol12[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_13 <= banks_7_mem_symbol13[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_14 <= banks_7_mem_symbol14[banks_7_sramAddr];
      _zz_banks_7_memsymbol_read_15 <= banks_7_mem_symbol15[banks_7_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_7_sramWrMask[0] && _zz_50) begin
      banks_7_mem_symbol0[banks_7_sramAddr] <= banks_7_sramWrData[7 : 0];
    end
    if(banks_7_sramWrMask[1] && _zz_50) begin
      banks_7_mem_symbol1[banks_7_sramAddr] <= banks_7_sramWrData[15 : 8];
    end
    if(banks_7_sramWrMask[2] && _zz_50) begin
      banks_7_mem_symbol2[banks_7_sramAddr] <= banks_7_sramWrData[23 : 16];
    end
    if(banks_7_sramWrMask[3] && _zz_50) begin
      banks_7_mem_symbol3[banks_7_sramAddr] <= banks_7_sramWrData[31 : 24];
    end
    if(banks_7_sramWrMask[4] && _zz_50) begin
      banks_7_mem_symbol4[banks_7_sramAddr] <= banks_7_sramWrData[39 : 32];
    end
    if(banks_7_sramWrMask[5] && _zz_50) begin
      banks_7_mem_symbol5[banks_7_sramAddr] <= banks_7_sramWrData[47 : 40];
    end
    if(banks_7_sramWrMask[6] && _zz_50) begin
      banks_7_mem_symbol6[banks_7_sramAddr] <= banks_7_sramWrData[55 : 48];
    end
    if(banks_7_sramWrMask[7] && _zz_50) begin
      banks_7_mem_symbol7[banks_7_sramAddr] <= banks_7_sramWrData[63 : 56];
    end
    if(banks_7_sramWrMask[8] && _zz_50) begin
      banks_7_mem_symbol8[banks_7_sramAddr] <= banks_7_sramWrData[71 : 64];
    end
    if(banks_7_sramWrMask[9] && _zz_50) begin
      banks_7_mem_symbol9[banks_7_sramAddr] <= banks_7_sramWrData[79 : 72];
    end
    if(banks_7_sramWrMask[10] && _zz_50) begin
      banks_7_mem_symbol10[banks_7_sramAddr] <= banks_7_sramWrData[87 : 80];
    end
    if(banks_7_sramWrMask[11] && _zz_50) begin
      banks_7_mem_symbol11[banks_7_sramAddr] <= banks_7_sramWrData[95 : 88];
    end
    if(banks_7_sramWrMask[12] && _zz_50) begin
      banks_7_mem_symbol12[banks_7_sramAddr] <= banks_7_sramWrData[103 : 96];
    end
    if(banks_7_sramWrMask[13] && _zz_50) begin
      banks_7_mem_symbol13[banks_7_sramAddr] <= banks_7_sramWrData[111 : 104];
    end
    if(banks_7_sramWrMask[14] && _zz_50) begin
      banks_7_mem_symbol14[banks_7_sramAddr] <= banks_7_sramWrData[119 : 112];
    end
    if(banks_7_sramWrMask[15] && _zz_50) begin
      banks_7_mem_symbol15[banks_7_sramAddr] <= banks_7_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_49) begin
      banks_7_mem_symbol0[banks_7_sramAddr] <= banks_7_sramWrData[7 : 0];
    end
    if(_zz_49) begin
      banks_7_mem_symbol1[banks_7_sramAddr] <= banks_7_sramWrData[15 : 8];
    end
    if(_zz_49) begin
      banks_7_mem_symbol2[banks_7_sramAddr] <= banks_7_sramWrData[23 : 16];
    end
    if(_zz_49) begin
      banks_7_mem_symbol3[banks_7_sramAddr] <= banks_7_sramWrData[31 : 24];
    end
    if(_zz_49) begin
      banks_7_mem_symbol4[banks_7_sramAddr] <= banks_7_sramWrData[39 : 32];
    end
    if(_zz_49) begin
      banks_7_mem_symbol5[banks_7_sramAddr] <= banks_7_sramWrData[47 : 40];
    end
    if(_zz_49) begin
      banks_7_mem_symbol6[banks_7_sramAddr] <= banks_7_sramWrData[55 : 48];
    end
    if(_zz_49) begin
      banks_7_mem_symbol7[banks_7_sramAddr] <= banks_7_sramWrData[63 : 56];
    end
    if(_zz_49) begin
      banks_7_mem_symbol8[banks_7_sramAddr] <= banks_7_sramWrData[71 : 64];
    end
    if(_zz_49) begin
      banks_7_mem_symbol9[banks_7_sramAddr] <= banks_7_sramWrData[79 : 72];
    end
    if(_zz_49) begin
      banks_7_mem_symbol10[banks_7_sramAddr] <= banks_7_sramWrData[87 : 80];
    end
    if(_zz_49) begin
      banks_7_mem_symbol11[banks_7_sramAddr] <= banks_7_sramWrData[95 : 88];
    end
    if(_zz_49) begin
      banks_7_mem_symbol12[banks_7_sramAddr] <= banks_7_sramWrData[103 : 96];
    end
    if(_zz_49) begin
      banks_7_mem_symbol13[banks_7_sramAddr] <= banks_7_sramWrData[111 : 104];
    end
    if(_zz_49) begin
      banks_7_mem_symbol14[banks_7_sramAddr] <= banks_7_sramWrData[119 : 112];
    end
    if(_zz_49) begin
      banks_7_mem_symbol15[banks_7_sramAddr] <= banks_7_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_8_mem_spinal_port0 = {_zz_banks_8_memsymbol_read_15, _zz_banks_8_memsymbol_read_14, _zz_banks_8_memsymbol_read_13, _zz_banks_8_memsymbol_read_12, _zz_banks_8_memsymbol_read_11, _zz_banks_8_memsymbol_read_10, _zz_banks_8_memsymbol_read_9, _zz_banks_8_memsymbol_read_8, _zz_banks_8_memsymbol_read_7, _zz_banks_8_memsymbol_read_6, _zz_banks_8_memsymbol_read_5, _zz_banks_8_memsymbol_read_4, _zz_banks_8_memsymbol_read_3, _zz_banks_8_memsymbol_read_2, _zz_banks_8_memsymbol_read_1, _zz_banks_8_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_8_rdData) begin
      _zz_banks_8_memsymbol_read <= banks_8_mem_symbol0[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_1 <= banks_8_mem_symbol1[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_2 <= banks_8_mem_symbol2[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_3 <= banks_8_mem_symbol3[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_4 <= banks_8_mem_symbol4[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_5 <= banks_8_mem_symbol5[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_6 <= banks_8_mem_symbol6[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_7 <= banks_8_mem_symbol7[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_8 <= banks_8_mem_symbol8[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_9 <= banks_8_mem_symbol9[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_10 <= banks_8_mem_symbol10[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_11 <= banks_8_mem_symbol11[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_12 <= banks_8_mem_symbol12[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_13 <= banks_8_mem_symbol13[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_14 <= banks_8_mem_symbol14[banks_8_sramAddr];
      _zz_banks_8_memsymbol_read_15 <= banks_8_mem_symbol15[banks_8_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_8_sramWrMask[0] && _zz_48) begin
      banks_8_mem_symbol0[banks_8_sramAddr] <= banks_8_sramWrData[7 : 0];
    end
    if(banks_8_sramWrMask[1] && _zz_48) begin
      banks_8_mem_symbol1[banks_8_sramAddr] <= banks_8_sramWrData[15 : 8];
    end
    if(banks_8_sramWrMask[2] && _zz_48) begin
      banks_8_mem_symbol2[banks_8_sramAddr] <= banks_8_sramWrData[23 : 16];
    end
    if(banks_8_sramWrMask[3] && _zz_48) begin
      banks_8_mem_symbol3[banks_8_sramAddr] <= banks_8_sramWrData[31 : 24];
    end
    if(banks_8_sramWrMask[4] && _zz_48) begin
      banks_8_mem_symbol4[banks_8_sramAddr] <= banks_8_sramWrData[39 : 32];
    end
    if(banks_8_sramWrMask[5] && _zz_48) begin
      banks_8_mem_symbol5[banks_8_sramAddr] <= banks_8_sramWrData[47 : 40];
    end
    if(banks_8_sramWrMask[6] && _zz_48) begin
      banks_8_mem_symbol6[banks_8_sramAddr] <= banks_8_sramWrData[55 : 48];
    end
    if(banks_8_sramWrMask[7] && _zz_48) begin
      banks_8_mem_symbol7[banks_8_sramAddr] <= banks_8_sramWrData[63 : 56];
    end
    if(banks_8_sramWrMask[8] && _zz_48) begin
      banks_8_mem_symbol8[banks_8_sramAddr] <= banks_8_sramWrData[71 : 64];
    end
    if(banks_8_sramWrMask[9] && _zz_48) begin
      banks_8_mem_symbol9[banks_8_sramAddr] <= banks_8_sramWrData[79 : 72];
    end
    if(banks_8_sramWrMask[10] && _zz_48) begin
      banks_8_mem_symbol10[banks_8_sramAddr] <= banks_8_sramWrData[87 : 80];
    end
    if(banks_8_sramWrMask[11] && _zz_48) begin
      banks_8_mem_symbol11[banks_8_sramAddr] <= banks_8_sramWrData[95 : 88];
    end
    if(banks_8_sramWrMask[12] && _zz_48) begin
      banks_8_mem_symbol12[banks_8_sramAddr] <= banks_8_sramWrData[103 : 96];
    end
    if(banks_8_sramWrMask[13] && _zz_48) begin
      banks_8_mem_symbol13[banks_8_sramAddr] <= banks_8_sramWrData[111 : 104];
    end
    if(banks_8_sramWrMask[14] && _zz_48) begin
      banks_8_mem_symbol14[banks_8_sramAddr] <= banks_8_sramWrData[119 : 112];
    end
    if(banks_8_sramWrMask[15] && _zz_48) begin
      banks_8_mem_symbol15[banks_8_sramAddr] <= banks_8_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_47) begin
      banks_8_mem_symbol0[banks_8_sramAddr] <= banks_8_sramWrData[7 : 0];
    end
    if(_zz_47) begin
      banks_8_mem_symbol1[banks_8_sramAddr] <= banks_8_sramWrData[15 : 8];
    end
    if(_zz_47) begin
      banks_8_mem_symbol2[banks_8_sramAddr] <= banks_8_sramWrData[23 : 16];
    end
    if(_zz_47) begin
      banks_8_mem_symbol3[banks_8_sramAddr] <= banks_8_sramWrData[31 : 24];
    end
    if(_zz_47) begin
      banks_8_mem_symbol4[banks_8_sramAddr] <= banks_8_sramWrData[39 : 32];
    end
    if(_zz_47) begin
      banks_8_mem_symbol5[banks_8_sramAddr] <= banks_8_sramWrData[47 : 40];
    end
    if(_zz_47) begin
      banks_8_mem_symbol6[banks_8_sramAddr] <= banks_8_sramWrData[55 : 48];
    end
    if(_zz_47) begin
      banks_8_mem_symbol7[banks_8_sramAddr] <= banks_8_sramWrData[63 : 56];
    end
    if(_zz_47) begin
      banks_8_mem_symbol8[banks_8_sramAddr] <= banks_8_sramWrData[71 : 64];
    end
    if(_zz_47) begin
      banks_8_mem_symbol9[banks_8_sramAddr] <= banks_8_sramWrData[79 : 72];
    end
    if(_zz_47) begin
      banks_8_mem_symbol10[banks_8_sramAddr] <= banks_8_sramWrData[87 : 80];
    end
    if(_zz_47) begin
      banks_8_mem_symbol11[banks_8_sramAddr] <= banks_8_sramWrData[95 : 88];
    end
    if(_zz_47) begin
      banks_8_mem_symbol12[banks_8_sramAddr] <= banks_8_sramWrData[103 : 96];
    end
    if(_zz_47) begin
      banks_8_mem_symbol13[banks_8_sramAddr] <= banks_8_sramWrData[111 : 104];
    end
    if(_zz_47) begin
      banks_8_mem_symbol14[banks_8_sramAddr] <= banks_8_sramWrData[119 : 112];
    end
    if(_zz_47) begin
      banks_8_mem_symbol15[banks_8_sramAddr] <= banks_8_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_9_mem_spinal_port0 = {_zz_banks_9_memsymbol_read_15, _zz_banks_9_memsymbol_read_14, _zz_banks_9_memsymbol_read_13, _zz_banks_9_memsymbol_read_12, _zz_banks_9_memsymbol_read_11, _zz_banks_9_memsymbol_read_10, _zz_banks_9_memsymbol_read_9, _zz_banks_9_memsymbol_read_8, _zz_banks_9_memsymbol_read_7, _zz_banks_9_memsymbol_read_6, _zz_banks_9_memsymbol_read_5, _zz_banks_9_memsymbol_read_4, _zz_banks_9_memsymbol_read_3, _zz_banks_9_memsymbol_read_2, _zz_banks_9_memsymbol_read_1, _zz_banks_9_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_9_rdData) begin
      _zz_banks_9_memsymbol_read <= banks_9_mem_symbol0[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_1 <= banks_9_mem_symbol1[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_2 <= banks_9_mem_symbol2[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_3 <= banks_9_mem_symbol3[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_4 <= banks_9_mem_symbol4[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_5 <= banks_9_mem_symbol5[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_6 <= banks_9_mem_symbol6[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_7 <= banks_9_mem_symbol7[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_8 <= banks_9_mem_symbol8[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_9 <= banks_9_mem_symbol9[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_10 <= banks_9_mem_symbol10[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_11 <= banks_9_mem_symbol11[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_12 <= banks_9_mem_symbol12[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_13 <= banks_9_mem_symbol13[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_14 <= banks_9_mem_symbol14[banks_9_sramAddr];
      _zz_banks_9_memsymbol_read_15 <= banks_9_mem_symbol15[banks_9_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_9_sramWrMask[0] && _zz_46) begin
      banks_9_mem_symbol0[banks_9_sramAddr] <= banks_9_sramWrData[7 : 0];
    end
    if(banks_9_sramWrMask[1] && _zz_46) begin
      banks_9_mem_symbol1[banks_9_sramAddr] <= banks_9_sramWrData[15 : 8];
    end
    if(banks_9_sramWrMask[2] && _zz_46) begin
      banks_9_mem_symbol2[banks_9_sramAddr] <= banks_9_sramWrData[23 : 16];
    end
    if(banks_9_sramWrMask[3] && _zz_46) begin
      banks_9_mem_symbol3[banks_9_sramAddr] <= banks_9_sramWrData[31 : 24];
    end
    if(banks_9_sramWrMask[4] && _zz_46) begin
      banks_9_mem_symbol4[banks_9_sramAddr] <= banks_9_sramWrData[39 : 32];
    end
    if(banks_9_sramWrMask[5] && _zz_46) begin
      banks_9_mem_symbol5[banks_9_sramAddr] <= banks_9_sramWrData[47 : 40];
    end
    if(banks_9_sramWrMask[6] && _zz_46) begin
      banks_9_mem_symbol6[banks_9_sramAddr] <= banks_9_sramWrData[55 : 48];
    end
    if(banks_9_sramWrMask[7] && _zz_46) begin
      banks_9_mem_symbol7[banks_9_sramAddr] <= banks_9_sramWrData[63 : 56];
    end
    if(banks_9_sramWrMask[8] && _zz_46) begin
      banks_9_mem_symbol8[banks_9_sramAddr] <= banks_9_sramWrData[71 : 64];
    end
    if(banks_9_sramWrMask[9] && _zz_46) begin
      banks_9_mem_symbol9[banks_9_sramAddr] <= banks_9_sramWrData[79 : 72];
    end
    if(banks_9_sramWrMask[10] && _zz_46) begin
      banks_9_mem_symbol10[banks_9_sramAddr] <= banks_9_sramWrData[87 : 80];
    end
    if(banks_9_sramWrMask[11] && _zz_46) begin
      banks_9_mem_symbol11[banks_9_sramAddr] <= banks_9_sramWrData[95 : 88];
    end
    if(banks_9_sramWrMask[12] && _zz_46) begin
      banks_9_mem_symbol12[banks_9_sramAddr] <= banks_9_sramWrData[103 : 96];
    end
    if(banks_9_sramWrMask[13] && _zz_46) begin
      banks_9_mem_symbol13[banks_9_sramAddr] <= banks_9_sramWrData[111 : 104];
    end
    if(banks_9_sramWrMask[14] && _zz_46) begin
      banks_9_mem_symbol14[banks_9_sramAddr] <= banks_9_sramWrData[119 : 112];
    end
    if(banks_9_sramWrMask[15] && _zz_46) begin
      banks_9_mem_symbol15[banks_9_sramAddr] <= banks_9_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_45) begin
      banks_9_mem_symbol0[banks_9_sramAddr] <= banks_9_sramWrData[7 : 0];
    end
    if(_zz_45) begin
      banks_9_mem_symbol1[banks_9_sramAddr] <= banks_9_sramWrData[15 : 8];
    end
    if(_zz_45) begin
      banks_9_mem_symbol2[banks_9_sramAddr] <= banks_9_sramWrData[23 : 16];
    end
    if(_zz_45) begin
      banks_9_mem_symbol3[banks_9_sramAddr] <= banks_9_sramWrData[31 : 24];
    end
    if(_zz_45) begin
      banks_9_mem_symbol4[banks_9_sramAddr] <= banks_9_sramWrData[39 : 32];
    end
    if(_zz_45) begin
      banks_9_mem_symbol5[banks_9_sramAddr] <= banks_9_sramWrData[47 : 40];
    end
    if(_zz_45) begin
      banks_9_mem_symbol6[banks_9_sramAddr] <= banks_9_sramWrData[55 : 48];
    end
    if(_zz_45) begin
      banks_9_mem_symbol7[banks_9_sramAddr] <= banks_9_sramWrData[63 : 56];
    end
    if(_zz_45) begin
      banks_9_mem_symbol8[banks_9_sramAddr] <= banks_9_sramWrData[71 : 64];
    end
    if(_zz_45) begin
      banks_9_mem_symbol9[banks_9_sramAddr] <= banks_9_sramWrData[79 : 72];
    end
    if(_zz_45) begin
      banks_9_mem_symbol10[banks_9_sramAddr] <= banks_9_sramWrData[87 : 80];
    end
    if(_zz_45) begin
      banks_9_mem_symbol11[banks_9_sramAddr] <= banks_9_sramWrData[95 : 88];
    end
    if(_zz_45) begin
      banks_9_mem_symbol12[banks_9_sramAddr] <= banks_9_sramWrData[103 : 96];
    end
    if(_zz_45) begin
      banks_9_mem_symbol13[banks_9_sramAddr] <= banks_9_sramWrData[111 : 104];
    end
    if(_zz_45) begin
      banks_9_mem_symbol14[banks_9_sramAddr] <= banks_9_sramWrData[119 : 112];
    end
    if(_zz_45) begin
      banks_9_mem_symbol15[banks_9_sramAddr] <= banks_9_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_10_mem_spinal_port0 = {_zz_banks_10_memsymbol_read_15, _zz_banks_10_memsymbol_read_14, _zz_banks_10_memsymbol_read_13, _zz_banks_10_memsymbol_read_12, _zz_banks_10_memsymbol_read_11, _zz_banks_10_memsymbol_read_10, _zz_banks_10_memsymbol_read_9, _zz_banks_10_memsymbol_read_8, _zz_banks_10_memsymbol_read_7, _zz_banks_10_memsymbol_read_6, _zz_banks_10_memsymbol_read_5, _zz_banks_10_memsymbol_read_4, _zz_banks_10_memsymbol_read_3, _zz_banks_10_memsymbol_read_2, _zz_banks_10_memsymbol_read_1, _zz_banks_10_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_10_rdData) begin
      _zz_banks_10_memsymbol_read <= banks_10_mem_symbol0[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_1 <= banks_10_mem_symbol1[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_2 <= banks_10_mem_symbol2[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_3 <= banks_10_mem_symbol3[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_4 <= banks_10_mem_symbol4[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_5 <= banks_10_mem_symbol5[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_6 <= banks_10_mem_symbol6[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_7 <= banks_10_mem_symbol7[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_8 <= banks_10_mem_symbol8[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_9 <= banks_10_mem_symbol9[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_10 <= banks_10_mem_symbol10[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_11 <= banks_10_mem_symbol11[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_12 <= banks_10_mem_symbol12[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_13 <= banks_10_mem_symbol13[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_14 <= banks_10_mem_symbol14[banks_10_sramAddr];
      _zz_banks_10_memsymbol_read_15 <= banks_10_mem_symbol15[banks_10_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_10_sramWrMask[0] && _zz_44) begin
      banks_10_mem_symbol0[banks_10_sramAddr] <= banks_10_sramWrData[7 : 0];
    end
    if(banks_10_sramWrMask[1] && _zz_44) begin
      banks_10_mem_symbol1[banks_10_sramAddr] <= banks_10_sramWrData[15 : 8];
    end
    if(banks_10_sramWrMask[2] && _zz_44) begin
      banks_10_mem_symbol2[banks_10_sramAddr] <= banks_10_sramWrData[23 : 16];
    end
    if(banks_10_sramWrMask[3] && _zz_44) begin
      banks_10_mem_symbol3[banks_10_sramAddr] <= banks_10_sramWrData[31 : 24];
    end
    if(banks_10_sramWrMask[4] && _zz_44) begin
      banks_10_mem_symbol4[banks_10_sramAddr] <= banks_10_sramWrData[39 : 32];
    end
    if(banks_10_sramWrMask[5] && _zz_44) begin
      banks_10_mem_symbol5[banks_10_sramAddr] <= banks_10_sramWrData[47 : 40];
    end
    if(banks_10_sramWrMask[6] && _zz_44) begin
      banks_10_mem_symbol6[banks_10_sramAddr] <= banks_10_sramWrData[55 : 48];
    end
    if(banks_10_sramWrMask[7] && _zz_44) begin
      banks_10_mem_symbol7[banks_10_sramAddr] <= banks_10_sramWrData[63 : 56];
    end
    if(banks_10_sramWrMask[8] && _zz_44) begin
      banks_10_mem_symbol8[banks_10_sramAddr] <= banks_10_sramWrData[71 : 64];
    end
    if(banks_10_sramWrMask[9] && _zz_44) begin
      banks_10_mem_symbol9[banks_10_sramAddr] <= banks_10_sramWrData[79 : 72];
    end
    if(banks_10_sramWrMask[10] && _zz_44) begin
      banks_10_mem_symbol10[banks_10_sramAddr] <= banks_10_sramWrData[87 : 80];
    end
    if(banks_10_sramWrMask[11] && _zz_44) begin
      banks_10_mem_symbol11[banks_10_sramAddr] <= banks_10_sramWrData[95 : 88];
    end
    if(banks_10_sramWrMask[12] && _zz_44) begin
      banks_10_mem_symbol12[banks_10_sramAddr] <= banks_10_sramWrData[103 : 96];
    end
    if(banks_10_sramWrMask[13] && _zz_44) begin
      banks_10_mem_symbol13[banks_10_sramAddr] <= banks_10_sramWrData[111 : 104];
    end
    if(banks_10_sramWrMask[14] && _zz_44) begin
      banks_10_mem_symbol14[banks_10_sramAddr] <= banks_10_sramWrData[119 : 112];
    end
    if(banks_10_sramWrMask[15] && _zz_44) begin
      banks_10_mem_symbol15[banks_10_sramAddr] <= banks_10_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_43) begin
      banks_10_mem_symbol0[banks_10_sramAddr] <= banks_10_sramWrData[7 : 0];
    end
    if(_zz_43) begin
      banks_10_mem_symbol1[banks_10_sramAddr] <= banks_10_sramWrData[15 : 8];
    end
    if(_zz_43) begin
      banks_10_mem_symbol2[banks_10_sramAddr] <= banks_10_sramWrData[23 : 16];
    end
    if(_zz_43) begin
      banks_10_mem_symbol3[banks_10_sramAddr] <= banks_10_sramWrData[31 : 24];
    end
    if(_zz_43) begin
      banks_10_mem_symbol4[banks_10_sramAddr] <= banks_10_sramWrData[39 : 32];
    end
    if(_zz_43) begin
      banks_10_mem_symbol5[banks_10_sramAddr] <= banks_10_sramWrData[47 : 40];
    end
    if(_zz_43) begin
      banks_10_mem_symbol6[banks_10_sramAddr] <= banks_10_sramWrData[55 : 48];
    end
    if(_zz_43) begin
      banks_10_mem_symbol7[banks_10_sramAddr] <= banks_10_sramWrData[63 : 56];
    end
    if(_zz_43) begin
      banks_10_mem_symbol8[banks_10_sramAddr] <= banks_10_sramWrData[71 : 64];
    end
    if(_zz_43) begin
      banks_10_mem_symbol9[banks_10_sramAddr] <= banks_10_sramWrData[79 : 72];
    end
    if(_zz_43) begin
      banks_10_mem_symbol10[banks_10_sramAddr] <= banks_10_sramWrData[87 : 80];
    end
    if(_zz_43) begin
      banks_10_mem_symbol11[banks_10_sramAddr] <= banks_10_sramWrData[95 : 88];
    end
    if(_zz_43) begin
      banks_10_mem_symbol12[banks_10_sramAddr] <= banks_10_sramWrData[103 : 96];
    end
    if(_zz_43) begin
      banks_10_mem_symbol13[banks_10_sramAddr] <= banks_10_sramWrData[111 : 104];
    end
    if(_zz_43) begin
      banks_10_mem_symbol14[banks_10_sramAddr] <= banks_10_sramWrData[119 : 112];
    end
    if(_zz_43) begin
      banks_10_mem_symbol15[banks_10_sramAddr] <= banks_10_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_11_mem_spinal_port0 = {_zz_banks_11_memsymbol_read_15, _zz_banks_11_memsymbol_read_14, _zz_banks_11_memsymbol_read_13, _zz_banks_11_memsymbol_read_12, _zz_banks_11_memsymbol_read_11, _zz_banks_11_memsymbol_read_10, _zz_banks_11_memsymbol_read_9, _zz_banks_11_memsymbol_read_8, _zz_banks_11_memsymbol_read_7, _zz_banks_11_memsymbol_read_6, _zz_banks_11_memsymbol_read_5, _zz_banks_11_memsymbol_read_4, _zz_banks_11_memsymbol_read_3, _zz_banks_11_memsymbol_read_2, _zz_banks_11_memsymbol_read_1, _zz_banks_11_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_11_rdData) begin
      _zz_banks_11_memsymbol_read <= banks_11_mem_symbol0[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_1 <= banks_11_mem_symbol1[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_2 <= banks_11_mem_symbol2[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_3 <= banks_11_mem_symbol3[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_4 <= banks_11_mem_symbol4[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_5 <= banks_11_mem_symbol5[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_6 <= banks_11_mem_symbol6[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_7 <= banks_11_mem_symbol7[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_8 <= banks_11_mem_symbol8[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_9 <= banks_11_mem_symbol9[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_10 <= banks_11_mem_symbol10[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_11 <= banks_11_mem_symbol11[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_12 <= banks_11_mem_symbol12[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_13 <= banks_11_mem_symbol13[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_14 <= banks_11_mem_symbol14[banks_11_sramAddr];
      _zz_banks_11_memsymbol_read_15 <= banks_11_mem_symbol15[banks_11_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_11_sramWrMask[0] && _zz_42) begin
      banks_11_mem_symbol0[banks_11_sramAddr] <= banks_11_sramWrData[7 : 0];
    end
    if(banks_11_sramWrMask[1] && _zz_42) begin
      banks_11_mem_symbol1[banks_11_sramAddr] <= banks_11_sramWrData[15 : 8];
    end
    if(banks_11_sramWrMask[2] && _zz_42) begin
      banks_11_mem_symbol2[banks_11_sramAddr] <= banks_11_sramWrData[23 : 16];
    end
    if(banks_11_sramWrMask[3] && _zz_42) begin
      banks_11_mem_symbol3[banks_11_sramAddr] <= banks_11_sramWrData[31 : 24];
    end
    if(banks_11_sramWrMask[4] && _zz_42) begin
      banks_11_mem_symbol4[banks_11_sramAddr] <= banks_11_sramWrData[39 : 32];
    end
    if(banks_11_sramWrMask[5] && _zz_42) begin
      banks_11_mem_symbol5[banks_11_sramAddr] <= banks_11_sramWrData[47 : 40];
    end
    if(banks_11_sramWrMask[6] && _zz_42) begin
      banks_11_mem_symbol6[banks_11_sramAddr] <= banks_11_sramWrData[55 : 48];
    end
    if(banks_11_sramWrMask[7] && _zz_42) begin
      banks_11_mem_symbol7[banks_11_sramAddr] <= banks_11_sramWrData[63 : 56];
    end
    if(banks_11_sramWrMask[8] && _zz_42) begin
      banks_11_mem_symbol8[banks_11_sramAddr] <= banks_11_sramWrData[71 : 64];
    end
    if(banks_11_sramWrMask[9] && _zz_42) begin
      banks_11_mem_symbol9[banks_11_sramAddr] <= banks_11_sramWrData[79 : 72];
    end
    if(banks_11_sramWrMask[10] && _zz_42) begin
      banks_11_mem_symbol10[banks_11_sramAddr] <= banks_11_sramWrData[87 : 80];
    end
    if(banks_11_sramWrMask[11] && _zz_42) begin
      banks_11_mem_symbol11[banks_11_sramAddr] <= banks_11_sramWrData[95 : 88];
    end
    if(banks_11_sramWrMask[12] && _zz_42) begin
      banks_11_mem_symbol12[banks_11_sramAddr] <= banks_11_sramWrData[103 : 96];
    end
    if(banks_11_sramWrMask[13] && _zz_42) begin
      banks_11_mem_symbol13[banks_11_sramAddr] <= banks_11_sramWrData[111 : 104];
    end
    if(banks_11_sramWrMask[14] && _zz_42) begin
      banks_11_mem_symbol14[banks_11_sramAddr] <= banks_11_sramWrData[119 : 112];
    end
    if(banks_11_sramWrMask[15] && _zz_42) begin
      banks_11_mem_symbol15[banks_11_sramAddr] <= banks_11_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_41) begin
      banks_11_mem_symbol0[banks_11_sramAddr] <= banks_11_sramWrData[7 : 0];
    end
    if(_zz_41) begin
      banks_11_mem_symbol1[banks_11_sramAddr] <= banks_11_sramWrData[15 : 8];
    end
    if(_zz_41) begin
      banks_11_mem_symbol2[banks_11_sramAddr] <= banks_11_sramWrData[23 : 16];
    end
    if(_zz_41) begin
      banks_11_mem_symbol3[banks_11_sramAddr] <= banks_11_sramWrData[31 : 24];
    end
    if(_zz_41) begin
      banks_11_mem_symbol4[banks_11_sramAddr] <= banks_11_sramWrData[39 : 32];
    end
    if(_zz_41) begin
      banks_11_mem_symbol5[banks_11_sramAddr] <= banks_11_sramWrData[47 : 40];
    end
    if(_zz_41) begin
      banks_11_mem_symbol6[banks_11_sramAddr] <= banks_11_sramWrData[55 : 48];
    end
    if(_zz_41) begin
      banks_11_mem_symbol7[banks_11_sramAddr] <= banks_11_sramWrData[63 : 56];
    end
    if(_zz_41) begin
      banks_11_mem_symbol8[banks_11_sramAddr] <= banks_11_sramWrData[71 : 64];
    end
    if(_zz_41) begin
      banks_11_mem_symbol9[banks_11_sramAddr] <= banks_11_sramWrData[79 : 72];
    end
    if(_zz_41) begin
      banks_11_mem_symbol10[banks_11_sramAddr] <= banks_11_sramWrData[87 : 80];
    end
    if(_zz_41) begin
      banks_11_mem_symbol11[banks_11_sramAddr] <= banks_11_sramWrData[95 : 88];
    end
    if(_zz_41) begin
      banks_11_mem_symbol12[banks_11_sramAddr] <= banks_11_sramWrData[103 : 96];
    end
    if(_zz_41) begin
      banks_11_mem_symbol13[banks_11_sramAddr] <= banks_11_sramWrData[111 : 104];
    end
    if(_zz_41) begin
      banks_11_mem_symbol14[banks_11_sramAddr] <= banks_11_sramWrData[119 : 112];
    end
    if(_zz_41) begin
      banks_11_mem_symbol15[banks_11_sramAddr] <= banks_11_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_12_mem_spinal_port0 = {_zz_banks_12_memsymbol_read_15, _zz_banks_12_memsymbol_read_14, _zz_banks_12_memsymbol_read_13, _zz_banks_12_memsymbol_read_12, _zz_banks_12_memsymbol_read_11, _zz_banks_12_memsymbol_read_10, _zz_banks_12_memsymbol_read_9, _zz_banks_12_memsymbol_read_8, _zz_banks_12_memsymbol_read_7, _zz_banks_12_memsymbol_read_6, _zz_banks_12_memsymbol_read_5, _zz_banks_12_memsymbol_read_4, _zz_banks_12_memsymbol_read_3, _zz_banks_12_memsymbol_read_2, _zz_banks_12_memsymbol_read_1, _zz_banks_12_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_12_rdData) begin
      _zz_banks_12_memsymbol_read <= banks_12_mem_symbol0[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_1 <= banks_12_mem_symbol1[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_2 <= banks_12_mem_symbol2[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_3 <= banks_12_mem_symbol3[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_4 <= banks_12_mem_symbol4[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_5 <= banks_12_mem_symbol5[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_6 <= banks_12_mem_symbol6[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_7 <= banks_12_mem_symbol7[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_8 <= banks_12_mem_symbol8[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_9 <= banks_12_mem_symbol9[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_10 <= banks_12_mem_symbol10[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_11 <= banks_12_mem_symbol11[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_12 <= banks_12_mem_symbol12[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_13 <= banks_12_mem_symbol13[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_14 <= banks_12_mem_symbol14[banks_12_sramAddr];
      _zz_banks_12_memsymbol_read_15 <= banks_12_mem_symbol15[banks_12_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_12_sramWrMask[0] && _zz_40) begin
      banks_12_mem_symbol0[banks_12_sramAddr] <= banks_12_sramWrData[7 : 0];
    end
    if(banks_12_sramWrMask[1] && _zz_40) begin
      banks_12_mem_symbol1[banks_12_sramAddr] <= banks_12_sramWrData[15 : 8];
    end
    if(banks_12_sramWrMask[2] && _zz_40) begin
      banks_12_mem_symbol2[banks_12_sramAddr] <= banks_12_sramWrData[23 : 16];
    end
    if(banks_12_sramWrMask[3] && _zz_40) begin
      banks_12_mem_symbol3[banks_12_sramAddr] <= banks_12_sramWrData[31 : 24];
    end
    if(banks_12_sramWrMask[4] && _zz_40) begin
      banks_12_mem_symbol4[banks_12_sramAddr] <= banks_12_sramWrData[39 : 32];
    end
    if(banks_12_sramWrMask[5] && _zz_40) begin
      banks_12_mem_symbol5[banks_12_sramAddr] <= banks_12_sramWrData[47 : 40];
    end
    if(banks_12_sramWrMask[6] && _zz_40) begin
      banks_12_mem_symbol6[banks_12_sramAddr] <= banks_12_sramWrData[55 : 48];
    end
    if(banks_12_sramWrMask[7] && _zz_40) begin
      banks_12_mem_symbol7[banks_12_sramAddr] <= banks_12_sramWrData[63 : 56];
    end
    if(banks_12_sramWrMask[8] && _zz_40) begin
      banks_12_mem_symbol8[banks_12_sramAddr] <= banks_12_sramWrData[71 : 64];
    end
    if(banks_12_sramWrMask[9] && _zz_40) begin
      banks_12_mem_symbol9[banks_12_sramAddr] <= banks_12_sramWrData[79 : 72];
    end
    if(banks_12_sramWrMask[10] && _zz_40) begin
      banks_12_mem_symbol10[banks_12_sramAddr] <= banks_12_sramWrData[87 : 80];
    end
    if(banks_12_sramWrMask[11] && _zz_40) begin
      banks_12_mem_symbol11[banks_12_sramAddr] <= banks_12_sramWrData[95 : 88];
    end
    if(banks_12_sramWrMask[12] && _zz_40) begin
      banks_12_mem_symbol12[banks_12_sramAddr] <= banks_12_sramWrData[103 : 96];
    end
    if(banks_12_sramWrMask[13] && _zz_40) begin
      banks_12_mem_symbol13[banks_12_sramAddr] <= banks_12_sramWrData[111 : 104];
    end
    if(banks_12_sramWrMask[14] && _zz_40) begin
      banks_12_mem_symbol14[banks_12_sramAddr] <= banks_12_sramWrData[119 : 112];
    end
    if(banks_12_sramWrMask[15] && _zz_40) begin
      banks_12_mem_symbol15[banks_12_sramAddr] <= banks_12_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_39) begin
      banks_12_mem_symbol0[banks_12_sramAddr] <= banks_12_sramWrData[7 : 0];
    end
    if(_zz_39) begin
      banks_12_mem_symbol1[banks_12_sramAddr] <= banks_12_sramWrData[15 : 8];
    end
    if(_zz_39) begin
      banks_12_mem_symbol2[banks_12_sramAddr] <= banks_12_sramWrData[23 : 16];
    end
    if(_zz_39) begin
      banks_12_mem_symbol3[banks_12_sramAddr] <= banks_12_sramWrData[31 : 24];
    end
    if(_zz_39) begin
      banks_12_mem_symbol4[banks_12_sramAddr] <= banks_12_sramWrData[39 : 32];
    end
    if(_zz_39) begin
      banks_12_mem_symbol5[banks_12_sramAddr] <= banks_12_sramWrData[47 : 40];
    end
    if(_zz_39) begin
      banks_12_mem_symbol6[banks_12_sramAddr] <= banks_12_sramWrData[55 : 48];
    end
    if(_zz_39) begin
      banks_12_mem_symbol7[banks_12_sramAddr] <= banks_12_sramWrData[63 : 56];
    end
    if(_zz_39) begin
      banks_12_mem_symbol8[banks_12_sramAddr] <= banks_12_sramWrData[71 : 64];
    end
    if(_zz_39) begin
      banks_12_mem_symbol9[banks_12_sramAddr] <= banks_12_sramWrData[79 : 72];
    end
    if(_zz_39) begin
      banks_12_mem_symbol10[banks_12_sramAddr] <= banks_12_sramWrData[87 : 80];
    end
    if(_zz_39) begin
      banks_12_mem_symbol11[banks_12_sramAddr] <= banks_12_sramWrData[95 : 88];
    end
    if(_zz_39) begin
      banks_12_mem_symbol12[banks_12_sramAddr] <= banks_12_sramWrData[103 : 96];
    end
    if(_zz_39) begin
      banks_12_mem_symbol13[banks_12_sramAddr] <= banks_12_sramWrData[111 : 104];
    end
    if(_zz_39) begin
      banks_12_mem_symbol14[banks_12_sramAddr] <= banks_12_sramWrData[119 : 112];
    end
    if(_zz_39) begin
      banks_12_mem_symbol15[banks_12_sramAddr] <= banks_12_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_13_mem_spinal_port0 = {_zz_banks_13_memsymbol_read_15, _zz_banks_13_memsymbol_read_14, _zz_banks_13_memsymbol_read_13, _zz_banks_13_memsymbol_read_12, _zz_banks_13_memsymbol_read_11, _zz_banks_13_memsymbol_read_10, _zz_banks_13_memsymbol_read_9, _zz_banks_13_memsymbol_read_8, _zz_banks_13_memsymbol_read_7, _zz_banks_13_memsymbol_read_6, _zz_banks_13_memsymbol_read_5, _zz_banks_13_memsymbol_read_4, _zz_banks_13_memsymbol_read_3, _zz_banks_13_memsymbol_read_2, _zz_banks_13_memsymbol_read_1, _zz_banks_13_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_13_rdData) begin
      _zz_banks_13_memsymbol_read <= banks_13_mem_symbol0[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_1 <= banks_13_mem_symbol1[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_2 <= banks_13_mem_symbol2[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_3 <= banks_13_mem_symbol3[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_4 <= banks_13_mem_symbol4[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_5 <= banks_13_mem_symbol5[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_6 <= banks_13_mem_symbol6[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_7 <= banks_13_mem_symbol7[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_8 <= banks_13_mem_symbol8[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_9 <= banks_13_mem_symbol9[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_10 <= banks_13_mem_symbol10[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_11 <= banks_13_mem_symbol11[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_12 <= banks_13_mem_symbol12[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_13 <= banks_13_mem_symbol13[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_14 <= banks_13_mem_symbol14[banks_13_sramAddr];
      _zz_banks_13_memsymbol_read_15 <= banks_13_mem_symbol15[banks_13_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_13_sramWrMask[0] && _zz_38) begin
      banks_13_mem_symbol0[banks_13_sramAddr] <= banks_13_sramWrData[7 : 0];
    end
    if(banks_13_sramWrMask[1] && _zz_38) begin
      banks_13_mem_symbol1[banks_13_sramAddr] <= banks_13_sramWrData[15 : 8];
    end
    if(banks_13_sramWrMask[2] && _zz_38) begin
      banks_13_mem_symbol2[banks_13_sramAddr] <= banks_13_sramWrData[23 : 16];
    end
    if(banks_13_sramWrMask[3] && _zz_38) begin
      banks_13_mem_symbol3[banks_13_sramAddr] <= banks_13_sramWrData[31 : 24];
    end
    if(banks_13_sramWrMask[4] && _zz_38) begin
      banks_13_mem_symbol4[banks_13_sramAddr] <= banks_13_sramWrData[39 : 32];
    end
    if(banks_13_sramWrMask[5] && _zz_38) begin
      banks_13_mem_symbol5[banks_13_sramAddr] <= banks_13_sramWrData[47 : 40];
    end
    if(banks_13_sramWrMask[6] && _zz_38) begin
      banks_13_mem_symbol6[banks_13_sramAddr] <= banks_13_sramWrData[55 : 48];
    end
    if(banks_13_sramWrMask[7] && _zz_38) begin
      banks_13_mem_symbol7[banks_13_sramAddr] <= banks_13_sramWrData[63 : 56];
    end
    if(banks_13_sramWrMask[8] && _zz_38) begin
      banks_13_mem_symbol8[banks_13_sramAddr] <= banks_13_sramWrData[71 : 64];
    end
    if(banks_13_sramWrMask[9] && _zz_38) begin
      banks_13_mem_symbol9[banks_13_sramAddr] <= banks_13_sramWrData[79 : 72];
    end
    if(banks_13_sramWrMask[10] && _zz_38) begin
      banks_13_mem_symbol10[banks_13_sramAddr] <= banks_13_sramWrData[87 : 80];
    end
    if(banks_13_sramWrMask[11] && _zz_38) begin
      banks_13_mem_symbol11[banks_13_sramAddr] <= banks_13_sramWrData[95 : 88];
    end
    if(banks_13_sramWrMask[12] && _zz_38) begin
      banks_13_mem_symbol12[banks_13_sramAddr] <= banks_13_sramWrData[103 : 96];
    end
    if(banks_13_sramWrMask[13] && _zz_38) begin
      banks_13_mem_symbol13[banks_13_sramAddr] <= banks_13_sramWrData[111 : 104];
    end
    if(banks_13_sramWrMask[14] && _zz_38) begin
      banks_13_mem_symbol14[banks_13_sramAddr] <= banks_13_sramWrData[119 : 112];
    end
    if(banks_13_sramWrMask[15] && _zz_38) begin
      banks_13_mem_symbol15[banks_13_sramAddr] <= banks_13_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_37) begin
      banks_13_mem_symbol0[banks_13_sramAddr] <= banks_13_sramWrData[7 : 0];
    end
    if(_zz_37) begin
      banks_13_mem_symbol1[banks_13_sramAddr] <= banks_13_sramWrData[15 : 8];
    end
    if(_zz_37) begin
      banks_13_mem_symbol2[banks_13_sramAddr] <= banks_13_sramWrData[23 : 16];
    end
    if(_zz_37) begin
      banks_13_mem_symbol3[banks_13_sramAddr] <= banks_13_sramWrData[31 : 24];
    end
    if(_zz_37) begin
      banks_13_mem_symbol4[banks_13_sramAddr] <= banks_13_sramWrData[39 : 32];
    end
    if(_zz_37) begin
      banks_13_mem_symbol5[banks_13_sramAddr] <= banks_13_sramWrData[47 : 40];
    end
    if(_zz_37) begin
      banks_13_mem_symbol6[banks_13_sramAddr] <= banks_13_sramWrData[55 : 48];
    end
    if(_zz_37) begin
      banks_13_mem_symbol7[banks_13_sramAddr] <= banks_13_sramWrData[63 : 56];
    end
    if(_zz_37) begin
      banks_13_mem_symbol8[banks_13_sramAddr] <= banks_13_sramWrData[71 : 64];
    end
    if(_zz_37) begin
      banks_13_mem_symbol9[banks_13_sramAddr] <= banks_13_sramWrData[79 : 72];
    end
    if(_zz_37) begin
      banks_13_mem_symbol10[banks_13_sramAddr] <= banks_13_sramWrData[87 : 80];
    end
    if(_zz_37) begin
      banks_13_mem_symbol11[banks_13_sramAddr] <= banks_13_sramWrData[95 : 88];
    end
    if(_zz_37) begin
      banks_13_mem_symbol12[banks_13_sramAddr] <= banks_13_sramWrData[103 : 96];
    end
    if(_zz_37) begin
      banks_13_mem_symbol13[banks_13_sramAddr] <= banks_13_sramWrData[111 : 104];
    end
    if(_zz_37) begin
      banks_13_mem_symbol14[banks_13_sramAddr] <= banks_13_sramWrData[119 : 112];
    end
    if(_zz_37) begin
      banks_13_mem_symbol15[banks_13_sramAddr] <= banks_13_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_14_mem_spinal_port0 = {_zz_banks_14_memsymbol_read_15, _zz_banks_14_memsymbol_read_14, _zz_banks_14_memsymbol_read_13, _zz_banks_14_memsymbol_read_12, _zz_banks_14_memsymbol_read_11, _zz_banks_14_memsymbol_read_10, _zz_banks_14_memsymbol_read_9, _zz_banks_14_memsymbol_read_8, _zz_banks_14_memsymbol_read_7, _zz_banks_14_memsymbol_read_6, _zz_banks_14_memsymbol_read_5, _zz_banks_14_memsymbol_read_4, _zz_banks_14_memsymbol_read_3, _zz_banks_14_memsymbol_read_2, _zz_banks_14_memsymbol_read_1, _zz_banks_14_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_14_rdData) begin
      _zz_banks_14_memsymbol_read <= banks_14_mem_symbol0[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_1 <= banks_14_mem_symbol1[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_2 <= banks_14_mem_symbol2[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_3 <= banks_14_mem_symbol3[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_4 <= banks_14_mem_symbol4[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_5 <= banks_14_mem_symbol5[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_6 <= banks_14_mem_symbol6[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_7 <= banks_14_mem_symbol7[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_8 <= banks_14_mem_symbol8[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_9 <= banks_14_mem_symbol9[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_10 <= banks_14_mem_symbol10[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_11 <= banks_14_mem_symbol11[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_12 <= banks_14_mem_symbol12[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_13 <= banks_14_mem_symbol13[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_14 <= banks_14_mem_symbol14[banks_14_sramAddr];
      _zz_banks_14_memsymbol_read_15 <= banks_14_mem_symbol15[banks_14_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_14_sramWrMask[0] && _zz_36) begin
      banks_14_mem_symbol0[banks_14_sramAddr] <= banks_14_sramWrData[7 : 0];
    end
    if(banks_14_sramWrMask[1] && _zz_36) begin
      banks_14_mem_symbol1[banks_14_sramAddr] <= banks_14_sramWrData[15 : 8];
    end
    if(banks_14_sramWrMask[2] && _zz_36) begin
      banks_14_mem_symbol2[banks_14_sramAddr] <= banks_14_sramWrData[23 : 16];
    end
    if(banks_14_sramWrMask[3] && _zz_36) begin
      banks_14_mem_symbol3[banks_14_sramAddr] <= banks_14_sramWrData[31 : 24];
    end
    if(banks_14_sramWrMask[4] && _zz_36) begin
      banks_14_mem_symbol4[banks_14_sramAddr] <= banks_14_sramWrData[39 : 32];
    end
    if(banks_14_sramWrMask[5] && _zz_36) begin
      banks_14_mem_symbol5[banks_14_sramAddr] <= banks_14_sramWrData[47 : 40];
    end
    if(banks_14_sramWrMask[6] && _zz_36) begin
      banks_14_mem_symbol6[banks_14_sramAddr] <= banks_14_sramWrData[55 : 48];
    end
    if(banks_14_sramWrMask[7] && _zz_36) begin
      banks_14_mem_symbol7[banks_14_sramAddr] <= banks_14_sramWrData[63 : 56];
    end
    if(banks_14_sramWrMask[8] && _zz_36) begin
      banks_14_mem_symbol8[banks_14_sramAddr] <= banks_14_sramWrData[71 : 64];
    end
    if(banks_14_sramWrMask[9] && _zz_36) begin
      banks_14_mem_symbol9[banks_14_sramAddr] <= banks_14_sramWrData[79 : 72];
    end
    if(banks_14_sramWrMask[10] && _zz_36) begin
      banks_14_mem_symbol10[banks_14_sramAddr] <= banks_14_sramWrData[87 : 80];
    end
    if(banks_14_sramWrMask[11] && _zz_36) begin
      banks_14_mem_symbol11[banks_14_sramAddr] <= banks_14_sramWrData[95 : 88];
    end
    if(banks_14_sramWrMask[12] && _zz_36) begin
      banks_14_mem_symbol12[banks_14_sramAddr] <= banks_14_sramWrData[103 : 96];
    end
    if(banks_14_sramWrMask[13] && _zz_36) begin
      banks_14_mem_symbol13[banks_14_sramAddr] <= banks_14_sramWrData[111 : 104];
    end
    if(banks_14_sramWrMask[14] && _zz_36) begin
      banks_14_mem_symbol14[banks_14_sramAddr] <= banks_14_sramWrData[119 : 112];
    end
    if(banks_14_sramWrMask[15] && _zz_36) begin
      banks_14_mem_symbol15[banks_14_sramAddr] <= banks_14_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_35) begin
      banks_14_mem_symbol0[banks_14_sramAddr] <= banks_14_sramWrData[7 : 0];
    end
    if(_zz_35) begin
      banks_14_mem_symbol1[banks_14_sramAddr] <= banks_14_sramWrData[15 : 8];
    end
    if(_zz_35) begin
      banks_14_mem_symbol2[banks_14_sramAddr] <= banks_14_sramWrData[23 : 16];
    end
    if(_zz_35) begin
      banks_14_mem_symbol3[banks_14_sramAddr] <= banks_14_sramWrData[31 : 24];
    end
    if(_zz_35) begin
      banks_14_mem_symbol4[banks_14_sramAddr] <= banks_14_sramWrData[39 : 32];
    end
    if(_zz_35) begin
      banks_14_mem_symbol5[banks_14_sramAddr] <= banks_14_sramWrData[47 : 40];
    end
    if(_zz_35) begin
      banks_14_mem_symbol6[banks_14_sramAddr] <= banks_14_sramWrData[55 : 48];
    end
    if(_zz_35) begin
      banks_14_mem_symbol7[banks_14_sramAddr] <= banks_14_sramWrData[63 : 56];
    end
    if(_zz_35) begin
      banks_14_mem_symbol8[banks_14_sramAddr] <= banks_14_sramWrData[71 : 64];
    end
    if(_zz_35) begin
      banks_14_mem_symbol9[banks_14_sramAddr] <= banks_14_sramWrData[79 : 72];
    end
    if(_zz_35) begin
      banks_14_mem_symbol10[banks_14_sramAddr] <= banks_14_sramWrData[87 : 80];
    end
    if(_zz_35) begin
      banks_14_mem_symbol11[banks_14_sramAddr] <= banks_14_sramWrData[95 : 88];
    end
    if(_zz_35) begin
      banks_14_mem_symbol12[banks_14_sramAddr] <= banks_14_sramWrData[103 : 96];
    end
    if(_zz_35) begin
      banks_14_mem_symbol13[banks_14_sramAddr] <= banks_14_sramWrData[111 : 104];
    end
    if(_zz_35) begin
      banks_14_mem_symbol14[banks_14_sramAddr] <= banks_14_sramWrData[119 : 112];
    end
    if(_zz_35) begin
      banks_14_mem_symbol15[banks_14_sramAddr] <= banks_14_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_15_mem_spinal_port0 = {_zz_banks_15_memsymbol_read_15, _zz_banks_15_memsymbol_read_14, _zz_banks_15_memsymbol_read_13, _zz_banks_15_memsymbol_read_12, _zz_banks_15_memsymbol_read_11, _zz_banks_15_memsymbol_read_10, _zz_banks_15_memsymbol_read_9, _zz_banks_15_memsymbol_read_8, _zz_banks_15_memsymbol_read_7, _zz_banks_15_memsymbol_read_6, _zz_banks_15_memsymbol_read_5, _zz_banks_15_memsymbol_read_4, _zz_banks_15_memsymbol_read_3, _zz_banks_15_memsymbol_read_2, _zz_banks_15_memsymbol_read_1, _zz_banks_15_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_15_rdData) begin
      _zz_banks_15_memsymbol_read <= banks_15_mem_symbol0[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_1 <= banks_15_mem_symbol1[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_2 <= banks_15_mem_symbol2[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_3 <= banks_15_mem_symbol3[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_4 <= banks_15_mem_symbol4[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_5 <= banks_15_mem_symbol5[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_6 <= banks_15_mem_symbol6[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_7 <= banks_15_mem_symbol7[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_8 <= banks_15_mem_symbol8[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_9 <= banks_15_mem_symbol9[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_10 <= banks_15_mem_symbol10[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_11 <= banks_15_mem_symbol11[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_12 <= banks_15_mem_symbol12[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_13 <= banks_15_mem_symbol13[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_14 <= banks_15_mem_symbol14[banks_15_sramAddr];
      _zz_banks_15_memsymbol_read_15 <= banks_15_mem_symbol15[banks_15_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_15_sramWrMask[0] && _zz_34) begin
      banks_15_mem_symbol0[banks_15_sramAddr] <= banks_15_sramWrData[7 : 0];
    end
    if(banks_15_sramWrMask[1] && _zz_34) begin
      banks_15_mem_symbol1[banks_15_sramAddr] <= banks_15_sramWrData[15 : 8];
    end
    if(banks_15_sramWrMask[2] && _zz_34) begin
      banks_15_mem_symbol2[banks_15_sramAddr] <= banks_15_sramWrData[23 : 16];
    end
    if(banks_15_sramWrMask[3] && _zz_34) begin
      banks_15_mem_symbol3[banks_15_sramAddr] <= banks_15_sramWrData[31 : 24];
    end
    if(banks_15_sramWrMask[4] && _zz_34) begin
      banks_15_mem_symbol4[banks_15_sramAddr] <= banks_15_sramWrData[39 : 32];
    end
    if(banks_15_sramWrMask[5] && _zz_34) begin
      banks_15_mem_symbol5[banks_15_sramAddr] <= banks_15_sramWrData[47 : 40];
    end
    if(banks_15_sramWrMask[6] && _zz_34) begin
      banks_15_mem_symbol6[banks_15_sramAddr] <= banks_15_sramWrData[55 : 48];
    end
    if(banks_15_sramWrMask[7] && _zz_34) begin
      banks_15_mem_symbol7[banks_15_sramAddr] <= banks_15_sramWrData[63 : 56];
    end
    if(banks_15_sramWrMask[8] && _zz_34) begin
      banks_15_mem_symbol8[banks_15_sramAddr] <= banks_15_sramWrData[71 : 64];
    end
    if(banks_15_sramWrMask[9] && _zz_34) begin
      banks_15_mem_symbol9[banks_15_sramAddr] <= banks_15_sramWrData[79 : 72];
    end
    if(banks_15_sramWrMask[10] && _zz_34) begin
      banks_15_mem_symbol10[banks_15_sramAddr] <= banks_15_sramWrData[87 : 80];
    end
    if(banks_15_sramWrMask[11] && _zz_34) begin
      banks_15_mem_symbol11[banks_15_sramAddr] <= banks_15_sramWrData[95 : 88];
    end
    if(banks_15_sramWrMask[12] && _zz_34) begin
      banks_15_mem_symbol12[banks_15_sramAddr] <= banks_15_sramWrData[103 : 96];
    end
    if(banks_15_sramWrMask[13] && _zz_34) begin
      banks_15_mem_symbol13[banks_15_sramAddr] <= banks_15_sramWrData[111 : 104];
    end
    if(banks_15_sramWrMask[14] && _zz_34) begin
      banks_15_mem_symbol14[banks_15_sramAddr] <= banks_15_sramWrData[119 : 112];
    end
    if(banks_15_sramWrMask[15] && _zz_34) begin
      banks_15_mem_symbol15[banks_15_sramAddr] <= banks_15_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_33) begin
      banks_15_mem_symbol0[banks_15_sramAddr] <= banks_15_sramWrData[7 : 0];
    end
    if(_zz_33) begin
      banks_15_mem_symbol1[banks_15_sramAddr] <= banks_15_sramWrData[15 : 8];
    end
    if(_zz_33) begin
      banks_15_mem_symbol2[banks_15_sramAddr] <= banks_15_sramWrData[23 : 16];
    end
    if(_zz_33) begin
      banks_15_mem_symbol3[banks_15_sramAddr] <= banks_15_sramWrData[31 : 24];
    end
    if(_zz_33) begin
      banks_15_mem_symbol4[banks_15_sramAddr] <= banks_15_sramWrData[39 : 32];
    end
    if(_zz_33) begin
      banks_15_mem_symbol5[banks_15_sramAddr] <= banks_15_sramWrData[47 : 40];
    end
    if(_zz_33) begin
      banks_15_mem_symbol6[banks_15_sramAddr] <= banks_15_sramWrData[55 : 48];
    end
    if(_zz_33) begin
      banks_15_mem_symbol7[banks_15_sramAddr] <= banks_15_sramWrData[63 : 56];
    end
    if(_zz_33) begin
      banks_15_mem_symbol8[banks_15_sramAddr] <= banks_15_sramWrData[71 : 64];
    end
    if(_zz_33) begin
      banks_15_mem_symbol9[banks_15_sramAddr] <= banks_15_sramWrData[79 : 72];
    end
    if(_zz_33) begin
      banks_15_mem_symbol10[banks_15_sramAddr] <= banks_15_sramWrData[87 : 80];
    end
    if(_zz_33) begin
      banks_15_mem_symbol11[banks_15_sramAddr] <= banks_15_sramWrData[95 : 88];
    end
    if(_zz_33) begin
      banks_15_mem_symbol12[banks_15_sramAddr] <= banks_15_sramWrData[103 : 96];
    end
    if(_zz_33) begin
      banks_15_mem_symbol13[banks_15_sramAddr] <= banks_15_sramWrData[111 : 104];
    end
    if(_zz_33) begin
      banks_15_mem_symbol14[banks_15_sramAddr] <= banks_15_sramWrData[119 : 112];
    end
    if(_zz_33) begin
      banks_15_mem_symbol15[banks_15_sramAddr] <= banks_15_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_16_mem_spinal_port0 = {_zz_banks_16_memsymbol_read_15, _zz_banks_16_memsymbol_read_14, _zz_banks_16_memsymbol_read_13, _zz_banks_16_memsymbol_read_12, _zz_banks_16_memsymbol_read_11, _zz_banks_16_memsymbol_read_10, _zz_banks_16_memsymbol_read_9, _zz_banks_16_memsymbol_read_8, _zz_banks_16_memsymbol_read_7, _zz_banks_16_memsymbol_read_6, _zz_banks_16_memsymbol_read_5, _zz_banks_16_memsymbol_read_4, _zz_banks_16_memsymbol_read_3, _zz_banks_16_memsymbol_read_2, _zz_banks_16_memsymbol_read_1, _zz_banks_16_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_16_rdData) begin
      _zz_banks_16_memsymbol_read <= banks_16_mem_symbol0[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_1 <= banks_16_mem_symbol1[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_2 <= banks_16_mem_symbol2[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_3 <= banks_16_mem_symbol3[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_4 <= banks_16_mem_symbol4[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_5 <= banks_16_mem_symbol5[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_6 <= banks_16_mem_symbol6[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_7 <= banks_16_mem_symbol7[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_8 <= banks_16_mem_symbol8[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_9 <= banks_16_mem_symbol9[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_10 <= banks_16_mem_symbol10[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_11 <= banks_16_mem_symbol11[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_12 <= banks_16_mem_symbol12[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_13 <= banks_16_mem_symbol13[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_14 <= banks_16_mem_symbol14[banks_16_sramAddr];
      _zz_banks_16_memsymbol_read_15 <= banks_16_mem_symbol15[banks_16_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_16_sramWrMask[0] && _zz_32) begin
      banks_16_mem_symbol0[banks_16_sramAddr] <= banks_16_sramWrData[7 : 0];
    end
    if(banks_16_sramWrMask[1] && _zz_32) begin
      banks_16_mem_symbol1[banks_16_sramAddr] <= banks_16_sramWrData[15 : 8];
    end
    if(banks_16_sramWrMask[2] && _zz_32) begin
      banks_16_mem_symbol2[banks_16_sramAddr] <= banks_16_sramWrData[23 : 16];
    end
    if(banks_16_sramWrMask[3] && _zz_32) begin
      banks_16_mem_symbol3[banks_16_sramAddr] <= banks_16_sramWrData[31 : 24];
    end
    if(banks_16_sramWrMask[4] && _zz_32) begin
      banks_16_mem_symbol4[banks_16_sramAddr] <= banks_16_sramWrData[39 : 32];
    end
    if(banks_16_sramWrMask[5] && _zz_32) begin
      banks_16_mem_symbol5[banks_16_sramAddr] <= banks_16_sramWrData[47 : 40];
    end
    if(banks_16_sramWrMask[6] && _zz_32) begin
      banks_16_mem_symbol6[banks_16_sramAddr] <= banks_16_sramWrData[55 : 48];
    end
    if(banks_16_sramWrMask[7] && _zz_32) begin
      banks_16_mem_symbol7[banks_16_sramAddr] <= banks_16_sramWrData[63 : 56];
    end
    if(banks_16_sramWrMask[8] && _zz_32) begin
      banks_16_mem_symbol8[banks_16_sramAddr] <= banks_16_sramWrData[71 : 64];
    end
    if(banks_16_sramWrMask[9] && _zz_32) begin
      banks_16_mem_symbol9[banks_16_sramAddr] <= banks_16_sramWrData[79 : 72];
    end
    if(banks_16_sramWrMask[10] && _zz_32) begin
      banks_16_mem_symbol10[banks_16_sramAddr] <= banks_16_sramWrData[87 : 80];
    end
    if(banks_16_sramWrMask[11] && _zz_32) begin
      banks_16_mem_symbol11[banks_16_sramAddr] <= banks_16_sramWrData[95 : 88];
    end
    if(banks_16_sramWrMask[12] && _zz_32) begin
      banks_16_mem_symbol12[banks_16_sramAddr] <= banks_16_sramWrData[103 : 96];
    end
    if(banks_16_sramWrMask[13] && _zz_32) begin
      banks_16_mem_symbol13[banks_16_sramAddr] <= banks_16_sramWrData[111 : 104];
    end
    if(banks_16_sramWrMask[14] && _zz_32) begin
      banks_16_mem_symbol14[banks_16_sramAddr] <= banks_16_sramWrData[119 : 112];
    end
    if(banks_16_sramWrMask[15] && _zz_32) begin
      banks_16_mem_symbol15[banks_16_sramAddr] <= banks_16_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_31) begin
      banks_16_mem_symbol0[banks_16_sramAddr] <= banks_16_sramWrData[7 : 0];
    end
    if(_zz_31) begin
      banks_16_mem_symbol1[banks_16_sramAddr] <= banks_16_sramWrData[15 : 8];
    end
    if(_zz_31) begin
      banks_16_mem_symbol2[banks_16_sramAddr] <= banks_16_sramWrData[23 : 16];
    end
    if(_zz_31) begin
      banks_16_mem_symbol3[banks_16_sramAddr] <= banks_16_sramWrData[31 : 24];
    end
    if(_zz_31) begin
      banks_16_mem_symbol4[banks_16_sramAddr] <= banks_16_sramWrData[39 : 32];
    end
    if(_zz_31) begin
      banks_16_mem_symbol5[banks_16_sramAddr] <= banks_16_sramWrData[47 : 40];
    end
    if(_zz_31) begin
      banks_16_mem_symbol6[banks_16_sramAddr] <= banks_16_sramWrData[55 : 48];
    end
    if(_zz_31) begin
      banks_16_mem_symbol7[banks_16_sramAddr] <= banks_16_sramWrData[63 : 56];
    end
    if(_zz_31) begin
      banks_16_mem_symbol8[banks_16_sramAddr] <= banks_16_sramWrData[71 : 64];
    end
    if(_zz_31) begin
      banks_16_mem_symbol9[banks_16_sramAddr] <= banks_16_sramWrData[79 : 72];
    end
    if(_zz_31) begin
      banks_16_mem_symbol10[banks_16_sramAddr] <= banks_16_sramWrData[87 : 80];
    end
    if(_zz_31) begin
      banks_16_mem_symbol11[banks_16_sramAddr] <= banks_16_sramWrData[95 : 88];
    end
    if(_zz_31) begin
      banks_16_mem_symbol12[banks_16_sramAddr] <= banks_16_sramWrData[103 : 96];
    end
    if(_zz_31) begin
      banks_16_mem_symbol13[banks_16_sramAddr] <= banks_16_sramWrData[111 : 104];
    end
    if(_zz_31) begin
      banks_16_mem_symbol14[banks_16_sramAddr] <= banks_16_sramWrData[119 : 112];
    end
    if(_zz_31) begin
      banks_16_mem_symbol15[banks_16_sramAddr] <= banks_16_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_17_mem_spinal_port0 = {_zz_banks_17_memsymbol_read_15, _zz_banks_17_memsymbol_read_14, _zz_banks_17_memsymbol_read_13, _zz_banks_17_memsymbol_read_12, _zz_banks_17_memsymbol_read_11, _zz_banks_17_memsymbol_read_10, _zz_banks_17_memsymbol_read_9, _zz_banks_17_memsymbol_read_8, _zz_banks_17_memsymbol_read_7, _zz_banks_17_memsymbol_read_6, _zz_banks_17_memsymbol_read_5, _zz_banks_17_memsymbol_read_4, _zz_banks_17_memsymbol_read_3, _zz_banks_17_memsymbol_read_2, _zz_banks_17_memsymbol_read_1, _zz_banks_17_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_17_rdData) begin
      _zz_banks_17_memsymbol_read <= banks_17_mem_symbol0[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_1 <= banks_17_mem_symbol1[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_2 <= banks_17_mem_symbol2[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_3 <= banks_17_mem_symbol3[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_4 <= banks_17_mem_symbol4[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_5 <= banks_17_mem_symbol5[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_6 <= banks_17_mem_symbol6[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_7 <= banks_17_mem_symbol7[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_8 <= banks_17_mem_symbol8[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_9 <= banks_17_mem_symbol9[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_10 <= banks_17_mem_symbol10[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_11 <= banks_17_mem_symbol11[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_12 <= banks_17_mem_symbol12[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_13 <= banks_17_mem_symbol13[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_14 <= banks_17_mem_symbol14[banks_17_sramAddr];
      _zz_banks_17_memsymbol_read_15 <= banks_17_mem_symbol15[banks_17_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_17_sramWrMask[0] && _zz_30) begin
      banks_17_mem_symbol0[banks_17_sramAddr] <= banks_17_sramWrData[7 : 0];
    end
    if(banks_17_sramWrMask[1] && _zz_30) begin
      banks_17_mem_symbol1[banks_17_sramAddr] <= banks_17_sramWrData[15 : 8];
    end
    if(banks_17_sramWrMask[2] && _zz_30) begin
      banks_17_mem_symbol2[banks_17_sramAddr] <= banks_17_sramWrData[23 : 16];
    end
    if(banks_17_sramWrMask[3] && _zz_30) begin
      banks_17_mem_symbol3[banks_17_sramAddr] <= banks_17_sramWrData[31 : 24];
    end
    if(banks_17_sramWrMask[4] && _zz_30) begin
      banks_17_mem_symbol4[banks_17_sramAddr] <= banks_17_sramWrData[39 : 32];
    end
    if(banks_17_sramWrMask[5] && _zz_30) begin
      banks_17_mem_symbol5[banks_17_sramAddr] <= banks_17_sramWrData[47 : 40];
    end
    if(banks_17_sramWrMask[6] && _zz_30) begin
      banks_17_mem_symbol6[banks_17_sramAddr] <= banks_17_sramWrData[55 : 48];
    end
    if(banks_17_sramWrMask[7] && _zz_30) begin
      banks_17_mem_symbol7[banks_17_sramAddr] <= banks_17_sramWrData[63 : 56];
    end
    if(banks_17_sramWrMask[8] && _zz_30) begin
      banks_17_mem_symbol8[banks_17_sramAddr] <= banks_17_sramWrData[71 : 64];
    end
    if(banks_17_sramWrMask[9] && _zz_30) begin
      banks_17_mem_symbol9[banks_17_sramAddr] <= banks_17_sramWrData[79 : 72];
    end
    if(banks_17_sramWrMask[10] && _zz_30) begin
      banks_17_mem_symbol10[banks_17_sramAddr] <= banks_17_sramWrData[87 : 80];
    end
    if(banks_17_sramWrMask[11] && _zz_30) begin
      banks_17_mem_symbol11[banks_17_sramAddr] <= banks_17_sramWrData[95 : 88];
    end
    if(banks_17_sramWrMask[12] && _zz_30) begin
      banks_17_mem_symbol12[banks_17_sramAddr] <= banks_17_sramWrData[103 : 96];
    end
    if(banks_17_sramWrMask[13] && _zz_30) begin
      banks_17_mem_symbol13[banks_17_sramAddr] <= banks_17_sramWrData[111 : 104];
    end
    if(banks_17_sramWrMask[14] && _zz_30) begin
      banks_17_mem_symbol14[banks_17_sramAddr] <= banks_17_sramWrData[119 : 112];
    end
    if(banks_17_sramWrMask[15] && _zz_30) begin
      banks_17_mem_symbol15[banks_17_sramAddr] <= banks_17_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_29) begin
      banks_17_mem_symbol0[banks_17_sramAddr] <= banks_17_sramWrData[7 : 0];
    end
    if(_zz_29) begin
      banks_17_mem_symbol1[banks_17_sramAddr] <= banks_17_sramWrData[15 : 8];
    end
    if(_zz_29) begin
      banks_17_mem_symbol2[banks_17_sramAddr] <= banks_17_sramWrData[23 : 16];
    end
    if(_zz_29) begin
      banks_17_mem_symbol3[banks_17_sramAddr] <= banks_17_sramWrData[31 : 24];
    end
    if(_zz_29) begin
      banks_17_mem_symbol4[banks_17_sramAddr] <= banks_17_sramWrData[39 : 32];
    end
    if(_zz_29) begin
      banks_17_mem_symbol5[banks_17_sramAddr] <= banks_17_sramWrData[47 : 40];
    end
    if(_zz_29) begin
      banks_17_mem_symbol6[banks_17_sramAddr] <= banks_17_sramWrData[55 : 48];
    end
    if(_zz_29) begin
      banks_17_mem_symbol7[banks_17_sramAddr] <= banks_17_sramWrData[63 : 56];
    end
    if(_zz_29) begin
      banks_17_mem_symbol8[banks_17_sramAddr] <= banks_17_sramWrData[71 : 64];
    end
    if(_zz_29) begin
      banks_17_mem_symbol9[banks_17_sramAddr] <= banks_17_sramWrData[79 : 72];
    end
    if(_zz_29) begin
      banks_17_mem_symbol10[banks_17_sramAddr] <= banks_17_sramWrData[87 : 80];
    end
    if(_zz_29) begin
      banks_17_mem_symbol11[banks_17_sramAddr] <= banks_17_sramWrData[95 : 88];
    end
    if(_zz_29) begin
      banks_17_mem_symbol12[banks_17_sramAddr] <= banks_17_sramWrData[103 : 96];
    end
    if(_zz_29) begin
      banks_17_mem_symbol13[banks_17_sramAddr] <= banks_17_sramWrData[111 : 104];
    end
    if(_zz_29) begin
      banks_17_mem_symbol14[banks_17_sramAddr] <= banks_17_sramWrData[119 : 112];
    end
    if(_zz_29) begin
      banks_17_mem_symbol15[banks_17_sramAddr] <= banks_17_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_18_mem_spinal_port0 = {_zz_banks_18_memsymbol_read_15, _zz_banks_18_memsymbol_read_14, _zz_banks_18_memsymbol_read_13, _zz_banks_18_memsymbol_read_12, _zz_banks_18_memsymbol_read_11, _zz_banks_18_memsymbol_read_10, _zz_banks_18_memsymbol_read_9, _zz_banks_18_memsymbol_read_8, _zz_banks_18_memsymbol_read_7, _zz_banks_18_memsymbol_read_6, _zz_banks_18_memsymbol_read_5, _zz_banks_18_memsymbol_read_4, _zz_banks_18_memsymbol_read_3, _zz_banks_18_memsymbol_read_2, _zz_banks_18_memsymbol_read_1, _zz_banks_18_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_18_rdData) begin
      _zz_banks_18_memsymbol_read <= banks_18_mem_symbol0[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_1 <= banks_18_mem_symbol1[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_2 <= banks_18_mem_symbol2[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_3 <= banks_18_mem_symbol3[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_4 <= banks_18_mem_symbol4[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_5 <= banks_18_mem_symbol5[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_6 <= banks_18_mem_symbol6[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_7 <= banks_18_mem_symbol7[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_8 <= banks_18_mem_symbol8[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_9 <= banks_18_mem_symbol9[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_10 <= banks_18_mem_symbol10[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_11 <= banks_18_mem_symbol11[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_12 <= banks_18_mem_symbol12[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_13 <= banks_18_mem_symbol13[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_14 <= banks_18_mem_symbol14[banks_18_sramAddr];
      _zz_banks_18_memsymbol_read_15 <= banks_18_mem_symbol15[banks_18_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_18_sramWrMask[0] && _zz_28) begin
      banks_18_mem_symbol0[banks_18_sramAddr] <= banks_18_sramWrData[7 : 0];
    end
    if(banks_18_sramWrMask[1] && _zz_28) begin
      banks_18_mem_symbol1[banks_18_sramAddr] <= banks_18_sramWrData[15 : 8];
    end
    if(banks_18_sramWrMask[2] && _zz_28) begin
      banks_18_mem_symbol2[banks_18_sramAddr] <= banks_18_sramWrData[23 : 16];
    end
    if(banks_18_sramWrMask[3] && _zz_28) begin
      banks_18_mem_symbol3[banks_18_sramAddr] <= banks_18_sramWrData[31 : 24];
    end
    if(banks_18_sramWrMask[4] && _zz_28) begin
      banks_18_mem_symbol4[banks_18_sramAddr] <= banks_18_sramWrData[39 : 32];
    end
    if(banks_18_sramWrMask[5] && _zz_28) begin
      banks_18_mem_symbol5[banks_18_sramAddr] <= banks_18_sramWrData[47 : 40];
    end
    if(banks_18_sramWrMask[6] && _zz_28) begin
      banks_18_mem_symbol6[banks_18_sramAddr] <= banks_18_sramWrData[55 : 48];
    end
    if(banks_18_sramWrMask[7] && _zz_28) begin
      banks_18_mem_symbol7[banks_18_sramAddr] <= banks_18_sramWrData[63 : 56];
    end
    if(banks_18_sramWrMask[8] && _zz_28) begin
      banks_18_mem_symbol8[banks_18_sramAddr] <= banks_18_sramWrData[71 : 64];
    end
    if(banks_18_sramWrMask[9] && _zz_28) begin
      banks_18_mem_symbol9[banks_18_sramAddr] <= banks_18_sramWrData[79 : 72];
    end
    if(banks_18_sramWrMask[10] && _zz_28) begin
      banks_18_mem_symbol10[banks_18_sramAddr] <= banks_18_sramWrData[87 : 80];
    end
    if(banks_18_sramWrMask[11] && _zz_28) begin
      banks_18_mem_symbol11[banks_18_sramAddr] <= banks_18_sramWrData[95 : 88];
    end
    if(banks_18_sramWrMask[12] && _zz_28) begin
      banks_18_mem_symbol12[banks_18_sramAddr] <= banks_18_sramWrData[103 : 96];
    end
    if(banks_18_sramWrMask[13] && _zz_28) begin
      banks_18_mem_symbol13[banks_18_sramAddr] <= banks_18_sramWrData[111 : 104];
    end
    if(banks_18_sramWrMask[14] && _zz_28) begin
      banks_18_mem_symbol14[banks_18_sramAddr] <= banks_18_sramWrData[119 : 112];
    end
    if(banks_18_sramWrMask[15] && _zz_28) begin
      banks_18_mem_symbol15[banks_18_sramAddr] <= banks_18_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_27) begin
      banks_18_mem_symbol0[banks_18_sramAddr] <= banks_18_sramWrData[7 : 0];
    end
    if(_zz_27) begin
      banks_18_mem_symbol1[banks_18_sramAddr] <= banks_18_sramWrData[15 : 8];
    end
    if(_zz_27) begin
      banks_18_mem_symbol2[banks_18_sramAddr] <= banks_18_sramWrData[23 : 16];
    end
    if(_zz_27) begin
      banks_18_mem_symbol3[banks_18_sramAddr] <= banks_18_sramWrData[31 : 24];
    end
    if(_zz_27) begin
      banks_18_mem_symbol4[banks_18_sramAddr] <= banks_18_sramWrData[39 : 32];
    end
    if(_zz_27) begin
      banks_18_mem_symbol5[banks_18_sramAddr] <= banks_18_sramWrData[47 : 40];
    end
    if(_zz_27) begin
      banks_18_mem_symbol6[banks_18_sramAddr] <= banks_18_sramWrData[55 : 48];
    end
    if(_zz_27) begin
      banks_18_mem_symbol7[banks_18_sramAddr] <= banks_18_sramWrData[63 : 56];
    end
    if(_zz_27) begin
      banks_18_mem_symbol8[banks_18_sramAddr] <= banks_18_sramWrData[71 : 64];
    end
    if(_zz_27) begin
      banks_18_mem_symbol9[banks_18_sramAddr] <= banks_18_sramWrData[79 : 72];
    end
    if(_zz_27) begin
      banks_18_mem_symbol10[banks_18_sramAddr] <= banks_18_sramWrData[87 : 80];
    end
    if(_zz_27) begin
      banks_18_mem_symbol11[banks_18_sramAddr] <= banks_18_sramWrData[95 : 88];
    end
    if(_zz_27) begin
      banks_18_mem_symbol12[banks_18_sramAddr] <= banks_18_sramWrData[103 : 96];
    end
    if(_zz_27) begin
      banks_18_mem_symbol13[banks_18_sramAddr] <= banks_18_sramWrData[111 : 104];
    end
    if(_zz_27) begin
      banks_18_mem_symbol14[banks_18_sramAddr] <= banks_18_sramWrData[119 : 112];
    end
    if(_zz_27) begin
      banks_18_mem_symbol15[banks_18_sramAddr] <= banks_18_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_19_mem_spinal_port0 = {_zz_banks_19_memsymbol_read_15, _zz_banks_19_memsymbol_read_14, _zz_banks_19_memsymbol_read_13, _zz_banks_19_memsymbol_read_12, _zz_banks_19_memsymbol_read_11, _zz_banks_19_memsymbol_read_10, _zz_banks_19_memsymbol_read_9, _zz_banks_19_memsymbol_read_8, _zz_banks_19_memsymbol_read_7, _zz_banks_19_memsymbol_read_6, _zz_banks_19_memsymbol_read_5, _zz_banks_19_memsymbol_read_4, _zz_banks_19_memsymbol_read_3, _zz_banks_19_memsymbol_read_2, _zz_banks_19_memsymbol_read_1, _zz_banks_19_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_19_rdData) begin
      _zz_banks_19_memsymbol_read <= banks_19_mem_symbol0[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_1 <= banks_19_mem_symbol1[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_2 <= banks_19_mem_symbol2[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_3 <= banks_19_mem_symbol3[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_4 <= banks_19_mem_symbol4[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_5 <= banks_19_mem_symbol5[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_6 <= banks_19_mem_symbol6[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_7 <= banks_19_mem_symbol7[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_8 <= banks_19_mem_symbol8[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_9 <= banks_19_mem_symbol9[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_10 <= banks_19_mem_symbol10[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_11 <= banks_19_mem_symbol11[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_12 <= banks_19_mem_symbol12[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_13 <= banks_19_mem_symbol13[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_14 <= banks_19_mem_symbol14[banks_19_sramAddr];
      _zz_banks_19_memsymbol_read_15 <= banks_19_mem_symbol15[banks_19_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_19_sramWrMask[0] && _zz_26) begin
      banks_19_mem_symbol0[banks_19_sramAddr] <= banks_19_sramWrData[7 : 0];
    end
    if(banks_19_sramWrMask[1] && _zz_26) begin
      banks_19_mem_symbol1[banks_19_sramAddr] <= banks_19_sramWrData[15 : 8];
    end
    if(banks_19_sramWrMask[2] && _zz_26) begin
      banks_19_mem_symbol2[banks_19_sramAddr] <= banks_19_sramWrData[23 : 16];
    end
    if(banks_19_sramWrMask[3] && _zz_26) begin
      banks_19_mem_symbol3[banks_19_sramAddr] <= banks_19_sramWrData[31 : 24];
    end
    if(banks_19_sramWrMask[4] && _zz_26) begin
      banks_19_mem_symbol4[banks_19_sramAddr] <= banks_19_sramWrData[39 : 32];
    end
    if(banks_19_sramWrMask[5] && _zz_26) begin
      banks_19_mem_symbol5[banks_19_sramAddr] <= banks_19_sramWrData[47 : 40];
    end
    if(banks_19_sramWrMask[6] && _zz_26) begin
      banks_19_mem_symbol6[banks_19_sramAddr] <= banks_19_sramWrData[55 : 48];
    end
    if(banks_19_sramWrMask[7] && _zz_26) begin
      banks_19_mem_symbol7[banks_19_sramAddr] <= banks_19_sramWrData[63 : 56];
    end
    if(banks_19_sramWrMask[8] && _zz_26) begin
      banks_19_mem_symbol8[banks_19_sramAddr] <= banks_19_sramWrData[71 : 64];
    end
    if(banks_19_sramWrMask[9] && _zz_26) begin
      banks_19_mem_symbol9[banks_19_sramAddr] <= banks_19_sramWrData[79 : 72];
    end
    if(banks_19_sramWrMask[10] && _zz_26) begin
      banks_19_mem_symbol10[banks_19_sramAddr] <= banks_19_sramWrData[87 : 80];
    end
    if(banks_19_sramWrMask[11] && _zz_26) begin
      banks_19_mem_symbol11[banks_19_sramAddr] <= banks_19_sramWrData[95 : 88];
    end
    if(banks_19_sramWrMask[12] && _zz_26) begin
      banks_19_mem_symbol12[banks_19_sramAddr] <= banks_19_sramWrData[103 : 96];
    end
    if(banks_19_sramWrMask[13] && _zz_26) begin
      banks_19_mem_symbol13[banks_19_sramAddr] <= banks_19_sramWrData[111 : 104];
    end
    if(banks_19_sramWrMask[14] && _zz_26) begin
      banks_19_mem_symbol14[banks_19_sramAddr] <= banks_19_sramWrData[119 : 112];
    end
    if(banks_19_sramWrMask[15] && _zz_26) begin
      banks_19_mem_symbol15[banks_19_sramAddr] <= banks_19_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_25) begin
      banks_19_mem_symbol0[banks_19_sramAddr] <= banks_19_sramWrData[7 : 0];
    end
    if(_zz_25) begin
      banks_19_mem_symbol1[banks_19_sramAddr] <= banks_19_sramWrData[15 : 8];
    end
    if(_zz_25) begin
      banks_19_mem_symbol2[banks_19_sramAddr] <= banks_19_sramWrData[23 : 16];
    end
    if(_zz_25) begin
      banks_19_mem_symbol3[banks_19_sramAddr] <= banks_19_sramWrData[31 : 24];
    end
    if(_zz_25) begin
      banks_19_mem_symbol4[banks_19_sramAddr] <= banks_19_sramWrData[39 : 32];
    end
    if(_zz_25) begin
      banks_19_mem_symbol5[banks_19_sramAddr] <= banks_19_sramWrData[47 : 40];
    end
    if(_zz_25) begin
      banks_19_mem_symbol6[banks_19_sramAddr] <= banks_19_sramWrData[55 : 48];
    end
    if(_zz_25) begin
      banks_19_mem_symbol7[banks_19_sramAddr] <= banks_19_sramWrData[63 : 56];
    end
    if(_zz_25) begin
      banks_19_mem_symbol8[banks_19_sramAddr] <= banks_19_sramWrData[71 : 64];
    end
    if(_zz_25) begin
      banks_19_mem_symbol9[banks_19_sramAddr] <= banks_19_sramWrData[79 : 72];
    end
    if(_zz_25) begin
      banks_19_mem_symbol10[banks_19_sramAddr] <= banks_19_sramWrData[87 : 80];
    end
    if(_zz_25) begin
      banks_19_mem_symbol11[banks_19_sramAddr] <= banks_19_sramWrData[95 : 88];
    end
    if(_zz_25) begin
      banks_19_mem_symbol12[banks_19_sramAddr] <= banks_19_sramWrData[103 : 96];
    end
    if(_zz_25) begin
      banks_19_mem_symbol13[banks_19_sramAddr] <= banks_19_sramWrData[111 : 104];
    end
    if(_zz_25) begin
      banks_19_mem_symbol14[banks_19_sramAddr] <= banks_19_sramWrData[119 : 112];
    end
    if(_zz_25) begin
      banks_19_mem_symbol15[banks_19_sramAddr] <= banks_19_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_20_mem_spinal_port0 = {_zz_banks_20_memsymbol_read_15, _zz_banks_20_memsymbol_read_14, _zz_banks_20_memsymbol_read_13, _zz_banks_20_memsymbol_read_12, _zz_banks_20_memsymbol_read_11, _zz_banks_20_memsymbol_read_10, _zz_banks_20_memsymbol_read_9, _zz_banks_20_memsymbol_read_8, _zz_banks_20_memsymbol_read_7, _zz_banks_20_memsymbol_read_6, _zz_banks_20_memsymbol_read_5, _zz_banks_20_memsymbol_read_4, _zz_banks_20_memsymbol_read_3, _zz_banks_20_memsymbol_read_2, _zz_banks_20_memsymbol_read_1, _zz_banks_20_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_20_rdData) begin
      _zz_banks_20_memsymbol_read <= banks_20_mem_symbol0[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_1 <= banks_20_mem_symbol1[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_2 <= banks_20_mem_symbol2[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_3 <= banks_20_mem_symbol3[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_4 <= banks_20_mem_symbol4[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_5 <= banks_20_mem_symbol5[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_6 <= banks_20_mem_symbol6[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_7 <= banks_20_mem_symbol7[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_8 <= banks_20_mem_symbol8[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_9 <= banks_20_mem_symbol9[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_10 <= banks_20_mem_symbol10[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_11 <= banks_20_mem_symbol11[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_12 <= banks_20_mem_symbol12[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_13 <= banks_20_mem_symbol13[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_14 <= banks_20_mem_symbol14[banks_20_sramAddr];
      _zz_banks_20_memsymbol_read_15 <= banks_20_mem_symbol15[banks_20_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_20_sramWrMask[0] && _zz_24) begin
      banks_20_mem_symbol0[banks_20_sramAddr] <= banks_20_sramWrData[7 : 0];
    end
    if(banks_20_sramWrMask[1] && _zz_24) begin
      banks_20_mem_symbol1[banks_20_sramAddr] <= banks_20_sramWrData[15 : 8];
    end
    if(banks_20_sramWrMask[2] && _zz_24) begin
      banks_20_mem_symbol2[banks_20_sramAddr] <= banks_20_sramWrData[23 : 16];
    end
    if(banks_20_sramWrMask[3] && _zz_24) begin
      banks_20_mem_symbol3[banks_20_sramAddr] <= banks_20_sramWrData[31 : 24];
    end
    if(banks_20_sramWrMask[4] && _zz_24) begin
      banks_20_mem_symbol4[banks_20_sramAddr] <= banks_20_sramWrData[39 : 32];
    end
    if(banks_20_sramWrMask[5] && _zz_24) begin
      banks_20_mem_symbol5[banks_20_sramAddr] <= banks_20_sramWrData[47 : 40];
    end
    if(banks_20_sramWrMask[6] && _zz_24) begin
      banks_20_mem_symbol6[banks_20_sramAddr] <= banks_20_sramWrData[55 : 48];
    end
    if(banks_20_sramWrMask[7] && _zz_24) begin
      banks_20_mem_symbol7[banks_20_sramAddr] <= banks_20_sramWrData[63 : 56];
    end
    if(banks_20_sramWrMask[8] && _zz_24) begin
      banks_20_mem_symbol8[banks_20_sramAddr] <= banks_20_sramWrData[71 : 64];
    end
    if(banks_20_sramWrMask[9] && _zz_24) begin
      banks_20_mem_symbol9[banks_20_sramAddr] <= banks_20_sramWrData[79 : 72];
    end
    if(banks_20_sramWrMask[10] && _zz_24) begin
      banks_20_mem_symbol10[banks_20_sramAddr] <= banks_20_sramWrData[87 : 80];
    end
    if(banks_20_sramWrMask[11] && _zz_24) begin
      banks_20_mem_symbol11[banks_20_sramAddr] <= banks_20_sramWrData[95 : 88];
    end
    if(banks_20_sramWrMask[12] && _zz_24) begin
      banks_20_mem_symbol12[banks_20_sramAddr] <= banks_20_sramWrData[103 : 96];
    end
    if(banks_20_sramWrMask[13] && _zz_24) begin
      banks_20_mem_symbol13[banks_20_sramAddr] <= banks_20_sramWrData[111 : 104];
    end
    if(banks_20_sramWrMask[14] && _zz_24) begin
      banks_20_mem_symbol14[banks_20_sramAddr] <= banks_20_sramWrData[119 : 112];
    end
    if(banks_20_sramWrMask[15] && _zz_24) begin
      banks_20_mem_symbol15[banks_20_sramAddr] <= banks_20_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_23) begin
      banks_20_mem_symbol0[banks_20_sramAddr] <= banks_20_sramWrData[7 : 0];
    end
    if(_zz_23) begin
      banks_20_mem_symbol1[banks_20_sramAddr] <= banks_20_sramWrData[15 : 8];
    end
    if(_zz_23) begin
      banks_20_mem_symbol2[banks_20_sramAddr] <= banks_20_sramWrData[23 : 16];
    end
    if(_zz_23) begin
      banks_20_mem_symbol3[banks_20_sramAddr] <= banks_20_sramWrData[31 : 24];
    end
    if(_zz_23) begin
      banks_20_mem_symbol4[banks_20_sramAddr] <= banks_20_sramWrData[39 : 32];
    end
    if(_zz_23) begin
      banks_20_mem_symbol5[banks_20_sramAddr] <= banks_20_sramWrData[47 : 40];
    end
    if(_zz_23) begin
      banks_20_mem_symbol6[banks_20_sramAddr] <= banks_20_sramWrData[55 : 48];
    end
    if(_zz_23) begin
      banks_20_mem_symbol7[banks_20_sramAddr] <= banks_20_sramWrData[63 : 56];
    end
    if(_zz_23) begin
      banks_20_mem_symbol8[banks_20_sramAddr] <= banks_20_sramWrData[71 : 64];
    end
    if(_zz_23) begin
      banks_20_mem_symbol9[banks_20_sramAddr] <= banks_20_sramWrData[79 : 72];
    end
    if(_zz_23) begin
      banks_20_mem_symbol10[banks_20_sramAddr] <= banks_20_sramWrData[87 : 80];
    end
    if(_zz_23) begin
      banks_20_mem_symbol11[banks_20_sramAddr] <= banks_20_sramWrData[95 : 88];
    end
    if(_zz_23) begin
      banks_20_mem_symbol12[banks_20_sramAddr] <= banks_20_sramWrData[103 : 96];
    end
    if(_zz_23) begin
      banks_20_mem_symbol13[banks_20_sramAddr] <= banks_20_sramWrData[111 : 104];
    end
    if(_zz_23) begin
      banks_20_mem_symbol14[banks_20_sramAddr] <= banks_20_sramWrData[119 : 112];
    end
    if(_zz_23) begin
      banks_20_mem_symbol15[banks_20_sramAddr] <= banks_20_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_21_mem_spinal_port0 = {_zz_banks_21_memsymbol_read_15, _zz_banks_21_memsymbol_read_14, _zz_banks_21_memsymbol_read_13, _zz_banks_21_memsymbol_read_12, _zz_banks_21_memsymbol_read_11, _zz_banks_21_memsymbol_read_10, _zz_banks_21_memsymbol_read_9, _zz_banks_21_memsymbol_read_8, _zz_banks_21_memsymbol_read_7, _zz_banks_21_memsymbol_read_6, _zz_banks_21_memsymbol_read_5, _zz_banks_21_memsymbol_read_4, _zz_banks_21_memsymbol_read_3, _zz_banks_21_memsymbol_read_2, _zz_banks_21_memsymbol_read_1, _zz_banks_21_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_21_rdData) begin
      _zz_banks_21_memsymbol_read <= banks_21_mem_symbol0[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_1 <= banks_21_mem_symbol1[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_2 <= banks_21_mem_symbol2[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_3 <= banks_21_mem_symbol3[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_4 <= banks_21_mem_symbol4[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_5 <= banks_21_mem_symbol5[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_6 <= banks_21_mem_symbol6[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_7 <= banks_21_mem_symbol7[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_8 <= banks_21_mem_symbol8[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_9 <= banks_21_mem_symbol9[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_10 <= banks_21_mem_symbol10[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_11 <= banks_21_mem_symbol11[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_12 <= banks_21_mem_symbol12[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_13 <= banks_21_mem_symbol13[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_14 <= banks_21_mem_symbol14[banks_21_sramAddr];
      _zz_banks_21_memsymbol_read_15 <= banks_21_mem_symbol15[banks_21_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_21_sramWrMask[0] && _zz_22) begin
      banks_21_mem_symbol0[banks_21_sramAddr] <= banks_21_sramWrData[7 : 0];
    end
    if(banks_21_sramWrMask[1] && _zz_22) begin
      banks_21_mem_symbol1[banks_21_sramAddr] <= banks_21_sramWrData[15 : 8];
    end
    if(banks_21_sramWrMask[2] && _zz_22) begin
      banks_21_mem_symbol2[banks_21_sramAddr] <= banks_21_sramWrData[23 : 16];
    end
    if(banks_21_sramWrMask[3] && _zz_22) begin
      banks_21_mem_symbol3[banks_21_sramAddr] <= banks_21_sramWrData[31 : 24];
    end
    if(banks_21_sramWrMask[4] && _zz_22) begin
      banks_21_mem_symbol4[banks_21_sramAddr] <= banks_21_sramWrData[39 : 32];
    end
    if(banks_21_sramWrMask[5] && _zz_22) begin
      banks_21_mem_symbol5[banks_21_sramAddr] <= banks_21_sramWrData[47 : 40];
    end
    if(banks_21_sramWrMask[6] && _zz_22) begin
      banks_21_mem_symbol6[banks_21_sramAddr] <= banks_21_sramWrData[55 : 48];
    end
    if(banks_21_sramWrMask[7] && _zz_22) begin
      banks_21_mem_symbol7[banks_21_sramAddr] <= banks_21_sramWrData[63 : 56];
    end
    if(banks_21_sramWrMask[8] && _zz_22) begin
      banks_21_mem_symbol8[banks_21_sramAddr] <= banks_21_sramWrData[71 : 64];
    end
    if(banks_21_sramWrMask[9] && _zz_22) begin
      banks_21_mem_symbol9[banks_21_sramAddr] <= banks_21_sramWrData[79 : 72];
    end
    if(banks_21_sramWrMask[10] && _zz_22) begin
      banks_21_mem_symbol10[banks_21_sramAddr] <= banks_21_sramWrData[87 : 80];
    end
    if(banks_21_sramWrMask[11] && _zz_22) begin
      banks_21_mem_symbol11[banks_21_sramAddr] <= banks_21_sramWrData[95 : 88];
    end
    if(banks_21_sramWrMask[12] && _zz_22) begin
      banks_21_mem_symbol12[banks_21_sramAddr] <= banks_21_sramWrData[103 : 96];
    end
    if(banks_21_sramWrMask[13] && _zz_22) begin
      banks_21_mem_symbol13[banks_21_sramAddr] <= banks_21_sramWrData[111 : 104];
    end
    if(banks_21_sramWrMask[14] && _zz_22) begin
      banks_21_mem_symbol14[banks_21_sramAddr] <= banks_21_sramWrData[119 : 112];
    end
    if(banks_21_sramWrMask[15] && _zz_22) begin
      banks_21_mem_symbol15[banks_21_sramAddr] <= banks_21_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_21) begin
      banks_21_mem_symbol0[banks_21_sramAddr] <= banks_21_sramWrData[7 : 0];
    end
    if(_zz_21) begin
      banks_21_mem_symbol1[banks_21_sramAddr] <= banks_21_sramWrData[15 : 8];
    end
    if(_zz_21) begin
      banks_21_mem_symbol2[banks_21_sramAddr] <= banks_21_sramWrData[23 : 16];
    end
    if(_zz_21) begin
      banks_21_mem_symbol3[banks_21_sramAddr] <= banks_21_sramWrData[31 : 24];
    end
    if(_zz_21) begin
      banks_21_mem_symbol4[banks_21_sramAddr] <= banks_21_sramWrData[39 : 32];
    end
    if(_zz_21) begin
      banks_21_mem_symbol5[banks_21_sramAddr] <= banks_21_sramWrData[47 : 40];
    end
    if(_zz_21) begin
      banks_21_mem_symbol6[banks_21_sramAddr] <= banks_21_sramWrData[55 : 48];
    end
    if(_zz_21) begin
      banks_21_mem_symbol7[banks_21_sramAddr] <= banks_21_sramWrData[63 : 56];
    end
    if(_zz_21) begin
      banks_21_mem_symbol8[banks_21_sramAddr] <= banks_21_sramWrData[71 : 64];
    end
    if(_zz_21) begin
      banks_21_mem_symbol9[banks_21_sramAddr] <= banks_21_sramWrData[79 : 72];
    end
    if(_zz_21) begin
      banks_21_mem_symbol10[banks_21_sramAddr] <= banks_21_sramWrData[87 : 80];
    end
    if(_zz_21) begin
      banks_21_mem_symbol11[banks_21_sramAddr] <= banks_21_sramWrData[95 : 88];
    end
    if(_zz_21) begin
      banks_21_mem_symbol12[banks_21_sramAddr] <= banks_21_sramWrData[103 : 96];
    end
    if(_zz_21) begin
      banks_21_mem_symbol13[banks_21_sramAddr] <= banks_21_sramWrData[111 : 104];
    end
    if(_zz_21) begin
      banks_21_mem_symbol14[banks_21_sramAddr] <= banks_21_sramWrData[119 : 112];
    end
    if(_zz_21) begin
      banks_21_mem_symbol15[banks_21_sramAddr] <= banks_21_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_22_mem_spinal_port0 = {_zz_banks_22_memsymbol_read_15, _zz_banks_22_memsymbol_read_14, _zz_banks_22_memsymbol_read_13, _zz_banks_22_memsymbol_read_12, _zz_banks_22_memsymbol_read_11, _zz_banks_22_memsymbol_read_10, _zz_banks_22_memsymbol_read_9, _zz_banks_22_memsymbol_read_8, _zz_banks_22_memsymbol_read_7, _zz_banks_22_memsymbol_read_6, _zz_banks_22_memsymbol_read_5, _zz_banks_22_memsymbol_read_4, _zz_banks_22_memsymbol_read_3, _zz_banks_22_memsymbol_read_2, _zz_banks_22_memsymbol_read_1, _zz_banks_22_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_22_rdData) begin
      _zz_banks_22_memsymbol_read <= banks_22_mem_symbol0[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_1 <= banks_22_mem_symbol1[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_2 <= banks_22_mem_symbol2[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_3 <= banks_22_mem_symbol3[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_4 <= banks_22_mem_symbol4[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_5 <= banks_22_mem_symbol5[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_6 <= banks_22_mem_symbol6[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_7 <= banks_22_mem_symbol7[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_8 <= banks_22_mem_symbol8[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_9 <= banks_22_mem_symbol9[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_10 <= banks_22_mem_symbol10[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_11 <= banks_22_mem_symbol11[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_12 <= banks_22_mem_symbol12[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_13 <= banks_22_mem_symbol13[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_14 <= banks_22_mem_symbol14[banks_22_sramAddr];
      _zz_banks_22_memsymbol_read_15 <= banks_22_mem_symbol15[banks_22_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_22_sramWrMask[0] && _zz_20) begin
      banks_22_mem_symbol0[banks_22_sramAddr] <= banks_22_sramWrData[7 : 0];
    end
    if(banks_22_sramWrMask[1] && _zz_20) begin
      banks_22_mem_symbol1[banks_22_sramAddr] <= banks_22_sramWrData[15 : 8];
    end
    if(banks_22_sramWrMask[2] && _zz_20) begin
      banks_22_mem_symbol2[banks_22_sramAddr] <= banks_22_sramWrData[23 : 16];
    end
    if(banks_22_sramWrMask[3] && _zz_20) begin
      banks_22_mem_symbol3[banks_22_sramAddr] <= banks_22_sramWrData[31 : 24];
    end
    if(banks_22_sramWrMask[4] && _zz_20) begin
      banks_22_mem_symbol4[banks_22_sramAddr] <= banks_22_sramWrData[39 : 32];
    end
    if(banks_22_sramWrMask[5] && _zz_20) begin
      banks_22_mem_symbol5[banks_22_sramAddr] <= banks_22_sramWrData[47 : 40];
    end
    if(banks_22_sramWrMask[6] && _zz_20) begin
      banks_22_mem_symbol6[banks_22_sramAddr] <= banks_22_sramWrData[55 : 48];
    end
    if(banks_22_sramWrMask[7] && _zz_20) begin
      banks_22_mem_symbol7[banks_22_sramAddr] <= banks_22_sramWrData[63 : 56];
    end
    if(banks_22_sramWrMask[8] && _zz_20) begin
      banks_22_mem_symbol8[banks_22_sramAddr] <= banks_22_sramWrData[71 : 64];
    end
    if(banks_22_sramWrMask[9] && _zz_20) begin
      banks_22_mem_symbol9[banks_22_sramAddr] <= banks_22_sramWrData[79 : 72];
    end
    if(banks_22_sramWrMask[10] && _zz_20) begin
      banks_22_mem_symbol10[banks_22_sramAddr] <= banks_22_sramWrData[87 : 80];
    end
    if(banks_22_sramWrMask[11] && _zz_20) begin
      banks_22_mem_symbol11[banks_22_sramAddr] <= banks_22_sramWrData[95 : 88];
    end
    if(banks_22_sramWrMask[12] && _zz_20) begin
      banks_22_mem_symbol12[banks_22_sramAddr] <= banks_22_sramWrData[103 : 96];
    end
    if(banks_22_sramWrMask[13] && _zz_20) begin
      banks_22_mem_symbol13[banks_22_sramAddr] <= banks_22_sramWrData[111 : 104];
    end
    if(banks_22_sramWrMask[14] && _zz_20) begin
      banks_22_mem_symbol14[banks_22_sramAddr] <= banks_22_sramWrData[119 : 112];
    end
    if(banks_22_sramWrMask[15] && _zz_20) begin
      banks_22_mem_symbol15[banks_22_sramAddr] <= banks_22_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_19) begin
      banks_22_mem_symbol0[banks_22_sramAddr] <= banks_22_sramWrData[7 : 0];
    end
    if(_zz_19) begin
      banks_22_mem_symbol1[banks_22_sramAddr] <= banks_22_sramWrData[15 : 8];
    end
    if(_zz_19) begin
      banks_22_mem_symbol2[banks_22_sramAddr] <= banks_22_sramWrData[23 : 16];
    end
    if(_zz_19) begin
      banks_22_mem_symbol3[banks_22_sramAddr] <= banks_22_sramWrData[31 : 24];
    end
    if(_zz_19) begin
      banks_22_mem_symbol4[banks_22_sramAddr] <= banks_22_sramWrData[39 : 32];
    end
    if(_zz_19) begin
      banks_22_mem_symbol5[banks_22_sramAddr] <= banks_22_sramWrData[47 : 40];
    end
    if(_zz_19) begin
      banks_22_mem_symbol6[banks_22_sramAddr] <= banks_22_sramWrData[55 : 48];
    end
    if(_zz_19) begin
      banks_22_mem_symbol7[banks_22_sramAddr] <= banks_22_sramWrData[63 : 56];
    end
    if(_zz_19) begin
      banks_22_mem_symbol8[banks_22_sramAddr] <= banks_22_sramWrData[71 : 64];
    end
    if(_zz_19) begin
      banks_22_mem_symbol9[banks_22_sramAddr] <= banks_22_sramWrData[79 : 72];
    end
    if(_zz_19) begin
      banks_22_mem_symbol10[banks_22_sramAddr] <= banks_22_sramWrData[87 : 80];
    end
    if(_zz_19) begin
      banks_22_mem_symbol11[banks_22_sramAddr] <= banks_22_sramWrData[95 : 88];
    end
    if(_zz_19) begin
      banks_22_mem_symbol12[banks_22_sramAddr] <= banks_22_sramWrData[103 : 96];
    end
    if(_zz_19) begin
      banks_22_mem_symbol13[banks_22_sramAddr] <= banks_22_sramWrData[111 : 104];
    end
    if(_zz_19) begin
      banks_22_mem_symbol14[banks_22_sramAddr] <= banks_22_sramWrData[119 : 112];
    end
    if(_zz_19) begin
      banks_22_mem_symbol15[banks_22_sramAddr] <= banks_22_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_23_mem_spinal_port0 = {_zz_banks_23_memsymbol_read_15, _zz_banks_23_memsymbol_read_14, _zz_banks_23_memsymbol_read_13, _zz_banks_23_memsymbol_read_12, _zz_banks_23_memsymbol_read_11, _zz_banks_23_memsymbol_read_10, _zz_banks_23_memsymbol_read_9, _zz_banks_23_memsymbol_read_8, _zz_banks_23_memsymbol_read_7, _zz_banks_23_memsymbol_read_6, _zz_banks_23_memsymbol_read_5, _zz_banks_23_memsymbol_read_4, _zz_banks_23_memsymbol_read_3, _zz_banks_23_memsymbol_read_2, _zz_banks_23_memsymbol_read_1, _zz_banks_23_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_23_rdData) begin
      _zz_banks_23_memsymbol_read <= banks_23_mem_symbol0[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_1 <= banks_23_mem_symbol1[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_2 <= banks_23_mem_symbol2[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_3 <= banks_23_mem_symbol3[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_4 <= banks_23_mem_symbol4[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_5 <= banks_23_mem_symbol5[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_6 <= banks_23_mem_symbol6[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_7 <= banks_23_mem_symbol7[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_8 <= banks_23_mem_symbol8[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_9 <= banks_23_mem_symbol9[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_10 <= banks_23_mem_symbol10[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_11 <= banks_23_mem_symbol11[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_12 <= banks_23_mem_symbol12[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_13 <= banks_23_mem_symbol13[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_14 <= banks_23_mem_symbol14[banks_23_sramAddr];
      _zz_banks_23_memsymbol_read_15 <= banks_23_mem_symbol15[banks_23_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_23_sramWrMask[0] && _zz_18) begin
      banks_23_mem_symbol0[banks_23_sramAddr] <= banks_23_sramWrData[7 : 0];
    end
    if(banks_23_sramWrMask[1] && _zz_18) begin
      banks_23_mem_symbol1[banks_23_sramAddr] <= banks_23_sramWrData[15 : 8];
    end
    if(banks_23_sramWrMask[2] && _zz_18) begin
      banks_23_mem_symbol2[banks_23_sramAddr] <= banks_23_sramWrData[23 : 16];
    end
    if(banks_23_sramWrMask[3] && _zz_18) begin
      banks_23_mem_symbol3[banks_23_sramAddr] <= banks_23_sramWrData[31 : 24];
    end
    if(banks_23_sramWrMask[4] && _zz_18) begin
      banks_23_mem_symbol4[banks_23_sramAddr] <= banks_23_sramWrData[39 : 32];
    end
    if(banks_23_sramWrMask[5] && _zz_18) begin
      banks_23_mem_symbol5[banks_23_sramAddr] <= banks_23_sramWrData[47 : 40];
    end
    if(banks_23_sramWrMask[6] && _zz_18) begin
      banks_23_mem_symbol6[banks_23_sramAddr] <= banks_23_sramWrData[55 : 48];
    end
    if(banks_23_sramWrMask[7] && _zz_18) begin
      banks_23_mem_symbol7[banks_23_sramAddr] <= banks_23_sramWrData[63 : 56];
    end
    if(banks_23_sramWrMask[8] && _zz_18) begin
      banks_23_mem_symbol8[banks_23_sramAddr] <= banks_23_sramWrData[71 : 64];
    end
    if(banks_23_sramWrMask[9] && _zz_18) begin
      banks_23_mem_symbol9[banks_23_sramAddr] <= banks_23_sramWrData[79 : 72];
    end
    if(banks_23_sramWrMask[10] && _zz_18) begin
      banks_23_mem_symbol10[banks_23_sramAddr] <= banks_23_sramWrData[87 : 80];
    end
    if(banks_23_sramWrMask[11] && _zz_18) begin
      banks_23_mem_symbol11[banks_23_sramAddr] <= banks_23_sramWrData[95 : 88];
    end
    if(banks_23_sramWrMask[12] && _zz_18) begin
      banks_23_mem_symbol12[banks_23_sramAddr] <= banks_23_sramWrData[103 : 96];
    end
    if(banks_23_sramWrMask[13] && _zz_18) begin
      banks_23_mem_symbol13[banks_23_sramAddr] <= banks_23_sramWrData[111 : 104];
    end
    if(banks_23_sramWrMask[14] && _zz_18) begin
      banks_23_mem_symbol14[banks_23_sramAddr] <= banks_23_sramWrData[119 : 112];
    end
    if(banks_23_sramWrMask[15] && _zz_18) begin
      banks_23_mem_symbol15[banks_23_sramAddr] <= banks_23_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_17) begin
      banks_23_mem_symbol0[banks_23_sramAddr] <= banks_23_sramWrData[7 : 0];
    end
    if(_zz_17) begin
      banks_23_mem_symbol1[banks_23_sramAddr] <= banks_23_sramWrData[15 : 8];
    end
    if(_zz_17) begin
      banks_23_mem_symbol2[banks_23_sramAddr] <= banks_23_sramWrData[23 : 16];
    end
    if(_zz_17) begin
      banks_23_mem_symbol3[banks_23_sramAddr] <= banks_23_sramWrData[31 : 24];
    end
    if(_zz_17) begin
      banks_23_mem_symbol4[banks_23_sramAddr] <= banks_23_sramWrData[39 : 32];
    end
    if(_zz_17) begin
      banks_23_mem_symbol5[banks_23_sramAddr] <= banks_23_sramWrData[47 : 40];
    end
    if(_zz_17) begin
      banks_23_mem_symbol6[banks_23_sramAddr] <= banks_23_sramWrData[55 : 48];
    end
    if(_zz_17) begin
      banks_23_mem_symbol7[banks_23_sramAddr] <= banks_23_sramWrData[63 : 56];
    end
    if(_zz_17) begin
      banks_23_mem_symbol8[banks_23_sramAddr] <= banks_23_sramWrData[71 : 64];
    end
    if(_zz_17) begin
      banks_23_mem_symbol9[banks_23_sramAddr] <= banks_23_sramWrData[79 : 72];
    end
    if(_zz_17) begin
      banks_23_mem_symbol10[banks_23_sramAddr] <= banks_23_sramWrData[87 : 80];
    end
    if(_zz_17) begin
      banks_23_mem_symbol11[banks_23_sramAddr] <= banks_23_sramWrData[95 : 88];
    end
    if(_zz_17) begin
      banks_23_mem_symbol12[banks_23_sramAddr] <= banks_23_sramWrData[103 : 96];
    end
    if(_zz_17) begin
      banks_23_mem_symbol13[banks_23_sramAddr] <= banks_23_sramWrData[111 : 104];
    end
    if(_zz_17) begin
      banks_23_mem_symbol14[banks_23_sramAddr] <= banks_23_sramWrData[119 : 112];
    end
    if(_zz_17) begin
      banks_23_mem_symbol15[banks_23_sramAddr] <= banks_23_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_24_mem_spinal_port0 = {_zz_banks_24_memsymbol_read_15, _zz_banks_24_memsymbol_read_14, _zz_banks_24_memsymbol_read_13, _zz_banks_24_memsymbol_read_12, _zz_banks_24_memsymbol_read_11, _zz_banks_24_memsymbol_read_10, _zz_banks_24_memsymbol_read_9, _zz_banks_24_memsymbol_read_8, _zz_banks_24_memsymbol_read_7, _zz_banks_24_memsymbol_read_6, _zz_banks_24_memsymbol_read_5, _zz_banks_24_memsymbol_read_4, _zz_banks_24_memsymbol_read_3, _zz_banks_24_memsymbol_read_2, _zz_banks_24_memsymbol_read_1, _zz_banks_24_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_24_rdData) begin
      _zz_banks_24_memsymbol_read <= banks_24_mem_symbol0[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_1 <= banks_24_mem_symbol1[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_2 <= banks_24_mem_symbol2[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_3 <= banks_24_mem_symbol3[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_4 <= banks_24_mem_symbol4[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_5 <= banks_24_mem_symbol5[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_6 <= banks_24_mem_symbol6[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_7 <= banks_24_mem_symbol7[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_8 <= banks_24_mem_symbol8[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_9 <= banks_24_mem_symbol9[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_10 <= banks_24_mem_symbol10[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_11 <= banks_24_mem_symbol11[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_12 <= banks_24_mem_symbol12[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_13 <= banks_24_mem_symbol13[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_14 <= banks_24_mem_symbol14[banks_24_sramAddr];
      _zz_banks_24_memsymbol_read_15 <= banks_24_mem_symbol15[banks_24_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_24_sramWrMask[0] && _zz_16) begin
      banks_24_mem_symbol0[banks_24_sramAddr] <= banks_24_sramWrData[7 : 0];
    end
    if(banks_24_sramWrMask[1] && _zz_16) begin
      banks_24_mem_symbol1[banks_24_sramAddr] <= banks_24_sramWrData[15 : 8];
    end
    if(banks_24_sramWrMask[2] && _zz_16) begin
      banks_24_mem_symbol2[banks_24_sramAddr] <= banks_24_sramWrData[23 : 16];
    end
    if(banks_24_sramWrMask[3] && _zz_16) begin
      banks_24_mem_symbol3[banks_24_sramAddr] <= banks_24_sramWrData[31 : 24];
    end
    if(banks_24_sramWrMask[4] && _zz_16) begin
      banks_24_mem_symbol4[banks_24_sramAddr] <= banks_24_sramWrData[39 : 32];
    end
    if(banks_24_sramWrMask[5] && _zz_16) begin
      banks_24_mem_symbol5[banks_24_sramAddr] <= banks_24_sramWrData[47 : 40];
    end
    if(banks_24_sramWrMask[6] && _zz_16) begin
      banks_24_mem_symbol6[banks_24_sramAddr] <= banks_24_sramWrData[55 : 48];
    end
    if(banks_24_sramWrMask[7] && _zz_16) begin
      banks_24_mem_symbol7[banks_24_sramAddr] <= banks_24_sramWrData[63 : 56];
    end
    if(banks_24_sramWrMask[8] && _zz_16) begin
      banks_24_mem_symbol8[banks_24_sramAddr] <= banks_24_sramWrData[71 : 64];
    end
    if(banks_24_sramWrMask[9] && _zz_16) begin
      banks_24_mem_symbol9[banks_24_sramAddr] <= banks_24_sramWrData[79 : 72];
    end
    if(banks_24_sramWrMask[10] && _zz_16) begin
      banks_24_mem_symbol10[banks_24_sramAddr] <= banks_24_sramWrData[87 : 80];
    end
    if(banks_24_sramWrMask[11] && _zz_16) begin
      banks_24_mem_symbol11[banks_24_sramAddr] <= banks_24_sramWrData[95 : 88];
    end
    if(banks_24_sramWrMask[12] && _zz_16) begin
      banks_24_mem_symbol12[banks_24_sramAddr] <= banks_24_sramWrData[103 : 96];
    end
    if(banks_24_sramWrMask[13] && _zz_16) begin
      banks_24_mem_symbol13[banks_24_sramAddr] <= banks_24_sramWrData[111 : 104];
    end
    if(banks_24_sramWrMask[14] && _zz_16) begin
      banks_24_mem_symbol14[banks_24_sramAddr] <= banks_24_sramWrData[119 : 112];
    end
    if(banks_24_sramWrMask[15] && _zz_16) begin
      banks_24_mem_symbol15[banks_24_sramAddr] <= banks_24_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_15) begin
      banks_24_mem_symbol0[banks_24_sramAddr] <= banks_24_sramWrData[7 : 0];
    end
    if(_zz_15) begin
      banks_24_mem_symbol1[banks_24_sramAddr] <= banks_24_sramWrData[15 : 8];
    end
    if(_zz_15) begin
      banks_24_mem_symbol2[banks_24_sramAddr] <= banks_24_sramWrData[23 : 16];
    end
    if(_zz_15) begin
      banks_24_mem_symbol3[banks_24_sramAddr] <= banks_24_sramWrData[31 : 24];
    end
    if(_zz_15) begin
      banks_24_mem_symbol4[banks_24_sramAddr] <= banks_24_sramWrData[39 : 32];
    end
    if(_zz_15) begin
      banks_24_mem_symbol5[banks_24_sramAddr] <= banks_24_sramWrData[47 : 40];
    end
    if(_zz_15) begin
      banks_24_mem_symbol6[banks_24_sramAddr] <= banks_24_sramWrData[55 : 48];
    end
    if(_zz_15) begin
      banks_24_mem_symbol7[banks_24_sramAddr] <= banks_24_sramWrData[63 : 56];
    end
    if(_zz_15) begin
      banks_24_mem_symbol8[banks_24_sramAddr] <= banks_24_sramWrData[71 : 64];
    end
    if(_zz_15) begin
      banks_24_mem_symbol9[banks_24_sramAddr] <= banks_24_sramWrData[79 : 72];
    end
    if(_zz_15) begin
      banks_24_mem_symbol10[banks_24_sramAddr] <= banks_24_sramWrData[87 : 80];
    end
    if(_zz_15) begin
      banks_24_mem_symbol11[banks_24_sramAddr] <= banks_24_sramWrData[95 : 88];
    end
    if(_zz_15) begin
      banks_24_mem_symbol12[banks_24_sramAddr] <= banks_24_sramWrData[103 : 96];
    end
    if(_zz_15) begin
      banks_24_mem_symbol13[banks_24_sramAddr] <= banks_24_sramWrData[111 : 104];
    end
    if(_zz_15) begin
      banks_24_mem_symbol14[banks_24_sramAddr] <= banks_24_sramWrData[119 : 112];
    end
    if(_zz_15) begin
      banks_24_mem_symbol15[banks_24_sramAddr] <= banks_24_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_25_mem_spinal_port0 = {_zz_banks_25_memsymbol_read_15, _zz_banks_25_memsymbol_read_14, _zz_banks_25_memsymbol_read_13, _zz_banks_25_memsymbol_read_12, _zz_banks_25_memsymbol_read_11, _zz_banks_25_memsymbol_read_10, _zz_banks_25_memsymbol_read_9, _zz_banks_25_memsymbol_read_8, _zz_banks_25_memsymbol_read_7, _zz_banks_25_memsymbol_read_6, _zz_banks_25_memsymbol_read_5, _zz_banks_25_memsymbol_read_4, _zz_banks_25_memsymbol_read_3, _zz_banks_25_memsymbol_read_2, _zz_banks_25_memsymbol_read_1, _zz_banks_25_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_25_rdData) begin
      _zz_banks_25_memsymbol_read <= banks_25_mem_symbol0[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_1 <= banks_25_mem_symbol1[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_2 <= banks_25_mem_symbol2[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_3 <= banks_25_mem_symbol3[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_4 <= banks_25_mem_symbol4[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_5 <= banks_25_mem_symbol5[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_6 <= banks_25_mem_symbol6[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_7 <= banks_25_mem_symbol7[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_8 <= banks_25_mem_symbol8[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_9 <= banks_25_mem_symbol9[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_10 <= banks_25_mem_symbol10[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_11 <= banks_25_mem_symbol11[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_12 <= banks_25_mem_symbol12[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_13 <= banks_25_mem_symbol13[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_14 <= banks_25_mem_symbol14[banks_25_sramAddr];
      _zz_banks_25_memsymbol_read_15 <= banks_25_mem_symbol15[banks_25_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_25_sramWrMask[0] && _zz_14) begin
      banks_25_mem_symbol0[banks_25_sramAddr] <= banks_25_sramWrData[7 : 0];
    end
    if(banks_25_sramWrMask[1] && _zz_14) begin
      banks_25_mem_symbol1[banks_25_sramAddr] <= banks_25_sramWrData[15 : 8];
    end
    if(banks_25_sramWrMask[2] && _zz_14) begin
      banks_25_mem_symbol2[banks_25_sramAddr] <= banks_25_sramWrData[23 : 16];
    end
    if(banks_25_sramWrMask[3] && _zz_14) begin
      banks_25_mem_symbol3[banks_25_sramAddr] <= banks_25_sramWrData[31 : 24];
    end
    if(banks_25_sramWrMask[4] && _zz_14) begin
      banks_25_mem_symbol4[banks_25_sramAddr] <= banks_25_sramWrData[39 : 32];
    end
    if(banks_25_sramWrMask[5] && _zz_14) begin
      banks_25_mem_symbol5[banks_25_sramAddr] <= banks_25_sramWrData[47 : 40];
    end
    if(banks_25_sramWrMask[6] && _zz_14) begin
      banks_25_mem_symbol6[banks_25_sramAddr] <= banks_25_sramWrData[55 : 48];
    end
    if(banks_25_sramWrMask[7] && _zz_14) begin
      banks_25_mem_symbol7[banks_25_sramAddr] <= banks_25_sramWrData[63 : 56];
    end
    if(banks_25_sramWrMask[8] && _zz_14) begin
      banks_25_mem_symbol8[banks_25_sramAddr] <= banks_25_sramWrData[71 : 64];
    end
    if(banks_25_sramWrMask[9] && _zz_14) begin
      banks_25_mem_symbol9[banks_25_sramAddr] <= banks_25_sramWrData[79 : 72];
    end
    if(banks_25_sramWrMask[10] && _zz_14) begin
      banks_25_mem_symbol10[banks_25_sramAddr] <= banks_25_sramWrData[87 : 80];
    end
    if(banks_25_sramWrMask[11] && _zz_14) begin
      banks_25_mem_symbol11[banks_25_sramAddr] <= banks_25_sramWrData[95 : 88];
    end
    if(banks_25_sramWrMask[12] && _zz_14) begin
      banks_25_mem_symbol12[banks_25_sramAddr] <= banks_25_sramWrData[103 : 96];
    end
    if(banks_25_sramWrMask[13] && _zz_14) begin
      banks_25_mem_symbol13[banks_25_sramAddr] <= banks_25_sramWrData[111 : 104];
    end
    if(banks_25_sramWrMask[14] && _zz_14) begin
      banks_25_mem_symbol14[banks_25_sramAddr] <= banks_25_sramWrData[119 : 112];
    end
    if(banks_25_sramWrMask[15] && _zz_14) begin
      banks_25_mem_symbol15[banks_25_sramAddr] <= banks_25_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_13) begin
      banks_25_mem_symbol0[banks_25_sramAddr] <= banks_25_sramWrData[7 : 0];
    end
    if(_zz_13) begin
      banks_25_mem_symbol1[banks_25_sramAddr] <= banks_25_sramWrData[15 : 8];
    end
    if(_zz_13) begin
      banks_25_mem_symbol2[banks_25_sramAddr] <= banks_25_sramWrData[23 : 16];
    end
    if(_zz_13) begin
      banks_25_mem_symbol3[banks_25_sramAddr] <= banks_25_sramWrData[31 : 24];
    end
    if(_zz_13) begin
      banks_25_mem_symbol4[banks_25_sramAddr] <= banks_25_sramWrData[39 : 32];
    end
    if(_zz_13) begin
      banks_25_mem_symbol5[banks_25_sramAddr] <= banks_25_sramWrData[47 : 40];
    end
    if(_zz_13) begin
      banks_25_mem_symbol6[banks_25_sramAddr] <= banks_25_sramWrData[55 : 48];
    end
    if(_zz_13) begin
      banks_25_mem_symbol7[banks_25_sramAddr] <= banks_25_sramWrData[63 : 56];
    end
    if(_zz_13) begin
      banks_25_mem_symbol8[banks_25_sramAddr] <= banks_25_sramWrData[71 : 64];
    end
    if(_zz_13) begin
      banks_25_mem_symbol9[banks_25_sramAddr] <= banks_25_sramWrData[79 : 72];
    end
    if(_zz_13) begin
      banks_25_mem_symbol10[banks_25_sramAddr] <= banks_25_sramWrData[87 : 80];
    end
    if(_zz_13) begin
      banks_25_mem_symbol11[banks_25_sramAddr] <= banks_25_sramWrData[95 : 88];
    end
    if(_zz_13) begin
      banks_25_mem_symbol12[banks_25_sramAddr] <= banks_25_sramWrData[103 : 96];
    end
    if(_zz_13) begin
      banks_25_mem_symbol13[banks_25_sramAddr] <= banks_25_sramWrData[111 : 104];
    end
    if(_zz_13) begin
      banks_25_mem_symbol14[banks_25_sramAddr] <= banks_25_sramWrData[119 : 112];
    end
    if(_zz_13) begin
      banks_25_mem_symbol15[banks_25_sramAddr] <= banks_25_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_26_mem_spinal_port0 = {_zz_banks_26_memsymbol_read_15, _zz_banks_26_memsymbol_read_14, _zz_banks_26_memsymbol_read_13, _zz_banks_26_memsymbol_read_12, _zz_banks_26_memsymbol_read_11, _zz_banks_26_memsymbol_read_10, _zz_banks_26_memsymbol_read_9, _zz_banks_26_memsymbol_read_8, _zz_banks_26_memsymbol_read_7, _zz_banks_26_memsymbol_read_6, _zz_banks_26_memsymbol_read_5, _zz_banks_26_memsymbol_read_4, _zz_banks_26_memsymbol_read_3, _zz_banks_26_memsymbol_read_2, _zz_banks_26_memsymbol_read_1, _zz_banks_26_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_26_rdData) begin
      _zz_banks_26_memsymbol_read <= banks_26_mem_symbol0[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_1 <= banks_26_mem_symbol1[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_2 <= banks_26_mem_symbol2[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_3 <= banks_26_mem_symbol3[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_4 <= banks_26_mem_symbol4[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_5 <= banks_26_mem_symbol5[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_6 <= banks_26_mem_symbol6[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_7 <= banks_26_mem_symbol7[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_8 <= banks_26_mem_symbol8[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_9 <= banks_26_mem_symbol9[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_10 <= banks_26_mem_symbol10[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_11 <= banks_26_mem_symbol11[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_12 <= banks_26_mem_symbol12[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_13 <= banks_26_mem_symbol13[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_14 <= banks_26_mem_symbol14[banks_26_sramAddr];
      _zz_banks_26_memsymbol_read_15 <= banks_26_mem_symbol15[banks_26_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_26_sramWrMask[0] && _zz_12) begin
      banks_26_mem_symbol0[banks_26_sramAddr] <= banks_26_sramWrData[7 : 0];
    end
    if(banks_26_sramWrMask[1] && _zz_12) begin
      banks_26_mem_symbol1[banks_26_sramAddr] <= banks_26_sramWrData[15 : 8];
    end
    if(banks_26_sramWrMask[2] && _zz_12) begin
      banks_26_mem_symbol2[banks_26_sramAddr] <= banks_26_sramWrData[23 : 16];
    end
    if(banks_26_sramWrMask[3] && _zz_12) begin
      banks_26_mem_symbol3[banks_26_sramAddr] <= banks_26_sramWrData[31 : 24];
    end
    if(banks_26_sramWrMask[4] && _zz_12) begin
      banks_26_mem_symbol4[banks_26_sramAddr] <= banks_26_sramWrData[39 : 32];
    end
    if(banks_26_sramWrMask[5] && _zz_12) begin
      banks_26_mem_symbol5[banks_26_sramAddr] <= banks_26_sramWrData[47 : 40];
    end
    if(banks_26_sramWrMask[6] && _zz_12) begin
      banks_26_mem_symbol6[banks_26_sramAddr] <= banks_26_sramWrData[55 : 48];
    end
    if(banks_26_sramWrMask[7] && _zz_12) begin
      banks_26_mem_symbol7[banks_26_sramAddr] <= banks_26_sramWrData[63 : 56];
    end
    if(banks_26_sramWrMask[8] && _zz_12) begin
      banks_26_mem_symbol8[banks_26_sramAddr] <= banks_26_sramWrData[71 : 64];
    end
    if(banks_26_sramWrMask[9] && _zz_12) begin
      banks_26_mem_symbol9[banks_26_sramAddr] <= banks_26_sramWrData[79 : 72];
    end
    if(banks_26_sramWrMask[10] && _zz_12) begin
      banks_26_mem_symbol10[banks_26_sramAddr] <= banks_26_sramWrData[87 : 80];
    end
    if(banks_26_sramWrMask[11] && _zz_12) begin
      banks_26_mem_symbol11[banks_26_sramAddr] <= banks_26_sramWrData[95 : 88];
    end
    if(banks_26_sramWrMask[12] && _zz_12) begin
      banks_26_mem_symbol12[banks_26_sramAddr] <= banks_26_sramWrData[103 : 96];
    end
    if(banks_26_sramWrMask[13] && _zz_12) begin
      banks_26_mem_symbol13[banks_26_sramAddr] <= banks_26_sramWrData[111 : 104];
    end
    if(banks_26_sramWrMask[14] && _zz_12) begin
      banks_26_mem_symbol14[banks_26_sramAddr] <= banks_26_sramWrData[119 : 112];
    end
    if(banks_26_sramWrMask[15] && _zz_12) begin
      banks_26_mem_symbol15[banks_26_sramAddr] <= banks_26_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_11) begin
      banks_26_mem_symbol0[banks_26_sramAddr] <= banks_26_sramWrData[7 : 0];
    end
    if(_zz_11) begin
      banks_26_mem_symbol1[banks_26_sramAddr] <= banks_26_sramWrData[15 : 8];
    end
    if(_zz_11) begin
      banks_26_mem_symbol2[banks_26_sramAddr] <= banks_26_sramWrData[23 : 16];
    end
    if(_zz_11) begin
      banks_26_mem_symbol3[banks_26_sramAddr] <= banks_26_sramWrData[31 : 24];
    end
    if(_zz_11) begin
      banks_26_mem_symbol4[banks_26_sramAddr] <= banks_26_sramWrData[39 : 32];
    end
    if(_zz_11) begin
      banks_26_mem_symbol5[banks_26_sramAddr] <= banks_26_sramWrData[47 : 40];
    end
    if(_zz_11) begin
      banks_26_mem_symbol6[banks_26_sramAddr] <= banks_26_sramWrData[55 : 48];
    end
    if(_zz_11) begin
      banks_26_mem_symbol7[banks_26_sramAddr] <= banks_26_sramWrData[63 : 56];
    end
    if(_zz_11) begin
      banks_26_mem_symbol8[banks_26_sramAddr] <= banks_26_sramWrData[71 : 64];
    end
    if(_zz_11) begin
      banks_26_mem_symbol9[banks_26_sramAddr] <= banks_26_sramWrData[79 : 72];
    end
    if(_zz_11) begin
      banks_26_mem_symbol10[banks_26_sramAddr] <= banks_26_sramWrData[87 : 80];
    end
    if(_zz_11) begin
      banks_26_mem_symbol11[banks_26_sramAddr] <= banks_26_sramWrData[95 : 88];
    end
    if(_zz_11) begin
      banks_26_mem_symbol12[banks_26_sramAddr] <= banks_26_sramWrData[103 : 96];
    end
    if(_zz_11) begin
      banks_26_mem_symbol13[banks_26_sramAddr] <= banks_26_sramWrData[111 : 104];
    end
    if(_zz_11) begin
      banks_26_mem_symbol14[banks_26_sramAddr] <= banks_26_sramWrData[119 : 112];
    end
    if(_zz_11) begin
      banks_26_mem_symbol15[banks_26_sramAddr] <= banks_26_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_27_mem_spinal_port0 = {_zz_banks_27_memsymbol_read_15, _zz_banks_27_memsymbol_read_14, _zz_banks_27_memsymbol_read_13, _zz_banks_27_memsymbol_read_12, _zz_banks_27_memsymbol_read_11, _zz_banks_27_memsymbol_read_10, _zz_banks_27_memsymbol_read_9, _zz_banks_27_memsymbol_read_8, _zz_banks_27_memsymbol_read_7, _zz_banks_27_memsymbol_read_6, _zz_banks_27_memsymbol_read_5, _zz_banks_27_memsymbol_read_4, _zz_banks_27_memsymbol_read_3, _zz_banks_27_memsymbol_read_2, _zz_banks_27_memsymbol_read_1, _zz_banks_27_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_27_rdData) begin
      _zz_banks_27_memsymbol_read <= banks_27_mem_symbol0[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_1 <= banks_27_mem_symbol1[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_2 <= banks_27_mem_symbol2[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_3 <= banks_27_mem_symbol3[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_4 <= banks_27_mem_symbol4[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_5 <= banks_27_mem_symbol5[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_6 <= banks_27_mem_symbol6[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_7 <= banks_27_mem_symbol7[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_8 <= banks_27_mem_symbol8[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_9 <= banks_27_mem_symbol9[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_10 <= banks_27_mem_symbol10[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_11 <= banks_27_mem_symbol11[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_12 <= banks_27_mem_symbol12[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_13 <= banks_27_mem_symbol13[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_14 <= banks_27_mem_symbol14[banks_27_sramAddr];
      _zz_banks_27_memsymbol_read_15 <= banks_27_mem_symbol15[banks_27_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_27_sramWrMask[0] && _zz_10) begin
      banks_27_mem_symbol0[banks_27_sramAddr] <= banks_27_sramWrData[7 : 0];
    end
    if(banks_27_sramWrMask[1] && _zz_10) begin
      banks_27_mem_symbol1[banks_27_sramAddr] <= banks_27_sramWrData[15 : 8];
    end
    if(banks_27_sramWrMask[2] && _zz_10) begin
      banks_27_mem_symbol2[banks_27_sramAddr] <= banks_27_sramWrData[23 : 16];
    end
    if(banks_27_sramWrMask[3] && _zz_10) begin
      banks_27_mem_symbol3[banks_27_sramAddr] <= banks_27_sramWrData[31 : 24];
    end
    if(banks_27_sramWrMask[4] && _zz_10) begin
      banks_27_mem_symbol4[banks_27_sramAddr] <= banks_27_sramWrData[39 : 32];
    end
    if(banks_27_sramWrMask[5] && _zz_10) begin
      banks_27_mem_symbol5[banks_27_sramAddr] <= banks_27_sramWrData[47 : 40];
    end
    if(banks_27_sramWrMask[6] && _zz_10) begin
      banks_27_mem_symbol6[banks_27_sramAddr] <= banks_27_sramWrData[55 : 48];
    end
    if(banks_27_sramWrMask[7] && _zz_10) begin
      banks_27_mem_symbol7[banks_27_sramAddr] <= banks_27_sramWrData[63 : 56];
    end
    if(banks_27_sramWrMask[8] && _zz_10) begin
      banks_27_mem_symbol8[banks_27_sramAddr] <= banks_27_sramWrData[71 : 64];
    end
    if(banks_27_sramWrMask[9] && _zz_10) begin
      banks_27_mem_symbol9[banks_27_sramAddr] <= banks_27_sramWrData[79 : 72];
    end
    if(banks_27_sramWrMask[10] && _zz_10) begin
      banks_27_mem_symbol10[banks_27_sramAddr] <= banks_27_sramWrData[87 : 80];
    end
    if(banks_27_sramWrMask[11] && _zz_10) begin
      banks_27_mem_symbol11[banks_27_sramAddr] <= banks_27_sramWrData[95 : 88];
    end
    if(banks_27_sramWrMask[12] && _zz_10) begin
      banks_27_mem_symbol12[banks_27_sramAddr] <= banks_27_sramWrData[103 : 96];
    end
    if(banks_27_sramWrMask[13] && _zz_10) begin
      banks_27_mem_symbol13[banks_27_sramAddr] <= banks_27_sramWrData[111 : 104];
    end
    if(banks_27_sramWrMask[14] && _zz_10) begin
      banks_27_mem_symbol14[banks_27_sramAddr] <= banks_27_sramWrData[119 : 112];
    end
    if(banks_27_sramWrMask[15] && _zz_10) begin
      banks_27_mem_symbol15[banks_27_sramAddr] <= banks_27_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_9) begin
      banks_27_mem_symbol0[banks_27_sramAddr] <= banks_27_sramWrData[7 : 0];
    end
    if(_zz_9) begin
      banks_27_mem_symbol1[banks_27_sramAddr] <= banks_27_sramWrData[15 : 8];
    end
    if(_zz_9) begin
      banks_27_mem_symbol2[banks_27_sramAddr] <= banks_27_sramWrData[23 : 16];
    end
    if(_zz_9) begin
      banks_27_mem_symbol3[banks_27_sramAddr] <= banks_27_sramWrData[31 : 24];
    end
    if(_zz_9) begin
      banks_27_mem_symbol4[banks_27_sramAddr] <= banks_27_sramWrData[39 : 32];
    end
    if(_zz_9) begin
      banks_27_mem_symbol5[banks_27_sramAddr] <= banks_27_sramWrData[47 : 40];
    end
    if(_zz_9) begin
      banks_27_mem_symbol6[banks_27_sramAddr] <= banks_27_sramWrData[55 : 48];
    end
    if(_zz_9) begin
      banks_27_mem_symbol7[banks_27_sramAddr] <= banks_27_sramWrData[63 : 56];
    end
    if(_zz_9) begin
      banks_27_mem_symbol8[banks_27_sramAddr] <= banks_27_sramWrData[71 : 64];
    end
    if(_zz_9) begin
      banks_27_mem_symbol9[banks_27_sramAddr] <= banks_27_sramWrData[79 : 72];
    end
    if(_zz_9) begin
      banks_27_mem_symbol10[banks_27_sramAddr] <= banks_27_sramWrData[87 : 80];
    end
    if(_zz_9) begin
      banks_27_mem_symbol11[banks_27_sramAddr] <= banks_27_sramWrData[95 : 88];
    end
    if(_zz_9) begin
      banks_27_mem_symbol12[banks_27_sramAddr] <= banks_27_sramWrData[103 : 96];
    end
    if(_zz_9) begin
      banks_27_mem_symbol13[banks_27_sramAddr] <= banks_27_sramWrData[111 : 104];
    end
    if(_zz_9) begin
      banks_27_mem_symbol14[banks_27_sramAddr] <= banks_27_sramWrData[119 : 112];
    end
    if(_zz_9) begin
      banks_27_mem_symbol15[banks_27_sramAddr] <= banks_27_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_28_mem_spinal_port0 = {_zz_banks_28_memsymbol_read_15, _zz_banks_28_memsymbol_read_14, _zz_banks_28_memsymbol_read_13, _zz_banks_28_memsymbol_read_12, _zz_banks_28_memsymbol_read_11, _zz_banks_28_memsymbol_read_10, _zz_banks_28_memsymbol_read_9, _zz_banks_28_memsymbol_read_8, _zz_banks_28_memsymbol_read_7, _zz_banks_28_memsymbol_read_6, _zz_banks_28_memsymbol_read_5, _zz_banks_28_memsymbol_read_4, _zz_banks_28_memsymbol_read_3, _zz_banks_28_memsymbol_read_2, _zz_banks_28_memsymbol_read_1, _zz_banks_28_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_28_rdData) begin
      _zz_banks_28_memsymbol_read <= banks_28_mem_symbol0[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_1 <= banks_28_mem_symbol1[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_2 <= banks_28_mem_symbol2[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_3 <= banks_28_mem_symbol3[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_4 <= banks_28_mem_symbol4[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_5 <= banks_28_mem_symbol5[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_6 <= banks_28_mem_symbol6[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_7 <= banks_28_mem_symbol7[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_8 <= banks_28_mem_symbol8[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_9 <= banks_28_mem_symbol9[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_10 <= banks_28_mem_symbol10[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_11 <= banks_28_mem_symbol11[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_12 <= banks_28_mem_symbol12[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_13 <= banks_28_mem_symbol13[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_14 <= banks_28_mem_symbol14[banks_28_sramAddr];
      _zz_banks_28_memsymbol_read_15 <= banks_28_mem_symbol15[banks_28_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_28_sramWrMask[0] && _zz_8) begin
      banks_28_mem_symbol0[banks_28_sramAddr] <= banks_28_sramWrData[7 : 0];
    end
    if(banks_28_sramWrMask[1] && _zz_8) begin
      banks_28_mem_symbol1[banks_28_sramAddr] <= banks_28_sramWrData[15 : 8];
    end
    if(banks_28_sramWrMask[2] && _zz_8) begin
      banks_28_mem_symbol2[banks_28_sramAddr] <= banks_28_sramWrData[23 : 16];
    end
    if(banks_28_sramWrMask[3] && _zz_8) begin
      banks_28_mem_symbol3[banks_28_sramAddr] <= banks_28_sramWrData[31 : 24];
    end
    if(banks_28_sramWrMask[4] && _zz_8) begin
      banks_28_mem_symbol4[banks_28_sramAddr] <= banks_28_sramWrData[39 : 32];
    end
    if(banks_28_sramWrMask[5] && _zz_8) begin
      banks_28_mem_symbol5[banks_28_sramAddr] <= banks_28_sramWrData[47 : 40];
    end
    if(banks_28_sramWrMask[6] && _zz_8) begin
      banks_28_mem_symbol6[banks_28_sramAddr] <= banks_28_sramWrData[55 : 48];
    end
    if(banks_28_sramWrMask[7] && _zz_8) begin
      banks_28_mem_symbol7[banks_28_sramAddr] <= banks_28_sramWrData[63 : 56];
    end
    if(banks_28_sramWrMask[8] && _zz_8) begin
      banks_28_mem_symbol8[banks_28_sramAddr] <= banks_28_sramWrData[71 : 64];
    end
    if(banks_28_sramWrMask[9] && _zz_8) begin
      banks_28_mem_symbol9[banks_28_sramAddr] <= banks_28_sramWrData[79 : 72];
    end
    if(banks_28_sramWrMask[10] && _zz_8) begin
      banks_28_mem_symbol10[banks_28_sramAddr] <= banks_28_sramWrData[87 : 80];
    end
    if(banks_28_sramWrMask[11] && _zz_8) begin
      banks_28_mem_symbol11[banks_28_sramAddr] <= banks_28_sramWrData[95 : 88];
    end
    if(banks_28_sramWrMask[12] && _zz_8) begin
      banks_28_mem_symbol12[banks_28_sramAddr] <= banks_28_sramWrData[103 : 96];
    end
    if(banks_28_sramWrMask[13] && _zz_8) begin
      banks_28_mem_symbol13[banks_28_sramAddr] <= banks_28_sramWrData[111 : 104];
    end
    if(banks_28_sramWrMask[14] && _zz_8) begin
      banks_28_mem_symbol14[banks_28_sramAddr] <= banks_28_sramWrData[119 : 112];
    end
    if(banks_28_sramWrMask[15] && _zz_8) begin
      banks_28_mem_symbol15[banks_28_sramAddr] <= banks_28_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_7) begin
      banks_28_mem_symbol0[banks_28_sramAddr] <= banks_28_sramWrData[7 : 0];
    end
    if(_zz_7) begin
      banks_28_mem_symbol1[banks_28_sramAddr] <= banks_28_sramWrData[15 : 8];
    end
    if(_zz_7) begin
      banks_28_mem_symbol2[banks_28_sramAddr] <= banks_28_sramWrData[23 : 16];
    end
    if(_zz_7) begin
      banks_28_mem_symbol3[banks_28_sramAddr] <= banks_28_sramWrData[31 : 24];
    end
    if(_zz_7) begin
      banks_28_mem_symbol4[banks_28_sramAddr] <= banks_28_sramWrData[39 : 32];
    end
    if(_zz_7) begin
      banks_28_mem_symbol5[banks_28_sramAddr] <= banks_28_sramWrData[47 : 40];
    end
    if(_zz_7) begin
      banks_28_mem_symbol6[banks_28_sramAddr] <= banks_28_sramWrData[55 : 48];
    end
    if(_zz_7) begin
      banks_28_mem_symbol7[banks_28_sramAddr] <= banks_28_sramWrData[63 : 56];
    end
    if(_zz_7) begin
      banks_28_mem_symbol8[banks_28_sramAddr] <= banks_28_sramWrData[71 : 64];
    end
    if(_zz_7) begin
      banks_28_mem_symbol9[banks_28_sramAddr] <= banks_28_sramWrData[79 : 72];
    end
    if(_zz_7) begin
      banks_28_mem_symbol10[banks_28_sramAddr] <= banks_28_sramWrData[87 : 80];
    end
    if(_zz_7) begin
      banks_28_mem_symbol11[banks_28_sramAddr] <= banks_28_sramWrData[95 : 88];
    end
    if(_zz_7) begin
      banks_28_mem_symbol12[banks_28_sramAddr] <= banks_28_sramWrData[103 : 96];
    end
    if(_zz_7) begin
      banks_28_mem_symbol13[banks_28_sramAddr] <= banks_28_sramWrData[111 : 104];
    end
    if(_zz_7) begin
      banks_28_mem_symbol14[banks_28_sramAddr] <= banks_28_sramWrData[119 : 112];
    end
    if(_zz_7) begin
      banks_28_mem_symbol15[banks_28_sramAddr] <= banks_28_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_29_mem_spinal_port0 = {_zz_banks_29_memsymbol_read_15, _zz_banks_29_memsymbol_read_14, _zz_banks_29_memsymbol_read_13, _zz_banks_29_memsymbol_read_12, _zz_banks_29_memsymbol_read_11, _zz_banks_29_memsymbol_read_10, _zz_banks_29_memsymbol_read_9, _zz_banks_29_memsymbol_read_8, _zz_banks_29_memsymbol_read_7, _zz_banks_29_memsymbol_read_6, _zz_banks_29_memsymbol_read_5, _zz_banks_29_memsymbol_read_4, _zz_banks_29_memsymbol_read_3, _zz_banks_29_memsymbol_read_2, _zz_banks_29_memsymbol_read_1, _zz_banks_29_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_29_rdData) begin
      _zz_banks_29_memsymbol_read <= banks_29_mem_symbol0[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_1 <= banks_29_mem_symbol1[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_2 <= banks_29_mem_symbol2[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_3 <= banks_29_mem_symbol3[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_4 <= banks_29_mem_symbol4[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_5 <= banks_29_mem_symbol5[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_6 <= banks_29_mem_symbol6[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_7 <= banks_29_mem_symbol7[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_8 <= banks_29_mem_symbol8[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_9 <= banks_29_mem_symbol9[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_10 <= banks_29_mem_symbol10[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_11 <= banks_29_mem_symbol11[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_12 <= banks_29_mem_symbol12[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_13 <= banks_29_mem_symbol13[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_14 <= banks_29_mem_symbol14[banks_29_sramAddr];
      _zz_banks_29_memsymbol_read_15 <= banks_29_mem_symbol15[banks_29_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_29_sramWrMask[0] && _zz_6) begin
      banks_29_mem_symbol0[banks_29_sramAddr] <= banks_29_sramWrData[7 : 0];
    end
    if(banks_29_sramWrMask[1] && _zz_6) begin
      banks_29_mem_symbol1[banks_29_sramAddr] <= banks_29_sramWrData[15 : 8];
    end
    if(banks_29_sramWrMask[2] && _zz_6) begin
      banks_29_mem_symbol2[banks_29_sramAddr] <= banks_29_sramWrData[23 : 16];
    end
    if(banks_29_sramWrMask[3] && _zz_6) begin
      banks_29_mem_symbol3[banks_29_sramAddr] <= banks_29_sramWrData[31 : 24];
    end
    if(banks_29_sramWrMask[4] && _zz_6) begin
      banks_29_mem_symbol4[banks_29_sramAddr] <= banks_29_sramWrData[39 : 32];
    end
    if(banks_29_sramWrMask[5] && _zz_6) begin
      banks_29_mem_symbol5[banks_29_sramAddr] <= banks_29_sramWrData[47 : 40];
    end
    if(banks_29_sramWrMask[6] && _zz_6) begin
      banks_29_mem_symbol6[banks_29_sramAddr] <= banks_29_sramWrData[55 : 48];
    end
    if(banks_29_sramWrMask[7] && _zz_6) begin
      banks_29_mem_symbol7[banks_29_sramAddr] <= banks_29_sramWrData[63 : 56];
    end
    if(banks_29_sramWrMask[8] && _zz_6) begin
      banks_29_mem_symbol8[banks_29_sramAddr] <= banks_29_sramWrData[71 : 64];
    end
    if(banks_29_sramWrMask[9] && _zz_6) begin
      banks_29_mem_symbol9[banks_29_sramAddr] <= banks_29_sramWrData[79 : 72];
    end
    if(banks_29_sramWrMask[10] && _zz_6) begin
      banks_29_mem_symbol10[banks_29_sramAddr] <= banks_29_sramWrData[87 : 80];
    end
    if(banks_29_sramWrMask[11] && _zz_6) begin
      banks_29_mem_symbol11[banks_29_sramAddr] <= banks_29_sramWrData[95 : 88];
    end
    if(banks_29_sramWrMask[12] && _zz_6) begin
      banks_29_mem_symbol12[banks_29_sramAddr] <= banks_29_sramWrData[103 : 96];
    end
    if(banks_29_sramWrMask[13] && _zz_6) begin
      banks_29_mem_symbol13[banks_29_sramAddr] <= banks_29_sramWrData[111 : 104];
    end
    if(banks_29_sramWrMask[14] && _zz_6) begin
      banks_29_mem_symbol14[banks_29_sramAddr] <= banks_29_sramWrData[119 : 112];
    end
    if(banks_29_sramWrMask[15] && _zz_6) begin
      banks_29_mem_symbol15[banks_29_sramAddr] <= banks_29_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_5) begin
      banks_29_mem_symbol0[banks_29_sramAddr] <= banks_29_sramWrData[7 : 0];
    end
    if(_zz_5) begin
      banks_29_mem_symbol1[banks_29_sramAddr] <= banks_29_sramWrData[15 : 8];
    end
    if(_zz_5) begin
      banks_29_mem_symbol2[banks_29_sramAddr] <= banks_29_sramWrData[23 : 16];
    end
    if(_zz_5) begin
      banks_29_mem_symbol3[banks_29_sramAddr] <= banks_29_sramWrData[31 : 24];
    end
    if(_zz_5) begin
      banks_29_mem_symbol4[banks_29_sramAddr] <= banks_29_sramWrData[39 : 32];
    end
    if(_zz_5) begin
      banks_29_mem_symbol5[banks_29_sramAddr] <= banks_29_sramWrData[47 : 40];
    end
    if(_zz_5) begin
      banks_29_mem_symbol6[banks_29_sramAddr] <= banks_29_sramWrData[55 : 48];
    end
    if(_zz_5) begin
      banks_29_mem_symbol7[banks_29_sramAddr] <= banks_29_sramWrData[63 : 56];
    end
    if(_zz_5) begin
      banks_29_mem_symbol8[banks_29_sramAddr] <= banks_29_sramWrData[71 : 64];
    end
    if(_zz_5) begin
      banks_29_mem_symbol9[banks_29_sramAddr] <= banks_29_sramWrData[79 : 72];
    end
    if(_zz_5) begin
      banks_29_mem_symbol10[banks_29_sramAddr] <= banks_29_sramWrData[87 : 80];
    end
    if(_zz_5) begin
      banks_29_mem_symbol11[banks_29_sramAddr] <= banks_29_sramWrData[95 : 88];
    end
    if(_zz_5) begin
      banks_29_mem_symbol12[banks_29_sramAddr] <= banks_29_sramWrData[103 : 96];
    end
    if(_zz_5) begin
      banks_29_mem_symbol13[banks_29_sramAddr] <= banks_29_sramWrData[111 : 104];
    end
    if(_zz_5) begin
      banks_29_mem_symbol14[banks_29_sramAddr] <= banks_29_sramWrData[119 : 112];
    end
    if(_zz_5) begin
      banks_29_mem_symbol15[banks_29_sramAddr] <= banks_29_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_30_mem_spinal_port0 = {_zz_banks_30_memsymbol_read_15, _zz_banks_30_memsymbol_read_14, _zz_banks_30_memsymbol_read_13, _zz_banks_30_memsymbol_read_12, _zz_banks_30_memsymbol_read_11, _zz_banks_30_memsymbol_read_10, _zz_banks_30_memsymbol_read_9, _zz_banks_30_memsymbol_read_8, _zz_banks_30_memsymbol_read_7, _zz_banks_30_memsymbol_read_6, _zz_banks_30_memsymbol_read_5, _zz_banks_30_memsymbol_read_4, _zz_banks_30_memsymbol_read_3, _zz_banks_30_memsymbol_read_2, _zz_banks_30_memsymbol_read_1, _zz_banks_30_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_30_rdData) begin
      _zz_banks_30_memsymbol_read <= banks_30_mem_symbol0[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_1 <= banks_30_mem_symbol1[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_2 <= banks_30_mem_symbol2[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_3 <= banks_30_mem_symbol3[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_4 <= banks_30_mem_symbol4[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_5 <= banks_30_mem_symbol5[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_6 <= banks_30_mem_symbol6[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_7 <= banks_30_mem_symbol7[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_8 <= banks_30_mem_symbol8[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_9 <= banks_30_mem_symbol9[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_10 <= banks_30_mem_symbol10[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_11 <= banks_30_mem_symbol11[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_12 <= banks_30_mem_symbol12[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_13 <= banks_30_mem_symbol13[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_14 <= banks_30_mem_symbol14[banks_30_sramAddr];
      _zz_banks_30_memsymbol_read_15 <= banks_30_mem_symbol15[banks_30_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_30_sramWrMask[0] && _zz_4) begin
      banks_30_mem_symbol0[banks_30_sramAddr] <= banks_30_sramWrData[7 : 0];
    end
    if(banks_30_sramWrMask[1] && _zz_4) begin
      banks_30_mem_symbol1[banks_30_sramAddr] <= banks_30_sramWrData[15 : 8];
    end
    if(banks_30_sramWrMask[2] && _zz_4) begin
      banks_30_mem_symbol2[banks_30_sramAddr] <= banks_30_sramWrData[23 : 16];
    end
    if(banks_30_sramWrMask[3] && _zz_4) begin
      banks_30_mem_symbol3[banks_30_sramAddr] <= banks_30_sramWrData[31 : 24];
    end
    if(banks_30_sramWrMask[4] && _zz_4) begin
      banks_30_mem_symbol4[banks_30_sramAddr] <= banks_30_sramWrData[39 : 32];
    end
    if(banks_30_sramWrMask[5] && _zz_4) begin
      banks_30_mem_symbol5[banks_30_sramAddr] <= banks_30_sramWrData[47 : 40];
    end
    if(banks_30_sramWrMask[6] && _zz_4) begin
      banks_30_mem_symbol6[banks_30_sramAddr] <= banks_30_sramWrData[55 : 48];
    end
    if(banks_30_sramWrMask[7] && _zz_4) begin
      banks_30_mem_symbol7[banks_30_sramAddr] <= banks_30_sramWrData[63 : 56];
    end
    if(banks_30_sramWrMask[8] && _zz_4) begin
      banks_30_mem_symbol8[banks_30_sramAddr] <= banks_30_sramWrData[71 : 64];
    end
    if(banks_30_sramWrMask[9] && _zz_4) begin
      banks_30_mem_symbol9[banks_30_sramAddr] <= banks_30_sramWrData[79 : 72];
    end
    if(banks_30_sramWrMask[10] && _zz_4) begin
      banks_30_mem_symbol10[banks_30_sramAddr] <= banks_30_sramWrData[87 : 80];
    end
    if(banks_30_sramWrMask[11] && _zz_4) begin
      banks_30_mem_symbol11[banks_30_sramAddr] <= banks_30_sramWrData[95 : 88];
    end
    if(banks_30_sramWrMask[12] && _zz_4) begin
      banks_30_mem_symbol12[banks_30_sramAddr] <= banks_30_sramWrData[103 : 96];
    end
    if(banks_30_sramWrMask[13] && _zz_4) begin
      banks_30_mem_symbol13[banks_30_sramAddr] <= banks_30_sramWrData[111 : 104];
    end
    if(banks_30_sramWrMask[14] && _zz_4) begin
      banks_30_mem_symbol14[banks_30_sramAddr] <= banks_30_sramWrData[119 : 112];
    end
    if(banks_30_sramWrMask[15] && _zz_4) begin
      banks_30_mem_symbol15[banks_30_sramAddr] <= banks_30_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_3) begin
      banks_30_mem_symbol0[banks_30_sramAddr] <= banks_30_sramWrData[7 : 0];
    end
    if(_zz_3) begin
      banks_30_mem_symbol1[banks_30_sramAddr] <= banks_30_sramWrData[15 : 8];
    end
    if(_zz_3) begin
      banks_30_mem_symbol2[banks_30_sramAddr] <= banks_30_sramWrData[23 : 16];
    end
    if(_zz_3) begin
      banks_30_mem_symbol3[banks_30_sramAddr] <= banks_30_sramWrData[31 : 24];
    end
    if(_zz_3) begin
      banks_30_mem_symbol4[banks_30_sramAddr] <= banks_30_sramWrData[39 : 32];
    end
    if(_zz_3) begin
      banks_30_mem_symbol5[banks_30_sramAddr] <= banks_30_sramWrData[47 : 40];
    end
    if(_zz_3) begin
      banks_30_mem_symbol6[banks_30_sramAddr] <= banks_30_sramWrData[55 : 48];
    end
    if(_zz_3) begin
      banks_30_mem_symbol7[banks_30_sramAddr] <= banks_30_sramWrData[63 : 56];
    end
    if(_zz_3) begin
      banks_30_mem_symbol8[banks_30_sramAddr] <= banks_30_sramWrData[71 : 64];
    end
    if(_zz_3) begin
      banks_30_mem_symbol9[banks_30_sramAddr] <= banks_30_sramWrData[79 : 72];
    end
    if(_zz_3) begin
      banks_30_mem_symbol10[banks_30_sramAddr] <= banks_30_sramWrData[87 : 80];
    end
    if(_zz_3) begin
      banks_30_mem_symbol11[banks_30_sramAddr] <= banks_30_sramWrData[95 : 88];
    end
    if(_zz_3) begin
      banks_30_mem_symbol12[banks_30_sramAddr] <= banks_30_sramWrData[103 : 96];
    end
    if(_zz_3) begin
      banks_30_mem_symbol13[banks_30_sramAddr] <= banks_30_sramWrData[111 : 104];
    end
    if(_zz_3) begin
      banks_30_mem_symbol14[banks_30_sramAddr] <= banks_30_sramWrData[119 : 112];
    end
    if(_zz_3) begin
      banks_30_mem_symbol15[banks_30_sramAddr] <= banks_30_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    banks_31_mem_spinal_port0 = {_zz_banks_31_memsymbol_read_15, _zz_banks_31_memsymbol_read_14, _zz_banks_31_memsymbol_read_13, _zz_banks_31_memsymbol_read_12, _zz_banks_31_memsymbol_read_11, _zz_banks_31_memsymbol_read_10, _zz_banks_31_memsymbol_read_9, _zz_banks_31_memsymbol_read_8, _zz_banks_31_memsymbol_read_7, _zz_banks_31_memsymbol_read_6, _zz_banks_31_memsymbol_read_5, _zz_banks_31_memsymbol_read_4, _zz_banks_31_memsymbol_read_3, _zz_banks_31_memsymbol_read_2, _zz_banks_31_memsymbol_read_1, _zz_banks_31_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_31_rdData) begin
      _zz_banks_31_memsymbol_read <= banks_31_mem_symbol0[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_1 <= banks_31_mem_symbol1[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_2 <= banks_31_mem_symbol2[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_3 <= banks_31_mem_symbol3[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_4 <= banks_31_mem_symbol4[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_5 <= banks_31_mem_symbol5[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_6 <= banks_31_mem_symbol6[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_7 <= banks_31_mem_symbol7[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_8 <= banks_31_mem_symbol8[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_9 <= banks_31_mem_symbol9[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_10 <= banks_31_mem_symbol10[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_11 <= banks_31_mem_symbol11[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_12 <= banks_31_mem_symbol12[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_13 <= banks_31_mem_symbol13[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_14 <= banks_31_mem_symbol14[banks_31_sramAddr];
      _zz_banks_31_memsymbol_read_15 <= banks_31_mem_symbol15[banks_31_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_31_sramWrMask[0] && _zz_2) begin
      banks_31_mem_symbol0[banks_31_sramAddr] <= banks_31_sramWrData[7 : 0];
    end
    if(banks_31_sramWrMask[1] && _zz_2) begin
      banks_31_mem_symbol1[banks_31_sramAddr] <= banks_31_sramWrData[15 : 8];
    end
    if(banks_31_sramWrMask[2] && _zz_2) begin
      banks_31_mem_symbol2[banks_31_sramAddr] <= banks_31_sramWrData[23 : 16];
    end
    if(banks_31_sramWrMask[3] && _zz_2) begin
      banks_31_mem_symbol3[banks_31_sramAddr] <= banks_31_sramWrData[31 : 24];
    end
    if(banks_31_sramWrMask[4] && _zz_2) begin
      banks_31_mem_symbol4[banks_31_sramAddr] <= banks_31_sramWrData[39 : 32];
    end
    if(banks_31_sramWrMask[5] && _zz_2) begin
      banks_31_mem_symbol5[banks_31_sramAddr] <= banks_31_sramWrData[47 : 40];
    end
    if(banks_31_sramWrMask[6] && _zz_2) begin
      banks_31_mem_symbol6[banks_31_sramAddr] <= banks_31_sramWrData[55 : 48];
    end
    if(banks_31_sramWrMask[7] && _zz_2) begin
      banks_31_mem_symbol7[banks_31_sramAddr] <= banks_31_sramWrData[63 : 56];
    end
    if(banks_31_sramWrMask[8] && _zz_2) begin
      banks_31_mem_symbol8[banks_31_sramAddr] <= banks_31_sramWrData[71 : 64];
    end
    if(banks_31_sramWrMask[9] && _zz_2) begin
      banks_31_mem_symbol9[banks_31_sramAddr] <= banks_31_sramWrData[79 : 72];
    end
    if(banks_31_sramWrMask[10] && _zz_2) begin
      banks_31_mem_symbol10[banks_31_sramAddr] <= banks_31_sramWrData[87 : 80];
    end
    if(banks_31_sramWrMask[11] && _zz_2) begin
      banks_31_mem_symbol11[banks_31_sramAddr] <= banks_31_sramWrData[95 : 88];
    end
    if(banks_31_sramWrMask[12] && _zz_2) begin
      banks_31_mem_symbol12[banks_31_sramAddr] <= banks_31_sramWrData[103 : 96];
    end
    if(banks_31_sramWrMask[13] && _zz_2) begin
      banks_31_mem_symbol13[banks_31_sramAddr] <= banks_31_sramWrData[111 : 104];
    end
    if(banks_31_sramWrMask[14] && _zz_2) begin
      banks_31_mem_symbol14[banks_31_sramAddr] <= banks_31_sramWrData[119 : 112];
    end
    if(banks_31_sramWrMask[15] && _zz_2) begin
      banks_31_mem_symbol15[banks_31_sramAddr] <= banks_31_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_1) begin
      banks_31_mem_symbol0[banks_31_sramAddr] <= banks_31_sramWrData[7 : 0];
    end
    if(_zz_1) begin
      banks_31_mem_symbol1[banks_31_sramAddr] <= banks_31_sramWrData[15 : 8];
    end
    if(_zz_1) begin
      banks_31_mem_symbol2[banks_31_sramAddr] <= banks_31_sramWrData[23 : 16];
    end
    if(_zz_1) begin
      banks_31_mem_symbol3[banks_31_sramAddr] <= banks_31_sramWrData[31 : 24];
    end
    if(_zz_1) begin
      banks_31_mem_symbol4[banks_31_sramAddr] <= banks_31_sramWrData[39 : 32];
    end
    if(_zz_1) begin
      banks_31_mem_symbol5[banks_31_sramAddr] <= banks_31_sramWrData[47 : 40];
    end
    if(_zz_1) begin
      banks_31_mem_symbol6[banks_31_sramAddr] <= banks_31_sramWrData[55 : 48];
    end
    if(_zz_1) begin
      banks_31_mem_symbol7[banks_31_sramAddr] <= banks_31_sramWrData[63 : 56];
    end
    if(_zz_1) begin
      banks_31_mem_symbol8[banks_31_sramAddr] <= banks_31_sramWrData[71 : 64];
    end
    if(_zz_1) begin
      banks_31_mem_symbol9[banks_31_sramAddr] <= banks_31_sramWrData[79 : 72];
    end
    if(_zz_1) begin
      banks_31_mem_symbol10[banks_31_sramAddr] <= banks_31_sramWrData[87 : 80];
    end
    if(_zz_1) begin
      banks_31_mem_symbol11[banks_31_sramAddr] <= banks_31_sramWrData[95 : 88];
    end
    if(_zz_1) begin
      banks_31_mem_symbol12[banks_31_sramAddr] <= banks_31_sramWrData[103 : 96];
    end
    if(_zz_1) begin
      banks_31_mem_symbol13[banks_31_sramAddr] <= banks_31_sramWrData[111 : 104];
    end
    if(_zz_1) begin
      banks_31_mem_symbol14[banks_31_sramAddr] <= banks_31_sramWrData[119 : 112];
    end
    if(_zz_1) begin
      banks_31_mem_symbol15[banks_31_sramAddr] <= banks_31_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(banks_31_sramWrEn) begin
      if(!banks_31_sramUseMask) begin
        _zz_1 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_2 = 1'b0;
    if(banks_31_sramWrEn) begin
      if(banks_31_sramUseMask) begin
        _zz_2 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_3 = 1'b0;
    if(banks_30_sramWrEn) begin
      if(!banks_30_sramUseMask) begin
        _zz_3 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_4 = 1'b0;
    if(banks_30_sramWrEn) begin
      if(banks_30_sramUseMask) begin
        _zz_4 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_5 = 1'b0;
    if(banks_29_sramWrEn) begin
      if(!banks_29_sramUseMask) begin
        _zz_5 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_6 = 1'b0;
    if(banks_29_sramWrEn) begin
      if(banks_29_sramUseMask) begin
        _zz_6 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_7 = 1'b0;
    if(banks_28_sramWrEn) begin
      if(!banks_28_sramUseMask) begin
        _zz_7 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_8 = 1'b0;
    if(banks_28_sramWrEn) begin
      if(banks_28_sramUseMask) begin
        _zz_8 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_9 = 1'b0;
    if(banks_27_sramWrEn) begin
      if(!banks_27_sramUseMask) begin
        _zz_9 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_10 = 1'b0;
    if(banks_27_sramWrEn) begin
      if(banks_27_sramUseMask) begin
        _zz_10 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_11 = 1'b0;
    if(banks_26_sramWrEn) begin
      if(!banks_26_sramUseMask) begin
        _zz_11 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_12 = 1'b0;
    if(banks_26_sramWrEn) begin
      if(banks_26_sramUseMask) begin
        _zz_12 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_13 = 1'b0;
    if(banks_25_sramWrEn) begin
      if(!banks_25_sramUseMask) begin
        _zz_13 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_14 = 1'b0;
    if(banks_25_sramWrEn) begin
      if(banks_25_sramUseMask) begin
        _zz_14 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_15 = 1'b0;
    if(banks_24_sramWrEn) begin
      if(!banks_24_sramUseMask) begin
        _zz_15 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_16 = 1'b0;
    if(banks_24_sramWrEn) begin
      if(banks_24_sramUseMask) begin
        _zz_16 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_17 = 1'b0;
    if(banks_23_sramWrEn) begin
      if(!banks_23_sramUseMask) begin
        _zz_17 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_18 = 1'b0;
    if(banks_23_sramWrEn) begin
      if(banks_23_sramUseMask) begin
        _zz_18 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_19 = 1'b0;
    if(banks_22_sramWrEn) begin
      if(!banks_22_sramUseMask) begin
        _zz_19 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_20 = 1'b0;
    if(banks_22_sramWrEn) begin
      if(banks_22_sramUseMask) begin
        _zz_20 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_21 = 1'b0;
    if(banks_21_sramWrEn) begin
      if(!banks_21_sramUseMask) begin
        _zz_21 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_22 = 1'b0;
    if(banks_21_sramWrEn) begin
      if(banks_21_sramUseMask) begin
        _zz_22 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_23 = 1'b0;
    if(banks_20_sramWrEn) begin
      if(!banks_20_sramUseMask) begin
        _zz_23 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_24 = 1'b0;
    if(banks_20_sramWrEn) begin
      if(banks_20_sramUseMask) begin
        _zz_24 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_25 = 1'b0;
    if(banks_19_sramWrEn) begin
      if(!banks_19_sramUseMask) begin
        _zz_25 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_26 = 1'b0;
    if(banks_19_sramWrEn) begin
      if(banks_19_sramUseMask) begin
        _zz_26 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_27 = 1'b0;
    if(banks_18_sramWrEn) begin
      if(!banks_18_sramUseMask) begin
        _zz_27 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_28 = 1'b0;
    if(banks_18_sramWrEn) begin
      if(banks_18_sramUseMask) begin
        _zz_28 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_29 = 1'b0;
    if(banks_17_sramWrEn) begin
      if(!banks_17_sramUseMask) begin
        _zz_29 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_30 = 1'b0;
    if(banks_17_sramWrEn) begin
      if(banks_17_sramUseMask) begin
        _zz_30 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_31 = 1'b0;
    if(banks_16_sramWrEn) begin
      if(!banks_16_sramUseMask) begin
        _zz_31 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_32 = 1'b0;
    if(banks_16_sramWrEn) begin
      if(banks_16_sramUseMask) begin
        _zz_32 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_33 = 1'b0;
    if(banks_15_sramWrEn) begin
      if(!banks_15_sramUseMask) begin
        _zz_33 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_34 = 1'b0;
    if(banks_15_sramWrEn) begin
      if(banks_15_sramUseMask) begin
        _zz_34 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_35 = 1'b0;
    if(banks_14_sramWrEn) begin
      if(!banks_14_sramUseMask) begin
        _zz_35 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_36 = 1'b0;
    if(banks_14_sramWrEn) begin
      if(banks_14_sramUseMask) begin
        _zz_36 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_37 = 1'b0;
    if(banks_13_sramWrEn) begin
      if(!banks_13_sramUseMask) begin
        _zz_37 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_38 = 1'b0;
    if(banks_13_sramWrEn) begin
      if(banks_13_sramUseMask) begin
        _zz_38 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_39 = 1'b0;
    if(banks_12_sramWrEn) begin
      if(!banks_12_sramUseMask) begin
        _zz_39 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_40 = 1'b0;
    if(banks_12_sramWrEn) begin
      if(banks_12_sramUseMask) begin
        _zz_40 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_41 = 1'b0;
    if(banks_11_sramWrEn) begin
      if(!banks_11_sramUseMask) begin
        _zz_41 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_42 = 1'b0;
    if(banks_11_sramWrEn) begin
      if(banks_11_sramUseMask) begin
        _zz_42 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_43 = 1'b0;
    if(banks_10_sramWrEn) begin
      if(!banks_10_sramUseMask) begin
        _zz_43 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_44 = 1'b0;
    if(banks_10_sramWrEn) begin
      if(banks_10_sramUseMask) begin
        _zz_44 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_45 = 1'b0;
    if(banks_9_sramWrEn) begin
      if(!banks_9_sramUseMask) begin
        _zz_45 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_46 = 1'b0;
    if(banks_9_sramWrEn) begin
      if(banks_9_sramUseMask) begin
        _zz_46 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_47 = 1'b0;
    if(banks_8_sramWrEn) begin
      if(!banks_8_sramUseMask) begin
        _zz_47 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_48 = 1'b0;
    if(banks_8_sramWrEn) begin
      if(banks_8_sramUseMask) begin
        _zz_48 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_49 = 1'b0;
    if(banks_7_sramWrEn) begin
      if(!banks_7_sramUseMask) begin
        _zz_49 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_50 = 1'b0;
    if(banks_7_sramWrEn) begin
      if(banks_7_sramUseMask) begin
        _zz_50 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_51 = 1'b0;
    if(banks_6_sramWrEn) begin
      if(!banks_6_sramUseMask) begin
        _zz_51 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_52 = 1'b0;
    if(banks_6_sramWrEn) begin
      if(banks_6_sramUseMask) begin
        _zz_52 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_53 = 1'b0;
    if(banks_5_sramWrEn) begin
      if(!banks_5_sramUseMask) begin
        _zz_53 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_54 = 1'b0;
    if(banks_5_sramWrEn) begin
      if(banks_5_sramUseMask) begin
        _zz_54 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_55 = 1'b0;
    if(banks_4_sramWrEn) begin
      if(!banks_4_sramUseMask) begin
        _zz_55 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_56 = 1'b0;
    if(banks_4_sramWrEn) begin
      if(banks_4_sramUseMask) begin
        _zz_56 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_57 = 1'b0;
    if(banks_3_sramWrEn) begin
      if(!banks_3_sramUseMask) begin
        _zz_57 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_58 = 1'b0;
    if(banks_3_sramWrEn) begin
      if(banks_3_sramUseMask) begin
        _zz_58 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_59 = 1'b0;
    if(banks_2_sramWrEn) begin
      if(!banks_2_sramUseMask) begin
        _zz_59 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_60 = 1'b0;
    if(banks_2_sramWrEn) begin
      if(banks_2_sramUseMask) begin
        _zz_60 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_61 = 1'b0;
    if(banks_1_sramWrEn) begin
      if(!banks_1_sramUseMask) begin
        _zz_61 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_62 = 1'b0;
    if(banks_1_sramWrEn) begin
      if(banks_1_sramUseMask) begin
        _zz_62 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_63 = 1'b0;
    if(banks_0_sramWrEn) begin
      if(!banks_0_sramUseMask) begin
        _zz_63 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_64 = 1'b0;
    if(banks_0_sramWrEn) begin
      if(banks_0_sramUseMask) begin
        _zz_64 = 1'b1;
      end
    end
  end

  assign banks_0_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h0));
  assign banks_0_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h0));
  assign banks_0_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h0));
  assign banks_0_forceRvGrant = (8'hc8 <= banks_0_rvStarveCtr);
  assign banks_0_plluGrant = ((banks_0_plluHit && (! banks_0_dmaHit)) && (! banks_0_forceRvGrant));
  assign banks_0_rvGrant = (banks_0_rvHit && (((! banks_0_dmaHit) && (! banks_0_plluHit)) || banks_0_forceRvGrant));
  assign when_L2Sram_l106 = (banks_0_rvHit && (! banks_0_rvGrant));
  always @(*) begin
    banks_0_sramAddr = 14'h0;
    if(banks_0_dmaHit) begin
      banks_0_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_0_plluGrant) begin
        banks_0_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_0_rvGrant) begin
          banks_0_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_0_sramWrEn = 1'b0;
    if(banks_0_dmaHit) begin
      if(io_dmaWr) begin
        banks_0_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_0_plluGrant) begin
        if(io_plluWr) begin
          banks_0_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_0_rvGrant) begin
          if(io_rvWr) begin
            banks_0_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_0_sramWrData = 128'h0;
    if(banks_0_dmaHit) begin
      if(io_dmaWr) begin
        banks_0_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_0_plluGrant) begin
        if(io_plluWr) begin
          banks_0_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_0_rvGrant) begin
          if(io_rvWr) begin
            banks_0_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_0_sramWrMask = 16'hffff;
    if(!banks_0_dmaHit) begin
      if(!banks_0_plluGrant) begin
        if(banks_0_rvGrant) begin
          if(io_rvWr) begin
            banks_0_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_0_sramUseMask = 1'b0;
    if(!banks_0_dmaHit) begin
      if(!banks_0_plluGrant) begin
        if(banks_0_rvGrant) begin
          if(io_rvWr) begin
            banks_0_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_0_rdData = banks_0_mem_spinal_port0;
  assign banks_1_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h01));
  assign banks_1_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h01));
  assign banks_1_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h01));
  assign banks_1_forceRvGrant = (8'hc8 <= banks_1_rvStarveCtr);
  assign banks_1_plluGrant = ((banks_1_plluHit && (! banks_1_dmaHit)) && (! banks_1_forceRvGrant));
  assign banks_1_rvGrant = (banks_1_rvHit && (((! banks_1_dmaHit) && (! banks_1_plluHit)) || banks_1_forceRvGrant));
  assign when_L2Sram_l106_1 = (banks_1_rvHit && (! banks_1_rvGrant));
  always @(*) begin
    banks_1_sramAddr = 14'h0;
    if(banks_1_dmaHit) begin
      banks_1_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_1_plluGrant) begin
        banks_1_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_1_rvGrant) begin
          banks_1_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_1_sramWrEn = 1'b0;
    if(banks_1_dmaHit) begin
      if(io_dmaWr) begin
        banks_1_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_1_plluGrant) begin
        if(io_plluWr) begin
          banks_1_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_1_rvGrant) begin
          if(io_rvWr) begin
            banks_1_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_1_sramWrData = 128'h0;
    if(banks_1_dmaHit) begin
      if(io_dmaWr) begin
        banks_1_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_1_plluGrant) begin
        if(io_plluWr) begin
          banks_1_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_1_rvGrant) begin
          if(io_rvWr) begin
            banks_1_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_1_sramWrMask = 16'hffff;
    if(!banks_1_dmaHit) begin
      if(!banks_1_plluGrant) begin
        if(banks_1_rvGrant) begin
          if(io_rvWr) begin
            banks_1_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_1_sramUseMask = 1'b0;
    if(!banks_1_dmaHit) begin
      if(!banks_1_plluGrant) begin
        if(banks_1_rvGrant) begin
          if(io_rvWr) begin
            banks_1_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_1_rdData = banks_1_mem_spinal_port0;
  assign banks_2_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h02));
  assign banks_2_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h02));
  assign banks_2_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h02));
  assign banks_2_forceRvGrant = (8'hc8 <= banks_2_rvStarveCtr);
  assign banks_2_plluGrant = ((banks_2_plluHit && (! banks_2_dmaHit)) && (! banks_2_forceRvGrant));
  assign banks_2_rvGrant = (banks_2_rvHit && (((! banks_2_dmaHit) && (! banks_2_plluHit)) || banks_2_forceRvGrant));
  assign when_L2Sram_l106_2 = (banks_2_rvHit && (! banks_2_rvGrant));
  always @(*) begin
    banks_2_sramAddr = 14'h0;
    if(banks_2_dmaHit) begin
      banks_2_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_2_plluGrant) begin
        banks_2_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_2_rvGrant) begin
          banks_2_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_2_sramWrEn = 1'b0;
    if(banks_2_dmaHit) begin
      if(io_dmaWr) begin
        banks_2_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_2_plluGrant) begin
        if(io_plluWr) begin
          banks_2_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_2_rvGrant) begin
          if(io_rvWr) begin
            banks_2_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_2_sramWrData = 128'h0;
    if(banks_2_dmaHit) begin
      if(io_dmaWr) begin
        banks_2_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_2_plluGrant) begin
        if(io_plluWr) begin
          banks_2_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_2_rvGrant) begin
          if(io_rvWr) begin
            banks_2_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_2_sramWrMask = 16'hffff;
    if(!banks_2_dmaHit) begin
      if(!banks_2_plluGrant) begin
        if(banks_2_rvGrant) begin
          if(io_rvWr) begin
            banks_2_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_2_sramUseMask = 1'b0;
    if(!banks_2_dmaHit) begin
      if(!banks_2_plluGrant) begin
        if(banks_2_rvGrant) begin
          if(io_rvWr) begin
            banks_2_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_2_rdData = banks_2_mem_spinal_port0;
  assign banks_3_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h03));
  assign banks_3_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h03));
  assign banks_3_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h03));
  assign banks_3_forceRvGrant = (8'hc8 <= banks_3_rvStarveCtr);
  assign banks_3_plluGrant = ((banks_3_plluHit && (! banks_3_dmaHit)) && (! banks_3_forceRvGrant));
  assign banks_3_rvGrant = (banks_3_rvHit && (((! banks_3_dmaHit) && (! banks_3_plluHit)) || banks_3_forceRvGrant));
  assign when_L2Sram_l106_3 = (banks_3_rvHit && (! banks_3_rvGrant));
  always @(*) begin
    banks_3_sramAddr = 14'h0;
    if(banks_3_dmaHit) begin
      banks_3_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_3_plluGrant) begin
        banks_3_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_3_rvGrant) begin
          banks_3_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_3_sramWrEn = 1'b0;
    if(banks_3_dmaHit) begin
      if(io_dmaWr) begin
        banks_3_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_3_plluGrant) begin
        if(io_plluWr) begin
          banks_3_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_3_rvGrant) begin
          if(io_rvWr) begin
            banks_3_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_3_sramWrData = 128'h0;
    if(banks_3_dmaHit) begin
      if(io_dmaWr) begin
        banks_3_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_3_plluGrant) begin
        if(io_plluWr) begin
          banks_3_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_3_rvGrant) begin
          if(io_rvWr) begin
            banks_3_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_3_sramWrMask = 16'hffff;
    if(!banks_3_dmaHit) begin
      if(!banks_3_plluGrant) begin
        if(banks_3_rvGrant) begin
          if(io_rvWr) begin
            banks_3_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_3_sramUseMask = 1'b0;
    if(!banks_3_dmaHit) begin
      if(!banks_3_plluGrant) begin
        if(banks_3_rvGrant) begin
          if(io_rvWr) begin
            banks_3_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_3_rdData = banks_3_mem_spinal_port0;
  assign banks_4_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h04));
  assign banks_4_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h04));
  assign banks_4_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h04));
  assign banks_4_forceRvGrant = (8'hc8 <= banks_4_rvStarveCtr);
  assign banks_4_plluGrant = ((banks_4_plluHit && (! banks_4_dmaHit)) && (! banks_4_forceRvGrant));
  assign banks_4_rvGrant = (banks_4_rvHit && (((! banks_4_dmaHit) && (! banks_4_plluHit)) || banks_4_forceRvGrant));
  assign when_L2Sram_l106_4 = (banks_4_rvHit && (! banks_4_rvGrant));
  always @(*) begin
    banks_4_sramAddr = 14'h0;
    if(banks_4_dmaHit) begin
      banks_4_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_4_plluGrant) begin
        banks_4_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_4_rvGrant) begin
          banks_4_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_4_sramWrEn = 1'b0;
    if(banks_4_dmaHit) begin
      if(io_dmaWr) begin
        banks_4_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_4_plluGrant) begin
        if(io_plluWr) begin
          banks_4_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_4_rvGrant) begin
          if(io_rvWr) begin
            banks_4_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_4_sramWrData = 128'h0;
    if(banks_4_dmaHit) begin
      if(io_dmaWr) begin
        banks_4_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_4_plluGrant) begin
        if(io_plluWr) begin
          banks_4_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_4_rvGrant) begin
          if(io_rvWr) begin
            banks_4_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_4_sramWrMask = 16'hffff;
    if(!banks_4_dmaHit) begin
      if(!banks_4_plluGrant) begin
        if(banks_4_rvGrant) begin
          if(io_rvWr) begin
            banks_4_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_4_sramUseMask = 1'b0;
    if(!banks_4_dmaHit) begin
      if(!banks_4_plluGrant) begin
        if(banks_4_rvGrant) begin
          if(io_rvWr) begin
            banks_4_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_4_rdData = banks_4_mem_spinal_port0;
  assign banks_5_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h05));
  assign banks_5_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h05));
  assign banks_5_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h05));
  assign banks_5_forceRvGrant = (8'hc8 <= banks_5_rvStarveCtr);
  assign banks_5_plluGrant = ((banks_5_plluHit && (! banks_5_dmaHit)) && (! banks_5_forceRvGrant));
  assign banks_5_rvGrant = (banks_5_rvHit && (((! banks_5_dmaHit) && (! banks_5_plluHit)) || banks_5_forceRvGrant));
  assign when_L2Sram_l106_5 = (banks_5_rvHit && (! banks_5_rvGrant));
  always @(*) begin
    banks_5_sramAddr = 14'h0;
    if(banks_5_dmaHit) begin
      banks_5_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_5_plluGrant) begin
        banks_5_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_5_rvGrant) begin
          banks_5_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_5_sramWrEn = 1'b0;
    if(banks_5_dmaHit) begin
      if(io_dmaWr) begin
        banks_5_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_5_plluGrant) begin
        if(io_plluWr) begin
          banks_5_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_5_rvGrant) begin
          if(io_rvWr) begin
            banks_5_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_5_sramWrData = 128'h0;
    if(banks_5_dmaHit) begin
      if(io_dmaWr) begin
        banks_5_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_5_plluGrant) begin
        if(io_plluWr) begin
          banks_5_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_5_rvGrant) begin
          if(io_rvWr) begin
            banks_5_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_5_sramWrMask = 16'hffff;
    if(!banks_5_dmaHit) begin
      if(!banks_5_plluGrant) begin
        if(banks_5_rvGrant) begin
          if(io_rvWr) begin
            banks_5_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_5_sramUseMask = 1'b0;
    if(!banks_5_dmaHit) begin
      if(!banks_5_plluGrant) begin
        if(banks_5_rvGrant) begin
          if(io_rvWr) begin
            banks_5_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_5_rdData = banks_5_mem_spinal_port0;
  assign banks_6_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h06));
  assign banks_6_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h06));
  assign banks_6_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h06));
  assign banks_6_forceRvGrant = (8'hc8 <= banks_6_rvStarveCtr);
  assign banks_6_plluGrant = ((banks_6_plluHit && (! banks_6_dmaHit)) && (! banks_6_forceRvGrant));
  assign banks_6_rvGrant = (banks_6_rvHit && (((! banks_6_dmaHit) && (! banks_6_plluHit)) || banks_6_forceRvGrant));
  assign when_L2Sram_l106_6 = (banks_6_rvHit && (! banks_6_rvGrant));
  always @(*) begin
    banks_6_sramAddr = 14'h0;
    if(banks_6_dmaHit) begin
      banks_6_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_6_plluGrant) begin
        banks_6_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_6_rvGrant) begin
          banks_6_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_6_sramWrEn = 1'b0;
    if(banks_6_dmaHit) begin
      if(io_dmaWr) begin
        banks_6_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_6_plluGrant) begin
        if(io_plluWr) begin
          banks_6_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_6_rvGrant) begin
          if(io_rvWr) begin
            banks_6_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_6_sramWrData = 128'h0;
    if(banks_6_dmaHit) begin
      if(io_dmaWr) begin
        banks_6_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_6_plluGrant) begin
        if(io_plluWr) begin
          banks_6_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_6_rvGrant) begin
          if(io_rvWr) begin
            banks_6_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_6_sramWrMask = 16'hffff;
    if(!banks_6_dmaHit) begin
      if(!banks_6_plluGrant) begin
        if(banks_6_rvGrant) begin
          if(io_rvWr) begin
            banks_6_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_6_sramUseMask = 1'b0;
    if(!banks_6_dmaHit) begin
      if(!banks_6_plluGrant) begin
        if(banks_6_rvGrant) begin
          if(io_rvWr) begin
            banks_6_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_6_rdData = banks_6_mem_spinal_port0;
  assign banks_7_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h07));
  assign banks_7_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h07));
  assign banks_7_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h07));
  assign banks_7_forceRvGrant = (8'hc8 <= banks_7_rvStarveCtr);
  assign banks_7_plluGrant = ((banks_7_plluHit && (! banks_7_dmaHit)) && (! banks_7_forceRvGrant));
  assign banks_7_rvGrant = (banks_7_rvHit && (((! banks_7_dmaHit) && (! banks_7_plluHit)) || banks_7_forceRvGrant));
  assign when_L2Sram_l106_7 = (banks_7_rvHit && (! banks_7_rvGrant));
  always @(*) begin
    banks_7_sramAddr = 14'h0;
    if(banks_7_dmaHit) begin
      banks_7_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_7_plluGrant) begin
        banks_7_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_7_rvGrant) begin
          banks_7_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_7_sramWrEn = 1'b0;
    if(banks_7_dmaHit) begin
      if(io_dmaWr) begin
        banks_7_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_7_plluGrant) begin
        if(io_plluWr) begin
          banks_7_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_7_rvGrant) begin
          if(io_rvWr) begin
            banks_7_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_7_sramWrData = 128'h0;
    if(banks_7_dmaHit) begin
      if(io_dmaWr) begin
        banks_7_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_7_plluGrant) begin
        if(io_plluWr) begin
          banks_7_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_7_rvGrant) begin
          if(io_rvWr) begin
            banks_7_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_7_sramWrMask = 16'hffff;
    if(!banks_7_dmaHit) begin
      if(!banks_7_plluGrant) begin
        if(banks_7_rvGrant) begin
          if(io_rvWr) begin
            banks_7_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_7_sramUseMask = 1'b0;
    if(!banks_7_dmaHit) begin
      if(!banks_7_plluGrant) begin
        if(banks_7_rvGrant) begin
          if(io_rvWr) begin
            banks_7_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_7_rdData = banks_7_mem_spinal_port0;
  assign banks_8_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h08));
  assign banks_8_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h08));
  assign banks_8_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h08));
  assign banks_8_forceRvGrant = (8'hc8 <= banks_8_rvStarveCtr);
  assign banks_8_plluGrant = ((banks_8_plluHit && (! banks_8_dmaHit)) && (! banks_8_forceRvGrant));
  assign banks_8_rvGrant = (banks_8_rvHit && (((! banks_8_dmaHit) && (! banks_8_plluHit)) || banks_8_forceRvGrant));
  assign when_L2Sram_l106_8 = (banks_8_rvHit && (! banks_8_rvGrant));
  always @(*) begin
    banks_8_sramAddr = 14'h0;
    if(banks_8_dmaHit) begin
      banks_8_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_8_plluGrant) begin
        banks_8_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_8_rvGrant) begin
          banks_8_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_8_sramWrEn = 1'b0;
    if(banks_8_dmaHit) begin
      if(io_dmaWr) begin
        banks_8_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_8_plluGrant) begin
        if(io_plluWr) begin
          banks_8_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_8_rvGrant) begin
          if(io_rvWr) begin
            banks_8_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_8_sramWrData = 128'h0;
    if(banks_8_dmaHit) begin
      if(io_dmaWr) begin
        banks_8_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_8_plluGrant) begin
        if(io_plluWr) begin
          banks_8_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_8_rvGrant) begin
          if(io_rvWr) begin
            banks_8_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_8_sramWrMask = 16'hffff;
    if(!banks_8_dmaHit) begin
      if(!banks_8_plluGrant) begin
        if(banks_8_rvGrant) begin
          if(io_rvWr) begin
            banks_8_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_8_sramUseMask = 1'b0;
    if(!banks_8_dmaHit) begin
      if(!banks_8_plluGrant) begin
        if(banks_8_rvGrant) begin
          if(io_rvWr) begin
            banks_8_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_8_rdData = banks_8_mem_spinal_port0;
  assign banks_9_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h09));
  assign banks_9_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h09));
  assign banks_9_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h09));
  assign banks_9_forceRvGrant = (8'hc8 <= banks_9_rvStarveCtr);
  assign banks_9_plluGrant = ((banks_9_plluHit && (! banks_9_dmaHit)) && (! banks_9_forceRvGrant));
  assign banks_9_rvGrant = (banks_9_rvHit && (((! banks_9_dmaHit) && (! banks_9_plluHit)) || banks_9_forceRvGrant));
  assign when_L2Sram_l106_9 = (banks_9_rvHit && (! banks_9_rvGrant));
  always @(*) begin
    banks_9_sramAddr = 14'h0;
    if(banks_9_dmaHit) begin
      banks_9_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_9_plluGrant) begin
        banks_9_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_9_rvGrant) begin
          banks_9_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_9_sramWrEn = 1'b0;
    if(banks_9_dmaHit) begin
      if(io_dmaWr) begin
        banks_9_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_9_plluGrant) begin
        if(io_plluWr) begin
          banks_9_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_9_rvGrant) begin
          if(io_rvWr) begin
            banks_9_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_9_sramWrData = 128'h0;
    if(banks_9_dmaHit) begin
      if(io_dmaWr) begin
        banks_9_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_9_plluGrant) begin
        if(io_plluWr) begin
          banks_9_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_9_rvGrant) begin
          if(io_rvWr) begin
            banks_9_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_9_sramWrMask = 16'hffff;
    if(!banks_9_dmaHit) begin
      if(!banks_9_plluGrant) begin
        if(banks_9_rvGrant) begin
          if(io_rvWr) begin
            banks_9_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_9_sramUseMask = 1'b0;
    if(!banks_9_dmaHit) begin
      if(!banks_9_plluGrant) begin
        if(banks_9_rvGrant) begin
          if(io_rvWr) begin
            banks_9_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_9_rdData = banks_9_mem_spinal_port0;
  assign banks_10_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h0a));
  assign banks_10_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h0a));
  assign banks_10_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h0a));
  assign banks_10_forceRvGrant = (8'hc8 <= banks_10_rvStarveCtr);
  assign banks_10_plluGrant = ((banks_10_plluHit && (! banks_10_dmaHit)) && (! banks_10_forceRvGrant));
  assign banks_10_rvGrant = (banks_10_rvHit && (((! banks_10_dmaHit) && (! banks_10_plluHit)) || banks_10_forceRvGrant));
  assign when_L2Sram_l106_10 = (banks_10_rvHit && (! banks_10_rvGrant));
  always @(*) begin
    banks_10_sramAddr = 14'h0;
    if(banks_10_dmaHit) begin
      banks_10_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_10_plluGrant) begin
        banks_10_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_10_rvGrant) begin
          banks_10_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_10_sramWrEn = 1'b0;
    if(banks_10_dmaHit) begin
      if(io_dmaWr) begin
        banks_10_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_10_plluGrant) begin
        if(io_plluWr) begin
          banks_10_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_10_rvGrant) begin
          if(io_rvWr) begin
            banks_10_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_10_sramWrData = 128'h0;
    if(banks_10_dmaHit) begin
      if(io_dmaWr) begin
        banks_10_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_10_plluGrant) begin
        if(io_plluWr) begin
          banks_10_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_10_rvGrant) begin
          if(io_rvWr) begin
            banks_10_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_10_sramWrMask = 16'hffff;
    if(!banks_10_dmaHit) begin
      if(!banks_10_plluGrant) begin
        if(banks_10_rvGrant) begin
          if(io_rvWr) begin
            banks_10_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_10_sramUseMask = 1'b0;
    if(!banks_10_dmaHit) begin
      if(!banks_10_plluGrant) begin
        if(banks_10_rvGrant) begin
          if(io_rvWr) begin
            banks_10_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_10_rdData = banks_10_mem_spinal_port0;
  assign banks_11_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h0b));
  assign banks_11_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h0b));
  assign banks_11_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h0b));
  assign banks_11_forceRvGrant = (8'hc8 <= banks_11_rvStarveCtr);
  assign banks_11_plluGrant = ((banks_11_plluHit && (! banks_11_dmaHit)) && (! banks_11_forceRvGrant));
  assign banks_11_rvGrant = (banks_11_rvHit && (((! banks_11_dmaHit) && (! banks_11_plluHit)) || banks_11_forceRvGrant));
  assign when_L2Sram_l106_11 = (banks_11_rvHit && (! banks_11_rvGrant));
  always @(*) begin
    banks_11_sramAddr = 14'h0;
    if(banks_11_dmaHit) begin
      banks_11_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_11_plluGrant) begin
        banks_11_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_11_rvGrant) begin
          banks_11_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_11_sramWrEn = 1'b0;
    if(banks_11_dmaHit) begin
      if(io_dmaWr) begin
        banks_11_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_11_plluGrant) begin
        if(io_plluWr) begin
          banks_11_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_11_rvGrant) begin
          if(io_rvWr) begin
            banks_11_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_11_sramWrData = 128'h0;
    if(banks_11_dmaHit) begin
      if(io_dmaWr) begin
        banks_11_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_11_plluGrant) begin
        if(io_plluWr) begin
          banks_11_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_11_rvGrant) begin
          if(io_rvWr) begin
            banks_11_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_11_sramWrMask = 16'hffff;
    if(!banks_11_dmaHit) begin
      if(!banks_11_plluGrant) begin
        if(banks_11_rvGrant) begin
          if(io_rvWr) begin
            banks_11_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_11_sramUseMask = 1'b0;
    if(!banks_11_dmaHit) begin
      if(!banks_11_plluGrant) begin
        if(banks_11_rvGrant) begin
          if(io_rvWr) begin
            banks_11_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_11_rdData = banks_11_mem_spinal_port0;
  assign banks_12_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h0c));
  assign banks_12_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h0c));
  assign banks_12_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h0c));
  assign banks_12_forceRvGrant = (8'hc8 <= banks_12_rvStarveCtr);
  assign banks_12_plluGrant = ((banks_12_plluHit && (! banks_12_dmaHit)) && (! banks_12_forceRvGrant));
  assign banks_12_rvGrant = (banks_12_rvHit && (((! banks_12_dmaHit) && (! banks_12_plluHit)) || banks_12_forceRvGrant));
  assign when_L2Sram_l106_12 = (banks_12_rvHit && (! banks_12_rvGrant));
  always @(*) begin
    banks_12_sramAddr = 14'h0;
    if(banks_12_dmaHit) begin
      banks_12_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_12_plluGrant) begin
        banks_12_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_12_rvGrant) begin
          banks_12_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_12_sramWrEn = 1'b0;
    if(banks_12_dmaHit) begin
      if(io_dmaWr) begin
        banks_12_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_12_plluGrant) begin
        if(io_plluWr) begin
          banks_12_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_12_rvGrant) begin
          if(io_rvWr) begin
            banks_12_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_12_sramWrData = 128'h0;
    if(banks_12_dmaHit) begin
      if(io_dmaWr) begin
        banks_12_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_12_plluGrant) begin
        if(io_plluWr) begin
          banks_12_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_12_rvGrant) begin
          if(io_rvWr) begin
            banks_12_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_12_sramWrMask = 16'hffff;
    if(!banks_12_dmaHit) begin
      if(!banks_12_plluGrant) begin
        if(banks_12_rvGrant) begin
          if(io_rvWr) begin
            banks_12_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_12_sramUseMask = 1'b0;
    if(!banks_12_dmaHit) begin
      if(!banks_12_plluGrant) begin
        if(banks_12_rvGrant) begin
          if(io_rvWr) begin
            banks_12_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_12_rdData = banks_12_mem_spinal_port0;
  assign banks_13_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h0d));
  assign banks_13_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h0d));
  assign banks_13_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h0d));
  assign banks_13_forceRvGrant = (8'hc8 <= banks_13_rvStarveCtr);
  assign banks_13_plluGrant = ((banks_13_plluHit && (! banks_13_dmaHit)) && (! banks_13_forceRvGrant));
  assign banks_13_rvGrant = (banks_13_rvHit && (((! banks_13_dmaHit) && (! banks_13_plluHit)) || banks_13_forceRvGrant));
  assign when_L2Sram_l106_13 = (banks_13_rvHit && (! banks_13_rvGrant));
  always @(*) begin
    banks_13_sramAddr = 14'h0;
    if(banks_13_dmaHit) begin
      banks_13_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_13_plluGrant) begin
        banks_13_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_13_rvGrant) begin
          banks_13_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_13_sramWrEn = 1'b0;
    if(banks_13_dmaHit) begin
      if(io_dmaWr) begin
        banks_13_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_13_plluGrant) begin
        if(io_plluWr) begin
          banks_13_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_13_rvGrant) begin
          if(io_rvWr) begin
            banks_13_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_13_sramWrData = 128'h0;
    if(banks_13_dmaHit) begin
      if(io_dmaWr) begin
        banks_13_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_13_plluGrant) begin
        if(io_plluWr) begin
          banks_13_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_13_rvGrant) begin
          if(io_rvWr) begin
            banks_13_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_13_sramWrMask = 16'hffff;
    if(!banks_13_dmaHit) begin
      if(!banks_13_plluGrant) begin
        if(banks_13_rvGrant) begin
          if(io_rvWr) begin
            banks_13_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_13_sramUseMask = 1'b0;
    if(!banks_13_dmaHit) begin
      if(!banks_13_plluGrant) begin
        if(banks_13_rvGrant) begin
          if(io_rvWr) begin
            banks_13_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_13_rdData = banks_13_mem_spinal_port0;
  assign banks_14_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h0e));
  assign banks_14_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h0e));
  assign banks_14_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h0e));
  assign banks_14_forceRvGrant = (8'hc8 <= banks_14_rvStarveCtr);
  assign banks_14_plluGrant = ((banks_14_plluHit && (! banks_14_dmaHit)) && (! banks_14_forceRvGrant));
  assign banks_14_rvGrant = (banks_14_rvHit && (((! banks_14_dmaHit) && (! banks_14_plluHit)) || banks_14_forceRvGrant));
  assign when_L2Sram_l106_14 = (banks_14_rvHit && (! banks_14_rvGrant));
  always @(*) begin
    banks_14_sramAddr = 14'h0;
    if(banks_14_dmaHit) begin
      banks_14_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_14_plluGrant) begin
        banks_14_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_14_rvGrant) begin
          banks_14_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_14_sramWrEn = 1'b0;
    if(banks_14_dmaHit) begin
      if(io_dmaWr) begin
        banks_14_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_14_plluGrant) begin
        if(io_plluWr) begin
          banks_14_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_14_rvGrant) begin
          if(io_rvWr) begin
            banks_14_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_14_sramWrData = 128'h0;
    if(banks_14_dmaHit) begin
      if(io_dmaWr) begin
        banks_14_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_14_plluGrant) begin
        if(io_plluWr) begin
          banks_14_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_14_rvGrant) begin
          if(io_rvWr) begin
            banks_14_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_14_sramWrMask = 16'hffff;
    if(!banks_14_dmaHit) begin
      if(!banks_14_plluGrant) begin
        if(banks_14_rvGrant) begin
          if(io_rvWr) begin
            banks_14_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_14_sramUseMask = 1'b0;
    if(!banks_14_dmaHit) begin
      if(!banks_14_plluGrant) begin
        if(banks_14_rvGrant) begin
          if(io_rvWr) begin
            banks_14_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_14_rdData = banks_14_mem_spinal_port0;
  assign banks_15_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h0f));
  assign banks_15_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h0f));
  assign banks_15_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h0f));
  assign banks_15_forceRvGrant = (8'hc8 <= banks_15_rvStarveCtr);
  assign banks_15_plluGrant = ((banks_15_plluHit && (! banks_15_dmaHit)) && (! banks_15_forceRvGrant));
  assign banks_15_rvGrant = (banks_15_rvHit && (((! banks_15_dmaHit) && (! banks_15_plluHit)) || banks_15_forceRvGrant));
  assign when_L2Sram_l106_15 = (banks_15_rvHit && (! banks_15_rvGrant));
  always @(*) begin
    banks_15_sramAddr = 14'h0;
    if(banks_15_dmaHit) begin
      banks_15_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_15_plluGrant) begin
        banks_15_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_15_rvGrant) begin
          banks_15_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_15_sramWrEn = 1'b0;
    if(banks_15_dmaHit) begin
      if(io_dmaWr) begin
        banks_15_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_15_plluGrant) begin
        if(io_plluWr) begin
          banks_15_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_15_rvGrant) begin
          if(io_rvWr) begin
            banks_15_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_15_sramWrData = 128'h0;
    if(banks_15_dmaHit) begin
      if(io_dmaWr) begin
        banks_15_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_15_plluGrant) begin
        if(io_plluWr) begin
          banks_15_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_15_rvGrant) begin
          if(io_rvWr) begin
            banks_15_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_15_sramWrMask = 16'hffff;
    if(!banks_15_dmaHit) begin
      if(!banks_15_plluGrant) begin
        if(banks_15_rvGrant) begin
          if(io_rvWr) begin
            banks_15_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_15_sramUseMask = 1'b0;
    if(!banks_15_dmaHit) begin
      if(!banks_15_plluGrant) begin
        if(banks_15_rvGrant) begin
          if(io_rvWr) begin
            banks_15_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_15_rdData = banks_15_mem_spinal_port0;
  assign banks_16_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h10));
  assign banks_16_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h10));
  assign banks_16_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h10));
  assign banks_16_forceRvGrant = (8'hc8 <= banks_16_rvStarveCtr);
  assign banks_16_plluGrant = ((banks_16_plluHit && (! banks_16_dmaHit)) && (! banks_16_forceRvGrant));
  assign banks_16_rvGrant = (banks_16_rvHit && (((! banks_16_dmaHit) && (! banks_16_plluHit)) || banks_16_forceRvGrant));
  assign when_L2Sram_l106_16 = (banks_16_rvHit && (! banks_16_rvGrant));
  always @(*) begin
    banks_16_sramAddr = 14'h0;
    if(banks_16_dmaHit) begin
      banks_16_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_16_plluGrant) begin
        banks_16_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_16_rvGrant) begin
          banks_16_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_16_sramWrEn = 1'b0;
    if(banks_16_dmaHit) begin
      if(io_dmaWr) begin
        banks_16_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_16_plluGrant) begin
        if(io_plluWr) begin
          banks_16_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_16_rvGrant) begin
          if(io_rvWr) begin
            banks_16_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_16_sramWrData = 128'h0;
    if(banks_16_dmaHit) begin
      if(io_dmaWr) begin
        banks_16_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_16_plluGrant) begin
        if(io_plluWr) begin
          banks_16_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_16_rvGrant) begin
          if(io_rvWr) begin
            banks_16_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_16_sramWrMask = 16'hffff;
    if(!banks_16_dmaHit) begin
      if(!banks_16_plluGrant) begin
        if(banks_16_rvGrant) begin
          if(io_rvWr) begin
            banks_16_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_16_sramUseMask = 1'b0;
    if(!banks_16_dmaHit) begin
      if(!banks_16_plluGrant) begin
        if(banks_16_rvGrant) begin
          if(io_rvWr) begin
            banks_16_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_16_rdData = banks_16_mem_spinal_port0;
  assign banks_17_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h11));
  assign banks_17_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h11));
  assign banks_17_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h11));
  assign banks_17_forceRvGrant = (8'hc8 <= banks_17_rvStarveCtr);
  assign banks_17_plluGrant = ((banks_17_plluHit && (! banks_17_dmaHit)) && (! banks_17_forceRvGrant));
  assign banks_17_rvGrant = (banks_17_rvHit && (((! banks_17_dmaHit) && (! banks_17_plluHit)) || banks_17_forceRvGrant));
  assign when_L2Sram_l106_17 = (banks_17_rvHit && (! banks_17_rvGrant));
  always @(*) begin
    banks_17_sramAddr = 14'h0;
    if(banks_17_dmaHit) begin
      banks_17_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_17_plluGrant) begin
        banks_17_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_17_rvGrant) begin
          banks_17_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_17_sramWrEn = 1'b0;
    if(banks_17_dmaHit) begin
      if(io_dmaWr) begin
        banks_17_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_17_plluGrant) begin
        if(io_plluWr) begin
          banks_17_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_17_rvGrant) begin
          if(io_rvWr) begin
            banks_17_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_17_sramWrData = 128'h0;
    if(banks_17_dmaHit) begin
      if(io_dmaWr) begin
        banks_17_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_17_plluGrant) begin
        if(io_plluWr) begin
          banks_17_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_17_rvGrant) begin
          if(io_rvWr) begin
            banks_17_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_17_sramWrMask = 16'hffff;
    if(!banks_17_dmaHit) begin
      if(!banks_17_plluGrant) begin
        if(banks_17_rvGrant) begin
          if(io_rvWr) begin
            banks_17_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_17_sramUseMask = 1'b0;
    if(!banks_17_dmaHit) begin
      if(!banks_17_plluGrant) begin
        if(banks_17_rvGrant) begin
          if(io_rvWr) begin
            banks_17_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_17_rdData = banks_17_mem_spinal_port0;
  assign banks_18_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h12));
  assign banks_18_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h12));
  assign banks_18_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h12));
  assign banks_18_forceRvGrant = (8'hc8 <= banks_18_rvStarveCtr);
  assign banks_18_plluGrant = ((banks_18_plluHit && (! banks_18_dmaHit)) && (! banks_18_forceRvGrant));
  assign banks_18_rvGrant = (banks_18_rvHit && (((! banks_18_dmaHit) && (! banks_18_plluHit)) || banks_18_forceRvGrant));
  assign when_L2Sram_l106_18 = (banks_18_rvHit && (! banks_18_rvGrant));
  always @(*) begin
    banks_18_sramAddr = 14'h0;
    if(banks_18_dmaHit) begin
      banks_18_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_18_plluGrant) begin
        banks_18_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_18_rvGrant) begin
          banks_18_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_18_sramWrEn = 1'b0;
    if(banks_18_dmaHit) begin
      if(io_dmaWr) begin
        banks_18_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_18_plluGrant) begin
        if(io_plluWr) begin
          banks_18_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_18_rvGrant) begin
          if(io_rvWr) begin
            banks_18_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_18_sramWrData = 128'h0;
    if(banks_18_dmaHit) begin
      if(io_dmaWr) begin
        banks_18_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_18_plluGrant) begin
        if(io_plluWr) begin
          banks_18_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_18_rvGrant) begin
          if(io_rvWr) begin
            banks_18_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_18_sramWrMask = 16'hffff;
    if(!banks_18_dmaHit) begin
      if(!banks_18_plluGrant) begin
        if(banks_18_rvGrant) begin
          if(io_rvWr) begin
            banks_18_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_18_sramUseMask = 1'b0;
    if(!banks_18_dmaHit) begin
      if(!banks_18_plluGrant) begin
        if(banks_18_rvGrant) begin
          if(io_rvWr) begin
            banks_18_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_18_rdData = banks_18_mem_spinal_port0;
  assign banks_19_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h13));
  assign banks_19_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h13));
  assign banks_19_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h13));
  assign banks_19_forceRvGrant = (8'hc8 <= banks_19_rvStarveCtr);
  assign banks_19_plluGrant = ((banks_19_plluHit && (! banks_19_dmaHit)) && (! banks_19_forceRvGrant));
  assign banks_19_rvGrant = (banks_19_rvHit && (((! banks_19_dmaHit) && (! banks_19_plluHit)) || banks_19_forceRvGrant));
  assign when_L2Sram_l106_19 = (banks_19_rvHit && (! banks_19_rvGrant));
  always @(*) begin
    banks_19_sramAddr = 14'h0;
    if(banks_19_dmaHit) begin
      banks_19_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_19_plluGrant) begin
        banks_19_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_19_rvGrant) begin
          banks_19_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_19_sramWrEn = 1'b0;
    if(banks_19_dmaHit) begin
      if(io_dmaWr) begin
        banks_19_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_19_plluGrant) begin
        if(io_plluWr) begin
          banks_19_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_19_rvGrant) begin
          if(io_rvWr) begin
            banks_19_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_19_sramWrData = 128'h0;
    if(banks_19_dmaHit) begin
      if(io_dmaWr) begin
        banks_19_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_19_plluGrant) begin
        if(io_plluWr) begin
          banks_19_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_19_rvGrant) begin
          if(io_rvWr) begin
            banks_19_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_19_sramWrMask = 16'hffff;
    if(!banks_19_dmaHit) begin
      if(!banks_19_plluGrant) begin
        if(banks_19_rvGrant) begin
          if(io_rvWr) begin
            banks_19_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_19_sramUseMask = 1'b0;
    if(!banks_19_dmaHit) begin
      if(!banks_19_plluGrant) begin
        if(banks_19_rvGrant) begin
          if(io_rvWr) begin
            banks_19_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_19_rdData = banks_19_mem_spinal_port0;
  assign banks_20_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h14));
  assign banks_20_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h14));
  assign banks_20_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h14));
  assign banks_20_forceRvGrant = (8'hc8 <= banks_20_rvStarveCtr);
  assign banks_20_plluGrant = ((banks_20_plluHit && (! banks_20_dmaHit)) && (! banks_20_forceRvGrant));
  assign banks_20_rvGrant = (banks_20_rvHit && (((! banks_20_dmaHit) && (! banks_20_plluHit)) || banks_20_forceRvGrant));
  assign when_L2Sram_l106_20 = (banks_20_rvHit && (! banks_20_rvGrant));
  always @(*) begin
    banks_20_sramAddr = 14'h0;
    if(banks_20_dmaHit) begin
      banks_20_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_20_plluGrant) begin
        banks_20_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_20_rvGrant) begin
          banks_20_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_20_sramWrEn = 1'b0;
    if(banks_20_dmaHit) begin
      if(io_dmaWr) begin
        banks_20_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_20_plluGrant) begin
        if(io_plluWr) begin
          banks_20_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_20_rvGrant) begin
          if(io_rvWr) begin
            banks_20_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_20_sramWrData = 128'h0;
    if(banks_20_dmaHit) begin
      if(io_dmaWr) begin
        banks_20_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_20_plluGrant) begin
        if(io_plluWr) begin
          banks_20_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_20_rvGrant) begin
          if(io_rvWr) begin
            banks_20_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_20_sramWrMask = 16'hffff;
    if(!banks_20_dmaHit) begin
      if(!banks_20_plluGrant) begin
        if(banks_20_rvGrant) begin
          if(io_rvWr) begin
            banks_20_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_20_sramUseMask = 1'b0;
    if(!banks_20_dmaHit) begin
      if(!banks_20_plluGrant) begin
        if(banks_20_rvGrant) begin
          if(io_rvWr) begin
            banks_20_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_20_rdData = banks_20_mem_spinal_port0;
  assign banks_21_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h15));
  assign banks_21_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h15));
  assign banks_21_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h15));
  assign banks_21_forceRvGrant = (8'hc8 <= banks_21_rvStarveCtr);
  assign banks_21_plluGrant = ((banks_21_plluHit && (! banks_21_dmaHit)) && (! banks_21_forceRvGrant));
  assign banks_21_rvGrant = (banks_21_rvHit && (((! banks_21_dmaHit) && (! banks_21_plluHit)) || banks_21_forceRvGrant));
  assign when_L2Sram_l106_21 = (banks_21_rvHit && (! banks_21_rvGrant));
  always @(*) begin
    banks_21_sramAddr = 14'h0;
    if(banks_21_dmaHit) begin
      banks_21_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_21_plluGrant) begin
        banks_21_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_21_rvGrant) begin
          banks_21_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_21_sramWrEn = 1'b0;
    if(banks_21_dmaHit) begin
      if(io_dmaWr) begin
        banks_21_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_21_plluGrant) begin
        if(io_plluWr) begin
          banks_21_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_21_rvGrant) begin
          if(io_rvWr) begin
            banks_21_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_21_sramWrData = 128'h0;
    if(banks_21_dmaHit) begin
      if(io_dmaWr) begin
        banks_21_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_21_plluGrant) begin
        if(io_plluWr) begin
          banks_21_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_21_rvGrant) begin
          if(io_rvWr) begin
            banks_21_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_21_sramWrMask = 16'hffff;
    if(!banks_21_dmaHit) begin
      if(!banks_21_plluGrant) begin
        if(banks_21_rvGrant) begin
          if(io_rvWr) begin
            banks_21_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_21_sramUseMask = 1'b0;
    if(!banks_21_dmaHit) begin
      if(!banks_21_plluGrant) begin
        if(banks_21_rvGrant) begin
          if(io_rvWr) begin
            banks_21_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_21_rdData = banks_21_mem_spinal_port0;
  assign banks_22_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h16));
  assign banks_22_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h16));
  assign banks_22_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h16));
  assign banks_22_forceRvGrant = (8'hc8 <= banks_22_rvStarveCtr);
  assign banks_22_plluGrant = ((banks_22_plluHit && (! banks_22_dmaHit)) && (! banks_22_forceRvGrant));
  assign banks_22_rvGrant = (banks_22_rvHit && (((! banks_22_dmaHit) && (! banks_22_plluHit)) || banks_22_forceRvGrant));
  assign when_L2Sram_l106_22 = (banks_22_rvHit && (! banks_22_rvGrant));
  always @(*) begin
    banks_22_sramAddr = 14'h0;
    if(banks_22_dmaHit) begin
      banks_22_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_22_plluGrant) begin
        banks_22_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_22_rvGrant) begin
          banks_22_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_22_sramWrEn = 1'b0;
    if(banks_22_dmaHit) begin
      if(io_dmaWr) begin
        banks_22_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_22_plluGrant) begin
        if(io_plluWr) begin
          banks_22_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_22_rvGrant) begin
          if(io_rvWr) begin
            banks_22_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_22_sramWrData = 128'h0;
    if(banks_22_dmaHit) begin
      if(io_dmaWr) begin
        banks_22_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_22_plluGrant) begin
        if(io_plluWr) begin
          banks_22_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_22_rvGrant) begin
          if(io_rvWr) begin
            banks_22_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_22_sramWrMask = 16'hffff;
    if(!banks_22_dmaHit) begin
      if(!banks_22_plluGrant) begin
        if(banks_22_rvGrant) begin
          if(io_rvWr) begin
            banks_22_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_22_sramUseMask = 1'b0;
    if(!banks_22_dmaHit) begin
      if(!banks_22_plluGrant) begin
        if(banks_22_rvGrant) begin
          if(io_rvWr) begin
            banks_22_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_22_rdData = banks_22_mem_spinal_port0;
  assign banks_23_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h17));
  assign banks_23_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h17));
  assign banks_23_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h17));
  assign banks_23_forceRvGrant = (8'hc8 <= banks_23_rvStarveCtr);
  assign banks_23_plluGrant = ((banks_23_plluHit && (! banks_23_dmaHit)) && (! banks_23_forceRvGrant));
  assign banks_23_rvGrant = (banks_23_rvHit && (((! banks_23_dmaHit) && (! banks_23_plluHit)) || banks_23_forceRvGrant));
  assign when_L2Sram_l106_23 = (banks_23_rvHit && (! banks_23_rvGrant));
  always @(*) begin
    banks_23_sramAddr = 14'h0;
    if(banks_23_dmaHit) begin
      banks_23_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_23_plluGrant) begin
        banks_23_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_23_rvGrant) begin
          banks_23_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_23_sramWrEn = 1'b0;
    if(banks_23_dmaHit) begin
      if(io_dmaWr) begin
        banks_23_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_23_plluGrant) begin
        if(io_plluWr) begin
          banks_23_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_23_rvGrant) begin
          if(io_rvWr) begin
            banks_23_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_23_sramWrData = 128'h0;
    if(banks_23_dmaHit) begin
      if(io_dmaWr) begin
        banks_23_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_23_plluGrant) begin
        if(io_plluWr) begin
          banks_23_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_23_rvGrant) begin
          if(io_rvWr) begin
            banks_23_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_23_sramWrMask = 16'hffff;
    if(!banks_23_dmaHit) begin
      if(!banks_23_plluGrant) begin
        if(banks_23_rvGrant) begin
          if(io_rvWr) begin
            banks_23_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_23_sramUseMask = 1'b0;
    if(!banks_23_dmaHit) begin
      if(!banks_23_plluGrant) begin
        if(banks_23_rvGrant) begin
          if(io_rvWr) begin
            banks_23_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_23_rdData = banks_23_mem_spinal_port0;
  assign banks_24_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h18));
  assign banks_24_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h18));
  assign banks_24_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h18));
  assign banks_24_forceRvGrant = (8'hc8 <= banks_24_rvStarveCtr);
  assign banks_24_plluGrant = ((banks_24_plluHit && (! banks_24_dmaHit)) && (! banks_24_forceRvGrant));
  assign banks_24_rvGrant = (banks_24_rvHit && (((! banks_24_dmaHit) && (! banks_24_plluHit)) || banks_24_forceRvGrant));
  assign when_L2Sram_l106_24 = (banks_24_rvHit && (! banks_24_rvGrant));
  always @(*) begin
    banks_24_sramAddr = 14'h0;
    if(banks_24_dmaHit) begin
      banks_24_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_24_plluGrant) begin
        banks_24_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_24_rvGrant) begin
          banks_24_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_24_sramWrEn = 1'b0;
    if(banks_24_dmaHit) begin
      if(io_dmaWr) begin
        banks_24_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_24_plluGrant) begin
        if(io_plluWr) begin
          banks_24_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_24_rvGrant) begin
          if(io_rvWr) begin
            banks_24_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_24_sramWrData = 128'h0;
    if(banks_24_dmaHit) begin
      if(io_dmaWr) begin
        banks_24_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_24_plluGrant) begin
        if(io_plluWr) begin
          banks_24_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_24_rvGrant) begin
          if(io_rvWr) begin
            banks_24_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_24_sramWrMask = 16'hffff;
    if(!banks_24_dmaHit) begin
      if(!banks_24_plluGrant) begin
        if(banks_24_rvGrant) begin
          if(io_rvWr) begin
            banks_24_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_24_sramUseMask = 1'b0;
    if(!banks_24_dmaHit) begin
      if(!banks_24_plluGrant) begin
        if(banks_24_rvGrant) begin
          if(io_rvWr) begin
            banks_24_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_24_rdData = banks_24_mem_spinal_port0;
  assign banks_25_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h19));
  assign banks_25_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h19));
  assign banks_25_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h19));
  assign banks_25_forceRvGrant = (8'hc8 <= banks_25_rvStarveCtr);
  assign banks_25_plluGrant = ((banks_25_plluHit && (! banks_25_dmaHit)) && (! banks_25_forceRvGrant));
  assign banks_25_rvGrant = (banks_25_rvHit && (((! banks_25_dmaHit) && (! banks_25_plluHit)) || banks_25_forceRvGrant));
  assign when_L2Sram_l106_25 = (banks_25_rvHit && (! banks_25_rvGrant));
  always @(*) begin
    banks_25_sramAddr = 14'h0;
    if(banks_25_dmaHit) begin
      banks_25_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_25_plluGrant) begin
        banks_25_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_25_rvGrant) begin
          banks_25_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_25_sramWrEn = 1'b0;
    if(banks_25_dmaHit) begin
      if(io_dmaWr) begin
        banks_25_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_25_plluGrant) begin
        if(io_plluWr) begin
          banks_25_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_25_rvGrant) begin
          if(io_rvWr) begin
            banks_25_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_25_sramWrData = 128'h0;
    if(banks_25_dmaHit) begin
      if(io_dmaWr) begin
        banks_25_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_25_plluGrant) begin
        if(io_plluWr) begin
          banks_25_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_25_rvGrant) begin
          if(io_rvWr) begin
            banks_25_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_25_sramWrMask = 16'hffff;
    if(!banks_25_dmaHit) begin
      if(!banks_25_plluGrant) begin
        if(banks_25_rvGrant) begin
          if(io_rvWr) begin
            banks_25_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_25_sramUseMask = 1'b0;
    if(!banks_25_dmaHit) begin
      if(!banks_25_plluGrant) begin
        if(banks_25_rvGrant) begin
          if(io_rvWr) begin
            banks_25_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_25_rdData = banks_25_mem_spinal_port0;
  assign banks_26_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h1a));
  assign banks_26_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h1a));
  assign banks_26_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h1a));
  assign banks_26_forceRvGrant = (8'hc8 <= banks_26_rvStarveCtr);
  assign banks_26_plluGrant = ((banks_26_plluHit && (! banks_26_dmaHit)) && (! banks_26_forceRvGrant));
  assign banks_26_rvGrant = (banks_26_rvHit && (((! banks_26_dmaHit) && (! banks_26_plluHit)) || banks_26_forceRvGrant));
  assign when_L2Sram_l106_26 = (banks_26_rvHit && (! banks_26_rvGrant));
  always @(*) begin
    banks_26_sramAddr = 14'h0;
    if(banks_26_dmaHit) begin
      banks_26_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_26_plluGrant) begin
        banks_26_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_26_rvGrant) begin
          banks_26_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_26_sramWrEn = 1'b0;
    if(banks_26_dmaHit) begin
      if(io_dmaWr) begin
        banks_26_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_26_plluGrant) begin
        if(io_plluWr) begin
          banks_26_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_26_rvGrant) begin
          if(io_rvWr) begin
            banks_26_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_26_sramWrData = 128'h0;
    if(banks_26_dmaHit) begin
      if(io_dmaWr) begin
        banks_26_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_26_plluGrant) begin
        if(io_plluWr) begin
          banks_26_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_26_rvGrant) begin
          if(io_rvWr) begin
            banks_26_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_26_sramWrMask = 16'hffff;
    if(!banks_26_dmaHit) begin
      if(!banks_26_plluGrant) begin
        if(banks_26_rvGrant) begin
          if(io_rvWr) begin
            banks_26_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_26_sramUseMask = 1'b0;
    if(!banks_26_dmaHit) begin
      if(!banks_26_plluGrant) begin
        if(banks_26_rvGrant) begin
          if(io_rvWr) begin
            banks_26_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_26_rdData = banks_26_mem_spinal_port0;
  assign banks_27_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h1b));
  assign banks_27_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h1b));
  assign banks_27_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h1b));
  assign banks_27_forceRvGrant = (8'hc8 <= banks_27_rvStarveCtr);
  assign banks_27_plluGrant = ((banks_27_plluHit && (! banks_27_dmaHit)) && (! banks_27_forceRvGrant));
  assign banks_27_rvGrant = (banks_27_rvHit && (((! banks_27_dmaHit) && (! banks_27_plluHit)) || banks_27_forceRvGrant));
  assign when_L2Sram_l106_27 = (banks_27_rvHit && (! banks_27_rvGrant));
  always @(*) begin
    banks_27_sramAddr = 14'h0;
    if(banks_27_dmaHit) begin
      banks_27_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_27_plluGrant) begin
        banks_27_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_27_rvGrant) begin
          banks_27_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_27_sramWrEn = 1'b0;
    if(banks_27_dmaHit) begin
      if(io_dmaWr) begin
        banks_27_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_27_plluGrant) begin
        if(io_plluWr) begin
          banks_27_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_27_rvGrant) begin
          if(io_rvWr) begin
            banks_27_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_27_sramWrData = 128'h0;
    if(banks_27_dmaHit) begin
      if(io_dmaWr) begin
        banks_27_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_27_plluGrant) begin
        if(io_plluWr) begin
          banks_27_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_27_rvGrant) begin
          if(io_rvWr) begin
            banks_27_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_27_sramWrMask = 16'hffff;
    if(!banks_27_dmaHit) begin
      if(!banks_27_plluGrant) begin
        if(banks_27_rvGrant) begin
          if(io_rvWr) begin
            banks_27_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_27_sramUseMask = 1'b0;
    if(!banks_27_dmaHit) begin
      if(!banks_27_plluGrant) begin
        if(banks_27_rvGrant) begin
          if(io_rvWr) begin
            banks_27_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_27_rdData = banks_27_mem_spinal_port0;
  assign banks_28_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h1c));
  assign banks_28_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h1c));
  assign banks_28_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h1c));
  assign banks_28_forceRvGrant = (8'hc8 <= banks_28_rvStarveCtr);
  assign banks_28_plluGrant = ((banks_28_plluHit && (! banks_28_dmaHit)) && (! banks_28_forceRvGrant));
  assign banks_28_rvGrant = (banks_28_rvHit && (((! banks_28_dmaHit) && (! banks_28_plluHit)) || banks_28_forceRvGrant));
  assign when_L2Sram_l106_28 = (banks_28_rvHit && (! banks_28_rvGrant));
  always @(*) begin
    banks_28_sramAddr = 14'h0;
    if(banks_28_dmaHit) begin
      banks_28_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_28_plluGrant) begin
        banks_28_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_28_rvGrant) begin
          banks_28_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_28_sramWrEn = 1'b0;
    if(banks_28_dmaHit) begin
      if(io_dmaWr) begin
        banks_28_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_28_plluGrant) begin
        if(io_plluWr) begin
          banks_28_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_28_rvGrant) begin
          if(io_rvWr) begin
            banks_28_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_28_sramWrData = 128'h0;
    if(banks_28_dmaHit) begin
      if(io_dmaWr) begin
        banks_28_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_28_plluGrant) begin
        if(io_plluWr) begin
          banks_28_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_28_rvGrant) begin
          if(io_rvWr) begin
            banks_28_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_28_sramWrMask = 16'hffff;
    if(!banks_28_dmaHit) begin
      if(!banks_28_plluGrant) begin
        if(banks_28_rvGrant) begin
          if(io_rvWr) begin
            banks_28_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_28_sramUseMask = 1'b0;
    if(!banks_28_dmaHit) begin
      if(!banks_28_plluGrant) begin
        if(banks_28_rvGrant) begin
          if(io_rvWr) begin
            banks_28_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_28_rdData = banks_28_mem_spinal_port0;
  assign banks_29_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h1d));
  assign banks_29_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h1d));
  assign banks_29_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h1d));
  assign banks_29_forceRvGrant = (8'hc8 <= banks_29_rvStarveCtr);
  assign banks_29_plluGrant = ((banks_29_plluHit && (! banks_29_dmaHit)) && (! banks_29_forceRvGrant));
  assign banks_29_rvGrant = (banks_29_rvHit && (((! banks_29_dmaHit) && (! banks_29_plluHit)) || banks_29_forceRvGrant));
  assign when_L2Sram_l106_29 = (banks_29_rvHit && (! banks_29_rvGrant));
  always @(*) begin
    banks_29_sramAddr = 14'h0;
    if(banks_29_dmaHit) begin
      banks_29_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_29_plluGrant) begin
        banks_29_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_29_rvGrant) begin
          banks_29_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_29_sramWrEn = 1'b0;
    if(banks_29_dmaHit) begin
      if(io_dmaWr) begin
        banks_29_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_29_plluGrant) begin
        if(io_plluWr) begin
          banks_29_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_29_rvGrant) begin
          if(io_rvWr) begin
            banks_29_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_29_sramWrData = 128'h0;
    if(banks_29_dmaHit) begin
      if(io_dmaWr) begin
        banks_29_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_29_plluGrant) begin
        if(io_plluWr) begin
          banks_29_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_29_rvGrant) begin
          if(io_rvWr) begin
            banks_29_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_29_sramWrMask = 16'hffff;
    if(!banks_29_dmaHit) begin
      if(!banks_29_plluGrant) begin
        if(banks_29_rvGrant) begin
          if(io_rvWr) begin
            banks_29_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_29_sramUseMask = 1'b0;
    if(!banks_29_dmaHit) begin
      if(!banks_29_plluGrant) begin
        if(banks_29_rvGrant) begin
          if(io_rvWr) begin
            banks_29_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_29_rdData = banks_29_mem_spinal_port0;
  assign banks_30_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h1e));
  assign banks_30_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h1e));
  assign banks_30_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h1e));
  assign banks_30_forceRvGrant = (8'hc8 <= banks_30_rvStarveCtr);
  assign banks_30_plluGrant = ((banks_30_plluHit && (! banks_30_dmaHit)) && (! banks_30_forceRvGrant));
  assign banks_30_rvGrant = (banks_30_rvHit && (((! banks_30_dmaHit) && (! banks_30_plluHit)) || banks_30_forceRvGrant));
  assign when_L2Sram_l106_30 = (banks_30_rvHit && (! banks_30_rvGrant));
  always @(*) begin
    banks_30_sramAddr = 14'h0;
    if(banks_30_dmaHit) begin
      banks_30_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_30_plluGrant) begin
        banks_30_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_30_rvGrant) begin
          banks_30_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_30_sramWrEn = 1'b0;
    if(banks_30_dmaHit) begin
      if(io_dmaWr) begin
        banks_30_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_30_plluGrant) begin
        if(io_plluWr) begin
          banks_30_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_30_rvGrant) begin
          if(io_rvWr) begin
            banks_30_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_30_sramWrData = 128'h0;
    if(banks_30_dmaHit) begin
      if(io_dmaWr) begin
        banks_30_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_30_plluGrant) begin
        if(io_plluWr) begin
          banks_30_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_30_rvGrant) begin
          if(io_rvWr) begin
            banks_30_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_30_sramWrMask = 16'hffff;
    if(!banks_30_dmaHit) begin
      if(!banks_30_plluGrant) begin
        if(banks_30_rvGrant) begin
          if(io_rvWr) begin
            banks_30_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_30_sramUseMask = 1'b0;
    if(!banks_30_dmaHit) begin
      if(!banks_30_plluGrant) begin
        if(banks_30_rvGrant) begin
          if(io_rvWr) begin
            banks_30_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_30_rdData = banks_30_mem_spinal_port0;
  assign banks_31_dmaHit = (io_dmaReq && (io_dmaAddr[22 : 18] == 5'h1f));
  assign banks_31_plluHit = (io_plluReq && (io_plluAddr[22 : 18] == 5'h1f));
  assign banks_31_rvHit = (io_rvReq && (io_rvAddr[22 : 18] == 5'h1f));
  assign banks_31_forceRvGrant = (8'hc8 <= banks_31_rvStarveCtr);
  assign banks_31_plluGrant = ((banks_31_plluHit && (! banks_31_dmaHit)) && (! banks_31_forceRvGrant));
  assign banks_31_rvGrant = (banks_31_rvHit && (((! banks_31_dmaHit) && (! banks_31_plluHit)) || banks_31_forceRvGrant));
  assign when_L2Sram_l106_31 = (banks_31_rvHit && (! banks_31_rvGrant));
  always @(*) begin
    banks_31_sramAddr = 14'h0;
    if(banks_31_dmaHit) begin
      banks_31_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_31_plluGrant) begin
        banks_31_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_31_rvGrant) begin
          banks_31_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_31_sramWrEn = 1'b0;
    if(banks_31_dmaHit) begin
      if(io_dmaWr) begin
        banks_31_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_31_plluGrant) begin
        if(io_plluWr) begin
          banks_31_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_31_rvGrant) begin
          if(io_rvWr) begin
            banks_31_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_31_sramWrData = 128'h0;
    if(banks_31_dmaHit) begin
      if(io_dmaWr) begin
        banks_31_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_31_plluGrant) begin
        if(io_plluWr) begin
          banks_31_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_31_rvGrant) begin
          if(io_rvWr) begin
            banks_31_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_31_sramWrMask = 16'hffff;
    if(!banks_31_dmaHit) begin
      if(!banks_31_plluGrant) begin
        if(banks_31_rvGrant) begin
          if(io_rvWr) begin
            banks_31_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_31_sramUseMask = 1'b0;
    if(!banks_31_dmaHit) begin
      if(!banks_31_plluGrant) begin
        if(banks_31_rvGrant) begin
          if(io_rvWr) begin
            banks_31_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_31_rdData = banks_31_mem_spinal_port0;
  assign _zz_when_L2Sram_l178 = io_dmaAddr[22 : 18];
  assign _zz_when_L2Sram_l181 = io_plluAddr[22 : 18];
  assign _zz_when_L2Sram_l184 = io_rvAddr[22 : 18];
  always @(*) begin
    io_dmaGrant = 1'b0;
    if(when_L2Sram_l178) begin
      io_dmaGrant = banks_0_dmaHit;
    end
    if(when_L2Sram_l178_1) begin
      io_dmaGrant = banks_1_dmaHit;
    end
    if(when_L2Sram_l178_2) begin
      io_dmaGrant = banks_2_dmaHit;
    end
    if(when_L2Sram_l178_3) begin
      io_dmaGrant = banks_3_dmaHit;
    end
    if(when_L2Sram_l178_4) begin
      io_dmaGrant = banks_4_dmaHit;
    end
    if(when_L2Sram_l178_5) begin
      io_dmaGrant = banks_5_dmaHit;
    end
    if(when_L2Sram_l178_6) begin
      io_dmaGrant = banks_6_dmaHit;
    end
    if(when_L2Sram_l178_7) begin
      io_dmaGrant = banks_7_dmaHit;
    end
    if(when_L2Sram_l178_8) begin
      io_dmaGrant = banks_8_dmaHit;
    end
    if(when_L2Sram_l178_9) begin
      io_dmaGrant = banks_9_dmaHit;
    end
    if(when_L2Sram_l178_10) begin
      io_dmaGrant = banks_10_dmaHit;
    end
    if(when_L2Sram_l178_11) begin
      io_dmaGrant = banks_11_dmaHit;
    end
    if(when_L2Sram_l178_12) begin
      io_dmaGrant = banks_12_dmaHit;
    end
    if(when_L2Sram_l178_13) begin
      io_dmaGrant = banks_13_dmaHit;
    end
    if(when_L2Sram_l178_14) begin
      io_dmaGrant = banks_14_dmaHit;
    end
    if(when_L2Sram_l178_15) begin
      io_dmaGrant = banks_15_dmaHit;
    end
    if(when_L2Sram_l178_16) begin
      io_dmaGrant = banks_16_dmaHit;
    end
    if(when_L2Sram_l178_17) begin
      io_dmaGrant = banks_17_dmaHit;
    end
    if(when_L2Sram_l178_18) begin
      io_dmaGrant = banks_18_dmaHit;
    end
    if(when_L2Sram_l178_19) begin
      io_dmaGrant = banks_19_dmaHit;
    end
    if(when_L2Sram_l178_20) begin
      io_dmaGrant = banks_20_dmaHit;
    end
    if(when_L2Sram_l178_21) begin
      io_dmaGrant = banks_21_dmaHit;
    end
    if(when_L2Sram_l178_22) begin
      io_dmaGrant = banks_22_dmaHit;
    end
    if(when_L2Sram_l178_23) begin
      io_dmaGrant = banks_23_dmaHit;
    end
    if(when_L2Sram_l178_24) begin
      io_dmaGrant = banks_24_dmaHit;
    end
    if(when_L2Sram_l178_25) begin
      io_dmaGrant = banks_25_dmaHit;
    end
    if(when_L2Sram_l178_26) begin
      io_dmaGrant = banks_26_dmaHit;
    end
    if(when_L2Sram_l178_27) begin
      io_dmaGrant = banks_27_dmaHit;
    end
    if(when_L2Sram_l178_28) begin
      io_dmaGrant = banks_28_dmaHit;
    end
    if(when_L2Sram_l178_29) begin
      io_dmaGrant = banks_29_dmaHit;
    end
    if(when_L2Sram_l178_30) begin
      io_dmaGrant = banks_30_dmaHit;
    end
    if(when_L2Sram_l178_31) begin
      io_dmaGrant = banks_31_dmaHit;
    end
  end

  always @(*) begin
    io_plluGrant = 1'b0;
    if(when_L2Sram_l181) begin
      io_plluGrant = banks_0_plluGrant;
    end
    if(when_L2Sram_l181_1) begin
      io_plluGrant = banks_1_plluGrant;
    end
    if(when_L2Sram_l181_2) begin
      io_plluGrant = banks_2_plluGrant;
    end
    if(when_L2Sram_l181_3) begin
      io_plluGrant = banks_3_plluGrant;
    end
    if(when_L2Sram_l181_4) begin
      io_plluGrant = banks_4_plluGrant;
    end
    if(when_L2Sram_l181_5) begin
      io_plluGrant = banks_5_plluGrant;
    end
    if(when_L2Sram_l181_6) begin
      io_plluGrant = banks_6_plluGrant;
    end
    if(when_L2Sram_l181_7) begin
      io_plluGrant = banks_7_plluGrant;
    end
    if(when_L2Sram_l181_8) begin
      io_plluGrant = banks_8_plluGrant;
    end
    if(when_L2Sram_l181_9) begin
      io_plluGrant = banks_9_plluGrant;
    end
    if(when_L2Sram_l181_10) begin
      io_plluGrant = banks_10_plluGrant;
    end
    if(when_L2Sram_l181_11) begin
      io_plluGrant = banks_11_plluGrant;
    end
    if(when_L2Sram_l181_12) begin
      io_plluGrant = banks_12_plluGrant;
    end
    if(when_L2Sram_l181_13) begin
      io_plluGrant = banks_13_plluGrant;
    end
    if(when_L2Sram_l181_14) begin
      io_plluGrant = banks_14_plluGrant;
    end
    if(when_L2Sram_l181_15) begin
      io_plluGrant = banks_15_plluGrant;
    end
    if(when_L2Sram_l181_16) begin
      io_plluGrant = banks_16_plluGrant;
    end
    if(when_L2Sram_l181_17) begin
      io_plluGrant = banks_17_plluGrant;
    end
    if(when_L2Sram_l181_18) begin
      io_plluGrant = banks_18_plluGrant;
    end
    if(when_L2Sram_l181_19) begin
      io_plluGrant = banks_19_plluGrant;
    end
    if(when_L2Sram_l181_20) begin
      io_plluGrant = banks_20_plluGrant;
    end
    if(when_L2Sram_l181_21) begin
      io_plluGrant = banks_21_plluGrant;
    end
    if(when_L2Sram_l181_22) begin
      io_plluGrant = banks_22_plluGrant;
    end
    if(when_L2Sram_l181_23) begin
      io_plluGrant = banks_23_plluGrant;
    end
    if(when_L2Sram_l181_24) begin
      io_plluGrant = banks_24_plluGrant;
    end
    if(when_L2Sram_l181_25) begin
      io_plluGrant = banks_25_plluGrant;
    end
    if(when_L2Sram_l181_26) begin
      io_plluGrant = banks_26_plluGrant;
    end
    if(when_L2Sram_l181_27) begin
      io_plluGrant = banks_27_plluGrant;
    end
    if(when_L2Sram_l181_28) begin
      io_plluGrant = banks_28_plluGrant;
    end
    if(when_L2Sram_l181_29) begin
      io_plluGrant = banks_29_plluGrant;
    end
    if(when_L2Sram_l181_30) begin
      io_plluGrant = banks_30_plluGrant;
    end
    if(when_L2Sram_l181_31) begin
      io_plluGrant = banks_31_plluGrant;
    end
  end

  always @(*) begin
    io_rvGrant = 1'b0;
    if(when_L2Sram_l184) begin
      io_rvGrant = banks_0_rvGrant;
    end
    if(when_L2Sram_l184_1) begin
      io_rvGrant = banks_1_rvGrant;
    end
    if(when_L2Sram_l184_2) begin
      io_rvGrant = banks_2_rvGrant;
    end
    if(when_L2Sram_l184_3) begin
      io_rvGrant = banks_3_rvGrant;
    end
    if(when_L2Sram_l184_4) begin
      io_rvGrant = banks_4_rvGrant;
    end
    if(when_L2Sram_l184_5) begin
      io_rvGrant = banks_5_rvGrant;
    end
    if(when_L2Sram_l184_6) begin
      io_rvGrant = banks_6_rvGrant;
    end
    if(when_L2Sram_l184_7) begin
      io_rvGrant = banks_7_rvGrant;
    end
    if(when_L2Sram_l184_8) begin
      io_rvGrant = banks_8_rvGrant;
    end
    if(when_L2Sram_l184_9) begin
      io_rvGrant = banks_9_rvGrant;
    end
    if(when_L2Sram_l184_10) begin
      io_rvGrant = banks_10_rvGrant;
    end
    if(when_L2Sram_l184_11) begin
      io_rvGrant = banks_11_rvGrant;
    end
    if(when_L2Sram_l184_12) begin
      io_rvGrant = banks_12_rvGrant;
    end
    if(when_L2Sram_l184_13) begin
      io_rvGrant = banks_13_rvGrant;
    end
    if(when_L2Sram_l184_14) begin
      io_rvGrant = banks_14_rvGrant;
    end
    if(when_L2Sram_l184_15) begin
      io_rvGrant = banks_15_rvGrant;
    end
    if(when_L2Sram_l184_16) begin
      io_rvGrant = banks_16_rvGrant;
    end
    if(when_L2Sram_l184_17) begin
      io_rvGrant = banks_17_rvGrant;
    end
    if(when_L2Sram_l184_18) begin
      io_rvGrant = banks_18_rvGrant;
    end
    if(when_L2Sram_l184_19) begin
      io_rvGrant = banks_19_rvGrant;
    end
    if(when_L2Sram_l184_20) begin
      io_rvGrant = banks_20_rvGrant;
    end
    if(when_L2Sram_l184_21) begin
      io_rvGrant = banks_21_rvGrant;
    end
    if(when_L2Sram_l184_22) begin
      io_rvGrant = banks_22_rvGrant;
    end
    if(when_L2Sram_l184_23) begin
      io_rvGrant = banks_23_rvGrant;
    end
    if(when_L2Sram_l184_24) begin
      io_rvGrant = banks_24_rvGrant;
    end
    if(when_L2Sram_l184_25) begin
      io_rvGrant = banks_25_rvGrant;
    end
    if(when_L2Sram_l184_26) begin
      io_rvGrant = banks_26_rvGrant;
    end
    if(when_L2Sram_l184_27) begin
      io_rvGrant = banks_27_rvGrant;
    end
    if(when_L2Sram_l184_28) begin
      io_rvGrant = banks_28_rvGrant;
    end
    if(when_L2Sram_l184_29) begin
      io_rvGrant = banks_29_rvGrant;
    end
    if(when_L2Sram_l184_30) begin
      io_rvGrant = banks_30_rvGrant;
    end
    if(when_L2Sram_l184_31) begin
      io_rvGrant = banks_31_rvGrant;
    end
  end

  assign when_L2Sram_l178 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h0));
  assign when_L2Sram_l181 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h0));
  assign when_L2Sram_l184 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h0));
  assign when_L2Sram_l178_1 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h01));
  assign when_L2Sram_l181_1 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h01));
  assign when_L2Sram_l184_1 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h01));
  assign when_L2Sram_l178_2 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h02));
  assign when_L2Sram_l181_2 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h02));
  assign when_L2Sram_l184_2 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h02));
  assign when_L2Sram_l178_3 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h03));
  assign when_L2Sram_l181_3 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h03));
  assign when_L2Sram_l184_3 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h03));
  assign when_L2Sram_l178_4 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h04));
  assign when_L2Sram_l181_4 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h04));
  assign when_L2Sram_l184_4 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h04));
  assign when_L2Sram_l178_5 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h05));
  assign when_L2Sram_l181_5 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h05));
  assign when_L2Sram_l184_5 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h05));
  assign when_L2Sram_l178_6 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h06));
  assign when_L2Sram_l181_6 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h06));
  assign when_L2Sram_l184_6 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h06));
  assign when_L2Sram_l178_7 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h07));
  assign when_L2Sram_l181_7 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h07));
  assign when_L2Sram_l184_7 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h07));
  assign when_L2Sram_l178_8 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h08));
  assign when_L2Sram_l181_8 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h08));
  assign when_L2Sram_l184_8 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h08));
  assign when_L2Sram_l178_9 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h09));
  assign when_L2Sram_l181_9 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h09));
  assign when_L2Sram_l184_9 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h09));
  assign when_L2Sram_l178_10 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h0a));
  assign when_L2Sram_l181_10 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h0a));
  assign when_L2Sram_l184_10 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h0a));
  assign when_L2Sram_l178_11 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h0b));
  assign when_L2Sram_l181_11 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h0b));
  assign when_L2Sram_l184_11 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h0b));
  assign when_L2Sram_l178_12 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h0c));
  assign when_L2Sram_l181_12 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h0c));
  assign when_L2Sram_l184_12 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h0c));
  assign when_L2Sram_l178_13 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h0d));
  assign when_L2Sram_l181_13 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h0d));
  assign when_L2Sram_l184_13 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h0d));
  assign when_L2Sram_l178_14 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h0e));
  assign when_L2Sram_l181_14 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h0e));
  assign when_L2Sram_l184_14 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h0e));
  assign when_L2Sram_l178_15 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h0f));
  assign when_L2Sram_l181_15 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h0f));
  assign when_L2Sram_l184_15 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h0f));
  assign when_L2Sram_l178_16 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h10));
  assign when_L2Sram_l181_16 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h10));
  assign when_L2Sram_l184_16 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h10));
  assign when_L2Sram_l178_17 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h11));
  assign when_L2Sram_l181_17 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h11));
  assign when_L2Sram_l184_17 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h11));
  assign when_L2Sram_l178_18 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h12));
  assign when_L2Sram_l181_18 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h12));
  assign when_L2Sram_l184_18 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h12));
  assign when_L2Sram_l178_19 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h13));
  assign when_L2Sram_l181_19 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h13));
  assign when_L2Sram_l184_19 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h13));
  assign when_L2Sram_l178_20 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h14));
  assign when_L2Sram_l181_20 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h14));
  assign when_L2Sram_l184_20 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h14));
  assign when_L2Sram_l178_21 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h15));
  assign when_L2Sram_l181_21 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h15));
  assign when_L2Sram_l184_21 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h15));
  assign when_L2Sram_l178_22 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h16));
  assign when_L2Sram_l181_22 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h16));
  assign when_L2Sram_l184_22 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h16));
  assign when_L2Sram_l178_23 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h17));
  assign when_L2Sram_l181_23 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h17));
  assign when_L2Sram_l184_23 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h17));
  assign when_L2Sram_l178_24 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h18));
  assign when_L2Sram_l181_24 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h18));
  assign when_L2Sram_l184_24 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h18));
  assign when_L2Sram_l178_25 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h19));
  assign when_L2Sram_l181_25 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h19));
  assign when_L2Sram_l184_25 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h19));
  assign when_L2Sram_l178_26 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h1a));
  assign when_L2Sram_l181_26 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h1a));
  assign when_L2Sram_l184_26 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h1a));
  assign when_L2Sram_l178_27 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h1b));
  assign when_L2Sram_l181_27 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h1b));
  assign when_L2Sram_l184_27 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h1b));
  assign when_L2Sram_l178_28 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h1c));
  assign when_L2Sram_l181_28 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h1c));
  assign when_L2Sram_l184_28 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h1c));
  assign when_L2Sram_l178_29 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h1d));
  assign when_L2Sram_l181_29 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h1d));
  assign when_L2Sram_l184_29 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h1d));
  assign when_L2Sram_l178_30 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h1e));
  assign when_L2Sram_l181_30 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h1e));
  assign when_L2Sram_l184_30 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h1e));
  assign when_L2Sram_l178_31 = (io_dmaReq && (_zz_when_L2Sram_l178 == 5'h1f));
  assign when_L2Sram_l181_31 = (io_plluReq && (_zz_when_L2Sram_l181 == 5'h1f));
  assign when_L2Sram_l184_31 = (io_rvReq && (_zz_when_L2Sram_l184 == 5'h1f));
  always @(*) begin
    io_dmaRdData = 128'h0;
    if(when_L2Sram_l210) begin
      io_dmaRdData = banks_0_rdData;
    end
    if(when_L2Sram_l210_1) begin
      io_dmaRdData = banks_1_rdData;
    end
    if(when_L2Sram_l210_2) begin
      io_dmaRdData = banks_2_rdData;
    end
    if(when_L2Sram_l210_3) begin
      io_dmaRdData = banks_3_rdData;
    end
    if(when_L2Sram_l210_4) begin
      io_dmaRdData = banks_4_rdData;
    end
    if(when_L2Sram_l210_5) begin
      io_dmaRdData = banks_5_rdData;
    end
    if(when_L2Sram_l210_6) begin
      io_dmaRdData = banks_6_rdData;
    end
    if(when_L2Sram_l210_7) begin
      io_dmaRdData = banks_7_rdData;
    end
    if(when_L2Sram_l210_8) begin
      io_dmaRdData = banks_8_rdData;
    end
    if(when_L2Sram_l210_9) begin
      io_dmaRdData = banks_9_rdData;
    end
    if(when_L2Sram_l210_10) begin
      io_dmaRdData = banks_10_rdData;
    end
    if(when_L2Sram_l210_11) begin
      io_dmaRdData = banks_11_rdData;
    end
    if(when_L2Sram_l210_12) begin
      io_dmaRdData = banks_12_rdData;
    end
    if(when_L2Sram_l210_13) begin
      io_dmaRdData = banks_13_rdData;
    end
    if(when_L2Sram_l210_14) begin
      io_dmaRdData = banks_14_rdData;
    end
    if(when_L2Sram_l210_15) begin
      io_dmaRdData = banks_15_rdData;
    end
    if(when_L2Sram_l210_16) begin
      io_dmaRdData = banks_16_rdData;
    end
    if(when_L2Sram_l210_17) begin
      io_dmaRdData = banks_17_rdData;
    end
    if(when_L2Sram_l210_18) begin
      io_dmaRdData = banks_18_rdData;
    end
    if(when_L2Sram_l210_19) begin
      io_dmaRdData = banks_19_rdData;
    end
    if(when_L2Sram_l210_20) begin
      io_dmaRdData = banks_20_rdData;
    end
    if(when_L2Sram_l210_21) begin
      io_dmaRdData = banks_21_rdData;
    end
    if(when_L2Sram_l210_22) begin
      io_dmaRdData = banks_22_rdData;
    end
    if(when_L2Sram_l210_23) begin
      io_dmaRdData = banks_23_rdData;
    end
    if(when_L2Sram_l210_24) begin
      io_dmaRdData = banks_24_rdData;
    end
    if(when_L2Sram_l210_25) begin
      io_dmaRdData = banks_25_rdData;
    end
    if(when_L2Sram_l210_26) begin
      io_dmaRdData = banks_26_rdData;
    end
    if(when_L2Sram_l210_27) begin
      io_dmaRdData = banks_27_rdData;
    end
    if(when_L2Sram_l210_28) begin
      io_dmaRdData = banks_28_rdData;
    end
    if(when_L2Sram_l210_29) begin
      io_dmaRdData = banks_29_rdData;
    end
    if(when_L2Sram_l210_30) begin
      io_dmaRdData = banks_30_rdData;
    end
    if(when_L2Sram_l210_31) begin
      io_dmaRdData = banks_31_rdData;
    end
  end

  always @(*) begin
    io_plluRdData = 128'h0;
    if(when_L2Sram_l213) begin
      io_plluRdData = banks_0_rdData;
    end
    if(when_L2Sram_l213_1) begin
      io_plluRdData = banks_1_rdData;
    end
    if(when_L2Sram_l213_2) begin
      io_plluRdData = banks_2_rdData;
    end
    if(when_L2Sram_l213_3) begin
      io_plluRdData = banks_3_rdData;
    end
    if(when_L2Sram_l213_4) begin
      io_plluRdData = banks_4_rdData;
    end
    if(when_L2Sram_l213_5) begin
      io_plluRdData = banks_5_rdData;
    end
    if(when_L2Sram_l213_6) begin
      io_plluRdData = banks_6_rdData;
    end
    if(when_L2Sram_l213_7) begin
      io_plluRdData = banks_7_rdData;
    end
    if(when_L2Sram_l213_8) begin
      io_plluRdData = banks_8_rdData;
    end
    if(when_L2Sram_l213_9) begin
      io_plluRdData = banks_9_rdData;
    end
    if(when_L2Sram_l213_10) begin
      io_plluRdData = banks_10_rdData;
    end
    if(when_L2Sram_l213_11) begin
      io_plluRdData = banks_11_rdData;
    end
    if(when_L2Sram_l213_12) begin
      io_plluRdData = banks_12_rdData;
    end
    if(when_L2Sram_l213_13) begin
      io_plluRdData = banks_13_rdData;
    end
    if(when_L2Sram_l213_14) begin
      io_plluRdData = banks_14_rdData;
    end
    if(when_L2Sram_l213_15) begin
      io_plluRdData = banks_15_rdData;
    end
    if(when_L2Sram_l213_16) begin
      io_plluRdData = banks_16_rdData;
    end
    if(when_L2Sram_l213_17) begin
      io_plluRdData = banks_17_rdData;
    end
    if(when_L2Sram_l213_18) begin
      io_plluRdData = banks_18_rdData;
    end
    if(when_L2Sram_l213_19) begin
      io_plluRdData = banks_19_rdData;
    end
    if(when_L2Sram_l213_20) begin
      io_plluRdData = banks_20_rdData;
    end
    if(when_L2Sram_l213_21) begin
      io_plluRdData = banks_21_rdData;
    end
    if(when_L2Sram_l213_22) begin
      io_plluRdData = banks_22_rdData;
    end
    if(when_L2Sram_l213_23) begin
      io_plluRdData = banks_23_rdData;
    end
    if(when_L2Sram_l213_24) begin
      io_plluRdData = banks_24_rdData;
    end
    if(when_L2Sram_l213_25) begin
      io_plluRdData = banks_25_rdData;
    end
    if(when_L2Sram_l213_26) begin
      io_plluRdData = banks_26_rdData;
    end
    if(when_L2Sram_l213_27) begin
      io_plluRdData = banks_27_rdData;
    end
    if(when_L2Sram_l213_28) begin
      io_plluRdData = banks_28_rdData;
    end
    if(when_L2Sram_l213_29) begin
      io_plluRdData = banks_29_rdData;
    end
    if(when_L2Sram_l213_30) begin
      io_plluRdData = banks_30_rdData;
    end
    if(when_L2Sram_l213_31) begin
      io_plluRdData = banks_31_rdData;
    end
  end

  always @(*) begin
    io_rvRdData = 128'h0;
    if(when_L2Sram_l216) begin
      io_rvRdData = banks_0_rdData;
    end
    if(when_L2Sram_l216_1) begin
      io_rvRdData = banks_1_rdData;
    end
    if(when_L2Sram_l216_2) begin
      io_rvRdData = banks_2_rdData;
    end
    if(when_L2Sram_l216_3) begin
      io_rvRdData = banks_3_rdData;
    end
    if(when_L2Sram_l216_4) begin
      io_rvRdData = banks_4_rdData;
    end
    if(when_L2Sram_l216_5) begin
      io_rvRdData = banks_5_rdData;
    end
    if(when_L2Sram_l216_6) begin
      io_rvRdData = banks_6_rdData;
    end
    if(when_L2Sram_l216_7) begin
      io_rvRdData = banks_7_rdData;
    end
    if(when_L2Sram_l216_8) begin
      io_rvRdData = banks_8_rdData;
    end
    if(when_L2Sram_l216_9) begin
      io_rvRdData = banks_9_rdData;
    end
    if(when_L2Sram_l216_10) begin
      io_rvRdData = banks_10_rdData;
    end
    if(when_L2Sram_l216_11) begin
      io_rvRdData = banks_11_rdData;
    end
    if(when_L2Sram_l216_12) begin
      io_rvRdData = banks_12_rdData;
    end
    if(when_L2Sram_l216_13) begin
      io_rvRdData = banks_13_rdData;
    end
    if(when_L2Sram_l216_14) begin
      io_rvRdData = banks_14_rdData;
    end
    if(when_L2Sram_l216_15) begin
      io_rvRdData = banks_15_rdData;
    end
    if(when_L2Sram_l216_16) begin
      io_rvRdData = banks_16_rdData;
    end
    if(when_L2Sram_l216_17) begin
      io_rvRdData = banks_17_rdData;
    end
    if(when_L2Sram_l216_18) begin
      io_rvRdData = banks_18_rdData;
    end
    if(when_L2Sram_l216_19) begin
      io_rvRdData = banks_19_rdData;
    end
    if(when_L2Sram_l216_20) begin
      io_rvRdData = banks_20_rdData;
    end
    if(when_L2Sram_l216_21) begin
      io_rvRdData = banks_21_rdData;
    end
    if(when_L2Sram_l216_22) begin
      io_rvRdData = banks_22_rdData;
    end
    if(when_L2Sram_l216_23) begin
      io_rvRdData = banks_23_rdData;
    end
    if(when_L2Sram_l216_24) begin
      io_rvRdData = banks_24_rdData;
    end
    if(when_L2Sram_l216_25) begin
      io_rvRdData = banks_25_rdData;
    end
    if(when_L2Sram_l216_26) begin
      io_rvRdData = banks_26_rdData;
    end
    if(when_L2Sram_l216_27) begin
      io_rvRdData = banks_27_rdData;
    end
    if(when_L2Sram_l216_28) begin
      io_rvRdData = banks_28_rdData;
    end
    if(when_L2Sram_l216_29) begin
      io_rvRdData = banks_29_rdData;
    end
    if(when_L2Sram_l216_30) begin
      io_rvRdData = banks_30_rdData;
    end
    if(when_L2Sram_l216_31) begin
      io_rvRdData = banks_31_rdData;
    end
  end

  assign when_L2Sram_l210 = (_zz_when_L2Sram_l210 == 5'h0);
  assign when_L2Sram_l213 = (_zz_when_L2Sram_l213 == 5'h0);
  assign when_L2Sram_l216 = (_zz_when_L2Sram_l216 == 5'h0);
  assign when_L2Sram_l210_1 = (_zz_when_L2Sram_l210 == 5'h01);
  assign when_L2Sram_l213_1 = (_zz_when_L2Sram_l213 == 5'h01);
  assign when_L2Sram_l216_1 = (_zz_when_L2Sram_l216 == 5'h01);
  assign when_L2Sram_l210_2 = (_zz_when_L2Sram_l210 == 5'h02);
  assign when_L2Sram_l213_2 = (_zz_when_L2Sram_l213 == 5'h02);
  assign when_L2Sram_l216_2 = (_zz_when_L2Sram_l216 == 5'h02);
  assign when_L2Sram_l210_3 = (_zz_when_L2Sram_l210 == 5'h03);
  assign when_L2Sram_l213_3 = (_zz_when_L2Sram_l213 == 5'h03);
  assign when_L2Sram_l216_3 = (_zz_when_L2Sram_l216 == 5'h03);
  assign when_L2Sram_l210_4 = (_zz_when_L2Sram_l210 == 5'h04);
  assign when_L2Sram_l213_4 = (_zz_when_L2Sram_l213 == 5'h04);
  assign when_L2Sram_l216_4 = (_zz_when_L2Sram_l216 == 5'h04);
  assign when_L2Sram_l210_5 = (_zz_when_L2Sram_l210 == 5'h05);
  assign when_L2Sram_l213_5 = (_zz_when_L2Sram_l213 == 5'h05);
  assign when_L2Sram_l216_5 = (_zz_when_L2Sram_l216 == 5'h05);
  assign when_L2Sram_l210_6 = (_zz_when_L2Sram_l210 == 5'h06);
  assign when_L2Sram_l213_6 = (_zz_when_L2Sram_l213 == 5'h06);
  assign when_L2Sram_l216_6 = (_zz_when_L2Sram_l216 == 5'h06);
  assign when_L2Sram_l210_7 = (_zz_when_L2Sram_l210 == 5'h07);
  assign when_L2Sram_l213_7 = (_zz_when_L2Sram_l213 == 5'h07);
  assign when_L2Sram_l216_7 = (_zz_when_L2Sram_l216 == 5'h07);
  assign when_L2Sram_l210_8 = (_zz_when_L2Sram_l210 == 5'h08);
  assign when_L2Sram_l213_8 = (_zz_when_L2Sram_l213 == 5'h08);
  assign when_L2Sram_l216_8 = (_zz_when_L2Sram_l216 == 5'h08);
  assign when_L2Sram_l210_9 = (_zz_when_L2Sram_l210 == 5'h09);
  assign when_L2Sram_l213_9 = (_zz_when_L2Sram_l213 == 5'h09);
  assign when_L2Sram_l216_9 = (_zz_when_L2Sram_l216 == 5'h09);
  assign when_L2Sram_l210_10 = (_zz_when_L2Sram_l210 == 5'h0a);
  assign when_L2Sram_l213_10 = (_zz_when_L2Sram_l213 == 5'h0a);
  assign when_L2Sram_l216_10 = (_zz_when_L2Sram_l216 == 5'h0a);
  assign when_L2Sram_l210_11 = (_zz_when_L2Sram_l210 == 5'h0b);
  assign when_L2Sram_l213_11 = (_zz_when_L2Sram_l213 == 5'h0b);
  assign when_L2Sram_l216_11 = (_zz_when_L2Sram_l216 == 5'h0b);
  assign when_L2Sram_l210_12 = (_zz_when_L2Sram_l210 == 5'h0c);
  assign when_L2Sram_l213_12 = (_zz_when_L2Sram_l213 == 5'h0c);
  assign when_L2Sram_l216_12 = (_zz_when_L2Sram_l216 == 5'h0c);
  assign when_L2Sram_l210_13 = (_zz_when_L2Sram_l210 == 5'h0d);
  assign when_L2Sram_l213_13 = (_zz_when_L2Sram_l213 == 5'h0d);
  assign when_L2Sram_l216_13 = (_zz_when_L2Sram_l216 == 5'h0d);
  assign when_L2Sram_l210_14 = (_zz_when_L2Sram_l210 == 5'h0e);
  assign when_L2Sram_l213_14 = (_zz_when_L2Sram_l213 == 5'h0e);
  assign when_L2Sram_l216_14 = (_zz_when_L2Sram_l216 == 5'h0e);
  assign when_L2Sram_l210_15 = (_zz_when_L2Sram_l210 == 5'h0f);
  assign when_L2Sram_l213_15 = (_zz_when_L2Sram_l213 == 5'h0f);
  assign when_L2Sram_l216_15 = (_zz_when_L2Sram_l216 == 5'h0f);
  assign when_L2Sram_l210_16 = (_zz_when_L2Sram_l210 == 5'h10);
  assign when_L2Sram_l213_16 = (_zz_when_L2Sram_l213 == 5'h10);
  assign when_L2Sram_l216_16 = (_zz_when_L2Sram_l216 == 5'h10);
  assign when_L2Sram_l210_17 = (_zz_when_L2Sram_l210 == 5'h11);
  assign when_L2Sram_l213_17 = (_zz_when_L2Sram_l213 == 5'h11);
  assign when_L2Sram_l216_17 = (_zz_when_L2Sram_l216 == 5'h11);
  assign when_L2Sram_l210_18 = (_zz_when_L2Sram_l210 == 5'h12);
  assign when_L2Sram_l213_18 = (_zz_when_L2Sram_l213 == 5'h12);
  assign when_L2Sram_l216_18 = (_zz_when_L2Sram_l216 == 5'h12);
  assign when_L2Sram_l210_19 = (_zz_when_L2Sram_l210 == 5'h13);
  assign when_L2Sram_l213_19 = (_zz_when_L2Sram_l213 == 5'h13);
  assign when_L2Sram_l216_19 = (_zz_when_L2Sram_l216 == 5'h13);
  assign when_L2Sram_l210_20 = (_zz_when_L2Sram_l210 == 5'h14);
  assign when_L2Sram_l213_20 = (_zz_when_L2Sram_l213 == 5'h14);
  assign when_L2Sram_l216_20 = (_zz_when_L2Sram_l216 == 5'h14);
  assign when_L2Sram_l210_21 = (_zz_when_L2Sram_l210 == 5'h15);
  assign when_L2Sram_l213_21 = (_zz_when_L2Sram_l213 == 5'h15);
  assign when_L2Sram_l216_21 = (_zz_when_L2Sram_l216 == 5'h15);
  assign when_L2Sram_l210_22 = (_zz_when_L2Sram_l210 == 5'h16);
  assign when_L2Sram_l213_22 = (_zz_when_L2Sram_l213 == 5'h16);
  assign when_L2Sram_l216_22 = (_zz_when_L2Sram_l216 == 5'h16);
  assign when_L2Sram_l210_23 = (_zz_when_L2Sram_l210 == 5'h17);
  assign when_L2Sram_l213_23 = (_zz_when_L2Sram_l213 == 5'h17);
  assign when_L2Sram_l216_23 = (_zz_when_L2Sram_l216 == 5'h17);
  assign when_L2Sram_l210_24 = (_zz_when_L2Sram_l210 == 5'h18);
  assign when_L2Sram_l213_24 = (_zz_when_L2Sram_l213 == 5'h18);
  assign when_L2Sram_l216_24 = (_zz_when_L2Sram_l216 == 5'h18);
  assign when_L2Sram_l210_25 = (_zz_when_L2Sram_l210 == 5'h19);
  assign when_L2Sram_l213_25 = (_zz_when_L2Sram_l213 == 5'h19);
  assign when_L2Sram_l216_25 = (_zz_when_L2Sram_l216 == 5'h19);
  assign when_L2Sram_l210_26 = (_zz_when_L2Sram_l210 == 5'h1a);
  assign when_L2Sram_l213_26 = (_zz_when_L2Sram_l213 == 5'h1a);
  assign when_L2Sram_l216_26 = (_zz_when_L2Sram_l216 == 5'h1a);
  assign when_L2Sram_l210_27 = (_zz_when_L2Sram_l210 == 5'h1b);
  assign when_L2Sram_l213_27 = (_zz_when_L2Sram_l213 == 5'h1b);
  assign when_L2Sram_l216_27 = (_zz_when_L2Sram_l216 == 5'h1b);
  assign when_L2Sram_l210_28 = (_zz_when_L2Sram_l210 == 5'h1c);
  assign when_L2Sram_l213_28 = (_zz_when_L2Sram_l213 == 5'h1c);
  assign when_L2Sram_l216_28 = (_zz_when_L2Sram_l216 == 5'h1c);
  assign when_L2Sram_l210_29 = (_zz_when_L2Sram_l210 == 5'h1d);
  assign when_L2Sram_l213_29 = (_zz_when_L2Sram_l213 == 5'h1d);
  assign when_L2Sram_l216_29 = (_zz_when_L2Sram_l216 == 5'h1d);
  assign when_L2Sram_l210_30 = (_zz_when_L2Sram_l210 == 5'h1e);
  assign when_L2Sram_l213_30 = (_zz_when_L2Sram_l213 == 5'h1e);
  assign when_L2Sram_l216_30 = (_zz_when_L2Sram_l216 == 5'h1e);
  assign when_L2Sram_l210_31 = (_zz_when_L2Sram_l210 == 5'h1f);
  assign when_L2Sram_l213_31 = (_zz_when_L2Sram_l213 == 5'h1f);
  assign when_L2Sram_l216_31 = (_zz_when_L2Sram_l216 == 5'h1f);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      banks_0_rvStarveCtr <= 8'h0;
      banks_1_rvStarveCtr <= 8'h0;
      banks_2_rvStarveCtr <= 8'h0;
      banks_3_rvStarveCtr <= 8'h0;
      banks_4_rvStarveCtr <= 8'h0;
      banks_5_rvStarveCtr <= 8'h0;
      banks_6_rvStarveCtr <= 8'h0;
      banks_7_rvStarveCtr <= 8'h0;
      banks_8_rvStarveCtr <= 8'h0;
      banks_9_rvStarveCtr <= 8'h0;
      banks_10_rvStarveCtr <= 8'h0;
      banks_11_rvStarveCtr <= 8'h0;
      banks_12_rvStarveCtr <= 8'h0;
      banks_13_rvStarveCtr <= 8'h0;
      banks_14_rvStarveCtr <= 8'h0;
      banks_15_rvStarveCtr <= 8'h0;
      banks_16_rvStarveCtr <= 8'h0;
      banks_17_rvStarveCtr <= 8'h0;
      banks_18_rvStarveCtr <= 8'h0;
      banks_19_rvStarveCtr <= 8'h0;
      banks_20_rvStarveCtr <= 8'h0;
      banks_21_rvStarveCtr <= 8'h0;
      banks_22_rvStarveCtr <= 8'h0;
      banks_23_rvStarveCtr <= 8'h0;
      banks_24_rvStarveCtr <= 8'h0;
      banks_25_rvStarveCtr <= 8'h0;
      banks_26_rvStarveCtr <= 8'h0;
      banks_27_rvStarveCtr <= 8'h0;
      banks_28_rvStarveCtr <= 8'h0;
      banks_29_rvStarveCtr <= 8'h0;
      banks_30_rvStarveCtr <= 8'h0;
      banks_31_rvStarveCtr <= 8'h0;
      _zz_when_L2Sram_l210 <= 5'h0;
      _zz_when_L2Sram_l213 <= 5'h0;
      _zz_when_L2Sram_l216 <= 5'h0;
    end else begin
      if(when_L2Sram_l106) begin
        banks_0_rvStarveCtr <= (banks_0_rvStarveCtr + 8'h01);
      end else begin
        banks_0_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_1) begin
        banks_1_rvStarveCtr <= (banks_1_rvStarveCtr + 8'h01);
      end else begin
        banks_1_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_2) begin
        banks_2_rvStarveCtr <= (banks_2_rvStarveCtr + 8'h01);
      end else begin
        banks_2_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_3) begin
        banks_3_rvStarveCtr <= (banks_3_rvStarveCtr + 8'h01);
      end else begin
        banks_3_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_4) begin
        banks_4_rvStarveCtr <= (banks_4_rvStarveCtr + 8'h01);
      end else begin
        banks_4_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_5) begin
        banks_5_rvStarveCtr <= (banks_5_rvStarveCtr + 8'h01);
      end else begin
        banks_5_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_6) begin
        banks_6_rvStarveCtr <= (banks_6_rvStarveCtr + 8'h01);
      end else begin
        banks_6_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_7) begin
        banks_7_rvStarveCtr <= (banks_7_rvStarveCtr + 8'h01);
      end else begin
        banks_7_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_8) begin
        banks_8_rvStarveCtr <= (banks_8_rvStarveCtr + 8'h01);
      end else begin
        banks_8_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_9) begin
        banks_9_rvStarveCtr <= (banks_9_rvStarveCtr + 8'h01);
      end else begin
        banks_9_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_10) begin
        banks_10_rvStarveCtr <= (banks_10_rvStarveCtr + 8'h01);
      end else begin
        banks_10_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_11) begin
        banks_11_rvStarveCtr <= (banks_11_rvStarveCtr + 8'h01);
      end else begin
        banks_11_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_12) begin
        banks_12_rvStarveCtr <= (banks_12_rvStarveCtr + 8'h01);
      end else begin
        banks_12_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_13) begin
        banks_13_rvStarveCtr <= (banks_13_rvStarveCtr + 8'h01);
      end else begin
        banks_13_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_14) begin
        banks_14_rvStarveCtr <= (banks_14_rvStarveCtr + 8'h01);
      end else begin
        banks_14_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_15) begin
        banks_15_rvStarveCtr <= (banks_15_rvStarveCtr + 8'h01);
      end else begin
        banks_15_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_16) begin
        banks_16_rvStarveCtr <= (banks_16_rvStarveCtr + 8'h01);
      end else begin
        banks_16_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_17) begin
        banks_17_rvStarveCtr <= (banks_17_rvStarveCtr + 8'h01);
      end else begin
        banks_17_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_18) begin
        banks_18_rvStarveCtr <= (banks_18_rvStarveCtr + 8'h01);
      end else begin
        banks_18_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_19) begin
        banks_19_rvStarveCtr <= (banks_19_rvStarveCtr + 8'h01);
      end else begin
        banks_19_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_20) begin
        banks_20_rvStarveCtr <= (banks_20_rvStarveCtr + 8'h01);
      end else begin
        banks_20_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_21) begin
        banks_21_rvStarveCtr <= (banks_21_rvStarveCtr + 8'h01);
      end else begin
        banks_21_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_22) begin
        banks_22_rvStarveCtr <= (banks_22_rvStarveCtr + 8'h01);
      end else begin
        banks_22_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_23) begin
        banks_23_rvStarveCtr <= (banks_23_rvStarveCtr + 8'h01);
      end else begin
        banks_23_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_24) begin
        banks_24_rvStarveCtr <= (banks_24_rvStarveCtr + 8'h01);
      end else begin
        banks_24_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_25) begin
        banks_25_rvStarveCtr <= (banks_25_rvStarveCtr + 8'h01);
      end else begin
        banks_25_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_26) begin
        banks_26_rvStarveCtr <= (banks_26_rvStarveCtr + 8'h01);
      end else begin
        banks_26_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_27) begin
        banks_27_rvStarveCtr <= (banks_27_rvStarveCtr + 8'h01);
      end else begin
        banks_27_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_28) begin
        banks_28_rvStarveCtr <= (banks_28_rvStarveCtr + 8'h01);
      end else begin
        banks_28_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_29) begin
        banks_29_rvStarveCtr <= (banks_29_rvStarveCtr + 8'h01);
      end else begin
        banks_29_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_30) begin
        banks_30_rvStarveCtr <= (banks_30_rvStarveCtr + 8'h01);
      end else begin
        banks_30_rvStarveCtr <= 8'h0;
      end
      if(when_L2Sram_l106_31) begin
        banks_31_rvStarveCtr <= (banks_31_rvStarveCtr + 8'h01);
      end else begin
        banks_31_rvStarveCtr <= 8'h0;
      end
      _zz_when_L2Sram_l210 <= io_dmaAddr[22 : 18];
      _zz_when_L2Sram_l213 <= io_plluAddr[22 : 18];
      _zz_when_L2Sram_l216 <= io_rvAddr[22 : 18];
    end
  end


endmodule
