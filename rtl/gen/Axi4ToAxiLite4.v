// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : Axi4ToAxiLite4
// Git hash  : 6e7d3dc7e6cdba9f8c7f1411bcbf65ca12d7394d

`timescale 1ns/1ps

module Axi4ToAxiLite4 (
  input  wire          io_axi4_aw_valid,
  output wire          io_axi4_aw_ready,
  input  wire [31:0]   io_axi4_aw_payload_addr,
  input  wire          io_axi4_w_valid,
  output wire          io_axi4_w_ready,
  input  wire [31:0]   io_axi4_w_payload_data,
  input  wire [3:0]    io_axi4_w_payload_strb,
  output wire          io_axi4_b_valid,
  input  wire          io_axi4_b_ready,
  output wire [1:0]    io_axi4_b_payload_resp,
  input  wire          io_axi4_ar_valid,
  output wire          io_axi4_ar_ready,
  input  wire [31:0]   io_axi4_ar_payload_addr,
  output wire          io_axi4_r_valid,
  input  wire          io_axi4_r_ready,
  output wire [31:0]   io_axi4_r_payload_data,
  output wire [1:0]    io_axi4_r_payload_resp,
  output wire          io_axil_aw_valid,
  input  wire          io_axil_aw_ready,
  output wire [31:0]   io_axil_aw_payload_addr,
  output wire [2:0]    io_axil_aw_payload_prot,
  output wire          io_axil_w_valid,
  input  wire          io_axil_w_ready,
  output wire [31:0]   io_axil_w_payload_data,
  output wire [3:0]    io_axil_w_payload_strb,
  input  wire          io_axil_b_valid,
  output wire          io_axil_b_ready,
  input  wire [1:0]    io_axil_b_payload_resp,
  output wire          io_axil_ar_valid,
  input  wire          io_axil_ar_ready,
  output wire [31:0]   io_axil_ar_payload_addr,
  output wire [2:0]    io_axil_ar_payload_prot,
  input  wire          io_axil_r_valid,
  output wire          io_axil_r_ready,
  input  wire [31:0]   io_axil_r_payload_data,
  input  wire [1:0]    io_axil_r_payload_resp
);


  assign io_axil_aw_valid = io_axi4_aw_valid;
  assign io_axi4_aw_ready = io_axil_aw_ready;
  assign io_axil_aw_payload_addr = io_axi4_aw_payload_addr;
  assign io_axil_aw_payload_prot = 3'b000;
  assign io_axil_w_valid = io_axi4_w_valid;
  assign io_axi4_w_ready = io_axil_w_ready;
  assign io_axil_w_payload_data = io_axi4_w_payload_data;
  assign io_axil_w_payload_strb = io_axi4_w_payload_strb;
  assign io_axi4_b_valid = io_axil_b_valid;
  assign io_axil_b_ready = io_axi4_b_ready;
  assign io_axi4_b_payload_resp = io_axil_b_payload_resp;
  assign io_axil_ar_valid = io_axi4_ar_valid;
  assign io_axi4_ar_ready = io_axil_ar_ready;
  assign io_axil_ar_payload_addr = io_axi4_ar_payload_addr;
  assign io_axil_ar_payload_prot = 3'b000;
  assign io_axi4_r_valid = io_axil_r_valid;
  assign io_axil_r_ready = io_axi4_r_ready;
  assign io_axi4_r_payload_data = io_axil_r_payload_data;
  assign io_axi4_r_payload_resp = io_axil_r_payload_resp;

endmodule
