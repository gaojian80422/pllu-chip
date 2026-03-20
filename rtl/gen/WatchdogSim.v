// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : WatchdogSim
// Git hash  : 262401ba4d0b143e517336d5f8ffbd459711e8ec

`timescale 1ns/1ps

module WatchdogSim (
  input  wire          io_reload,
  output wire          io_timeout,
  input  wire          clk,
  input  wire          reset
);

  reg        [7:0]    counter;
  wire                when_Watchdog_l29;

  assign when_Watchdog_l29 = (counter != 8'h0);
  assign io_timeout = (counter == 8'h0);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      counter <= 8'hff;
    end else begin
      if(io_reload) begin
        counter <= 8'hff;
      end else begin
        if(when_Watchdog_l29) begin
          counter <= (counter - 8'h01);
        end
      end
    end
  end


endmodule
