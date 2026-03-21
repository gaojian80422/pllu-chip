// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : Watchdog
// Git hash  : 4b09737f55d0297224ee7a1acc145ea4cf9b7411

`timescale 1ns/1ps

module Watchdog (
  input  wire          io_reload,
  output wire          io_timeout,
  input  wire          clk,
  input  wire          reset
);

  reg        [28:0]   counter;
  wire                when_Watchdog_l29;

  assign when_Watchdog_l29 = (counter != 29'h0);
  assign io_timeout = (counter == 29'h0);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      counter <= 29'h1fffffff;
    end else begin
      if(io_reload) begin
        counter <= 29'h1fffffff;
      end else begin
        if(when_Watchdog_l29) begin
          counter <= (counter - 29'h00000001);
        end
      end
    end
  end


endmodule
