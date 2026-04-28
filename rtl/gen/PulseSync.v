// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : PulseSync
// Git hash  : dac6dea5634375cfbf8cb2add5311cec80cfa4c5

`timescale 1ns/1ps

module PulseSync (
  input  wire          io_pulseIn,
  output wire          io_pulseOut,
  input  wire          clk,
  input  wire          reset
);

  wire                sync_io_dout;
  (* async_reg = "true" *) reg                 toggle;
  reg                 syncPrev;

  Sync2FF sync (
    .io_din  (toggle      ), //i
    .io_dout (sync_io_dout), //o
    .clk     (clk         ), //i
    .reset   (reset       )  //i
  );
  assign io_pulseOut = (sync_io_dout ^ syncPrev);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      toggle <= 1'b0;
      syncPrev <= 1'b0;
    end else begin
      if(io_pulseIn) begin
        toggle <= (! toggle);
      end
      syncPrev <= sync_io_dout;
    end
  end


endmodule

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
