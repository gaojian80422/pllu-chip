// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MsgFifo
// Git hash  : b8ff5bdd9a21195a427a3531279c7dd655f57ede

`timescale 1ns/1ps

module MsgFifo (
  input  wire          io_push,
  input  wire [143:0]  io_pushData,
  input  wire          io_pop,
  output wire [143:0]  io_popData,
  output wire          io_full,
  output wire          io_empty,
  output wire [2:0]    io_count,
  input  wire          clk,
  input  wire          reset
);

  wire       [143:0]  mem_spinal_port0;
  wire       [1:0]    _zz_wrPtr;
  wire       [1:0]    _zz_rdPtr;
  reg                 _zz_1;
  reg        [1:0]    wrPtr;
  reg        [1:0]    rdPtr;
  reg        [2:0]    cnt;
  wire                when_MsgFifo_l26;
  wire                when_MsgFifo_l29;
  wire                when_MsgFifo_l32;
  wire                when_MsgFifo_l34;
  (* ram_style = "distributed" *) reg [143:0] mem [0:3];

  assign _zz_wrPtr = (wrPtr + 2'b01);
  assign _zz_rdPtr = (rdPtr + 2'b01);
  assign mem_spinal_port0 = mem[rdPtr];
  always @(posedge clk) begin
    if(_zz_1) begin
      mem[wrPtr] <= io_pushData;
    end
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(when_MsgFifo_l26) begin
      _zz_1 = 1'b1;
    end
  end

  assign io_full = (cnt == 3'b100);
  assign io_empty = (cnt == 3'b000);
  assign io_count = cnt;
  assign io_popData = mem_spinal_port0;
  assign when_MsgFifo_l26 = (io_push && (! io_full));
  assign when_MsgFifo_l29 = ((! io_pop) || io_empty);
  assign when_MsgFifo_l32 = (io_pop && (! io_empty));
  assign when_MsgFifo_l34 = ((! io_push) || io_full);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      wrPtr <= 2'b00;
      rdPtr <= 2'b00;
      cnt <= 3'b000;
    end else begin
      if(when_MsgFifo_l26) begin
        wrPtr <= ((wrPtr == 2'b11) ? 2'b00 : _zz_wrPtr);
        if(when_MsgFifo_l29) begin
          cnt <= (cnt + 3'b001);
        end
      end
      if(when_MsgFifo_l32) begin
        rdPtr <= ((rdPtr == 2'b11) ? 2'b00 : _zz_rdPtr);
        if(when_MsgFifo_l34) begin
          cnt <= (cnt - 3'b001);
        end
      end
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((cnt <= 3'b100)); // MsgFifo.scala:L38
        `else
          if(!(cnt <= 3'b100)) begin
            $display("FAILURE "); // MsgFifo.scala:L38
            $finish;
          end
        `endif
      `endif
    end
  end


endmodule
