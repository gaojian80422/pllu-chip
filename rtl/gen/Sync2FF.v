// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : Sync2FF
// Git hash  : e9324379ed7995591df209689e3c463231fba93b

`timescale 1ns/1ps

module Sync2FF (
  input  wire          io_din,
  output wire          io_dout,
  input  wire          clk,
  input  wire          reset
);

  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 stage0;
  (* ASYNC_REG = "TRUE" *) reg                 stage1;

  assign io_dout = stage1;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      stage0 <= 1'b0;
      stage1 <= 1'b0;
    end else begin
      stage0 <= io_din;
      stage1 <= stage0;
    end
  end


endmodule
