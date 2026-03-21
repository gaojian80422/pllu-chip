// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MeshInterconnect
// Git hash  : 53f3b02d0f103632b2b3296619308d791186d1d4

`timescale 1ns/1ps

module MeshInterconnect (
  input  wire          io_txValid_0_0,
  input  wire          io_txValid_0_1,
  input  wire          io_txValid_0_2,
  input  wire          io_txValid_0_3,
  input  wire          io_txValid_1_0,
  input  wire          io_txValid_1_1,
  input  wire          io_txValid_1_2,
  input  wire          io_txValid_1_3,
  input  wire          io_txValid_2_0,
  input  wire          io_txValid_2_1,
  input  wire          io_txValid_2_2,
  input  wire          io_txValid_2_3,
  input  wire          io_txValid_3_0,
  input  wire          io_txValid_3_1,
  input  wire          io_txValid_3_2,
  input  wire          io_txValid_3_3,
  input  wire [143:0]  io_txData_0_0,
  input  wire [143:0]  io_txData_0_1,
  input  wire [143:0]  io_txData_0_2,
  input  wire [143:0]  io_txData_0_3,
  input  wire [143:0]  io_txData_1_0,
  input  wire [143:0]  io_txData_1_1,
  input  wire [143:0]  io_txData_1_2,
  input  wire [143:0]  io_txData_1_3,
  input  wire [143:0]  io_txData_2_0,
  input  wire [143:0]  io_txData_2_1,
  input  wire [143:0]  io_txData_2_2,
  input  wire [143:0]  io_txData_2_3,
  input  wire [143:0]  io_txData_3_0,
  input  wire [143:0]  io_txData_3_1,
  input  wire [143:0]  io_txData_3_2,
  input  wire [143:0]  io_txData_3_3,
  output wire          io_txReady_0_0,
  output wire          io_txReady_0_1,
  output wire          io_txReady_0_2,
  output wire          io_txReady_0_3,
  output wire          io_txReady_1_0,
  output wire          io_txReady_1_1,
  output wire          io_txReady_1_2,
  output wire          io_txReady_1_3,
  output wire          io_txReady_2_0,
  output wire          io_txReady_2_1,
  output wire          io_txReady_2_2,
  output wire          io_txReady_2_3,
  output wire          io_txReady_3_0,
  output wire          io_txReady_3_1,
  output wire          io_txReady_3_2,
  output wire          io_txReady_3_3,
  output wire          io_rxValid_0_0,
  output wire          io_rxValid_0_1,
  output wire          io_rxValid_0_2,
  output wire          io_rxValid_0_3,
  output wire          io_rxValid_1_0,
  output wire          io_rxValid_1_1,
  output wire          io_rxValid_1_2,
  output wire          io_rxValid_1_3,
  output wire          io_rxValid_2_0,
  output wire          io_rxValid_2_1,
  output wire          io_rxValid_2_2,
  output wire          io_rxValid_2_3,
  output wire          io_rxValid_3_0,
  output wire          io_rxValid_3_1,
  output wire          io_rxValid_3_2,
  output wire          io_rxValid_3_3,
  output wire [143:0]  io_rxData_0_0,
  output wire [143:0]  io_rxData_0_1,
  output wire [143:0]  io_rxData_0_2,
  output wire [143:0]  io_rxData_0_3,
  output wire [143:0]  io_rxData_1_0,
  output wire [143:0]  io_rxData_1_1,
  output wire [143:0]  io_rxData_1_2,
  output wire [143:0]  io_rxData_1_3,
  output wire [143:0]  io_rxData_2_0,
  output wire [143:0]  io_rxData_2_1,
  output wire [143:0]  io_rxData_2_2,
  output wire [143:0]  io_rxData_2_3,
  output wire [143:0]  io_rxData_3_0,
  output wire [143:0]  io_rxData_3_1,
  output wire [143:0]  io_rxData_3_2,
  output wire [143:0]  io_rxData_3_3,
  input  wire          io_rxReady_0_0,
  input  wire          io_rxReady_0_1,
  input  wire          io_rxReady_0_2,
  input  wire          io_rxReady_0_3,
  input  wire          io_rxReady_1_0,
  input  wire          io_rxReady_1_1,
  input  wire          io_rxReady_1_2,
  input  wire          io_rxReady_1_3,
  input  wire          io_rxReady_2_0,
  input  wire          io_rxReady_2_1,
  input  wire          io_rxReady_2_2,
  input  wire          io_rxReady_2_3,
  input  wire          io_rxReady_3_0,
  input  wire          io_rxReady_3_1,
  input  wire          io_rxReady_3_2,
  input  wire          io_rxReady_3_3
);


  assign io_rxValid_2_0 = io_txValid_0_1;
  assign io_rxData_2_0 = io_txData_0_1;
  assign io_txReady_0_1 = io_rxReady_2_0;
  assign io_rxValid_0_1 = io_txValid_2_0;
  assign io_rxData_0_1 = io_txData_2_0;
  assign io_txReady_2_0 = io_rxReady_0_1;
  assign io_rxValid_3_0 = io_txValid_1_1;
  assign io_rxData_3_0 = io_txData_1_1;
  assign io_txReady_1_1 = io_rxReady_3_0;
  assign io_rxValid_1_1 = io_txValid_3_0;
  assign io_rxData_1_1 = io_txData_3_0;
  assign io_txReady_3_0 = io_rxReady_1_1;
  assign io_rxValid_1_3 = io_txValid_0_2;
  assign io_rxData_1_3 = io_txData_0_2;
  assign io_txReady_0_2 = io_rxReady_1_3;
  assign io_rxValid_0_2 = io_txValid_1_3;
  assign io_rxData_0_2 = io_txData_1_3;
  assign io_txReady_1_3 = io_rxReady_0_2;
  assign io_rxValid_3_3 = io_txValid_2_2;
  assign io_rxData_3_3 = io_txData_2_2;
  assign io_txReady_2_2 = io_rxReady_3_3;
  assign io_rxValid_2_2 = io_txValid_3_3;
  assign io_rxData_2_2 = io_txData_3_3;
  assign io_txReady_3_3 = io_rxReady_2_2;
  assign io_rxValid_0_0 = 1'b0;
  assign io_rxData_0_0 = 144'h0;
  assign io_txReady_0_0 = 1'b1;
  assign io_rxValid_2_1 = 1'b0;
  assign io_rxData_2_1 = 144'h0;
  assign io_txReady_2_1 = 1'b1;
  assign io_rxValid_1_0 = 1'b0;
  assign io_rxData_1_0 = 144'h0;
  assign io_txReady_1_0 = 1'b1;
  assign io_rxValid_3_1 = 1'b0;
  assign io_rxData_3_1 = 144'h0;
  assign io_txReady_3_1 = 1'b1;
  assign io_rxValid_0_3 = 1'b0;
  assign io_rxData_0_3 = 144'h0;
  assign io_txReady_0_3 = 1'b1;
  assign io_rxValid_1_2 = 1'b0;
  assign io_rxData_1_2 = 144'h0;
  assign io_txReady_1_2 = 1'b1;
  assign io_rxValid_2_3 = 1'b0;
  assign io_rxData_2_3 = 144'h0;
  assign io_txReady_2_3 = 1'b1;
  assign io_rxValid_3_2 = 1'b0;
  assign io_rxData_3_2 = 144'h0;
  assign io_txReady_3_2 = 1'b1;

endmodule
