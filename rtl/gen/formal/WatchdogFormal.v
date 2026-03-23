// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : WatchdogFormal
// Git hash  : b8ff5bdd9a21195a427a3531279c7dd655f57ede

`timescale 1ns/1ps

module WatchdogFormal (
  input  wire          io_reload,
  output wire          io_timeout,
  input  wire          reset,
  input  wire          clk
);

  reg        [7:0]    counter;
  wire                when_Watchdog_l29;
  wire                when_Watchdog_l47;
  wire                when_Watchdog_l48;

  initial begin
    `ifndef SYNTHESIS
      `ifdef FORMAL
        assume(reset); // Watchdog.scala:L41
      `else
        if(!reset) begin
          $display("ERROR "); // Watchdog.scala:L41
        end
      `endif
    `endif
  end

  assign when_Watchdog_l29 = (counter != 8'h0);
  assign io_timeout = (counter == 8'h0);
  assign when_Watchdog_l47 = (counter == 8'h0);
  assign when_Watchdog_l48 = (counter != 8'h0);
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
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((counter <= 8'hff)); // Watchdog.scala:L44
        `else
          if(!(counter <= 8'hff)) begin
            $display("FAILURE "); // Watchdog.scala:L44
            $finish;
          end
        `endif
      `endif
      if(when_Watchdog_l47) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(io_timeout); // Watchdog.scala:L47
          `else
            if(!io_timeout) begin
              $display("FAILURE "); // Watchdog.scala:L47
              $finish;
            end
          `endif
        `endif
      end
      if(when_Watchdog_l48) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert((! io_timeout)); // Watchdog.scala:L48
          `else
            if(!(! io_timeout)) begin
              $display("FAILURE "); // Watchdog.scala:L48
              $finish;
            end
          `endif
        `endif
      end
    end
  end


endmodule
