// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : AsyncFifo
// Git hash  : 0a63ca8c0c18f3bdaf89943c35cb858df8e235c9

`timescale 1ns/1ps

module AsyncFifo (
  input  wire          io_push,
  input  wire [7:0]    io_din,
  output wire          io_full,
  input  wire          io_pop,
  output wire [7:0]    io_dout,
  output wire          io_empty,
  input  wire          reset,
  input  wire          clk
);

  wire       [7:0]    mem_spinal_port1;
  wire       [2:0]    _zz_wrPtrGray;
  wire       [1:0]    _zz_mem_port;
  wire       [2:0]    _zz_rdPtrGray;
  wire       [2:0]    _zz_4;
  wire       [2:0]    _zz_5;
  wire       [2:0]    _zz_6;
  reg                 _zz_1;
  reg        [2:0]    wrPtr;
  reg        [2:0]    rdPtr;
  reg        [2:0]    wrPtrGray;
  reg        [2:0]    rdPtrGray;
  (* ASYNC_REG = "TRUE" *) reg        [2:0]    rdPtrGraySync0;
  (* ASYNC_REG = "TRUE" *) reg        [2:0]    rdPtrGraySync1;
  (* ASYNC_REG = "TRUE" *) reg        [2:0]    wrPtrGraySync0;
  (* ASYNC_REG = "TRUE" *) reg        [2:0]    wrPtrGraySync1;
  wire                fullFlag;
  wire                emptyFlag;
  wire                when_AsyncFifo_l66;
  wire       [2:0]    _zz_wrPtr;
  wire       [1:0]    _zz_io_dout;
  wire                when_AsyncFifo_l76;
  wire       [2:0]    _zz_rdPtr;
  (* ram_style = "distributed" *) reg [7:0] mem [0:3];

  assign _zz_wrPtrGray = (_zz_wrPtr >>> 1);
  assign _zz_rdPtrGray = (_zz_rdPtr >>> 1);
  assign _zz_4 = (wrPtr >>> 1);
  assign _zz_5 = (rdPtr >>> 1);
  assign _zz_6 = (wrPtr - rdPtr);
  assign _zz_mem_port = wrPtr[1 : 0];
  always @(posedge clk) begin
    if(_zz_1) begin
      mem[_zz_mem_port] <= io_din;
    end
  end

  assign mem_spinal_port1 = mem[_zz_io_dout];
  initial begin
    `ifndef SYNTHESIS
      `ifdef FORMAL
        assume(reset); // AsyncFifo.scala:L85
      `else
        if(!reset) begin
          $display("ERROR "); // AsyncFifo.scala:L85
        end
      `endif
    `endif
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(when_AsyncFifo_l66) begin
      _zz_1 = 1'b1;
    end
  end

  assign fullFlag = (((wrPtrGray[2] != rdPtrGraySync1[2]) && (wrPtrGray[1] != rdPtrGraySync1[1])) && (wrPtrGray[0 : 0] == rdPtrGraySync1[0 : 0]));
  assign io_full = fullFlag;
  assign emptyFlag = (rdPtrGray == wrPtrGraySync1);
  assign io_empty = emptyFlag;
  assign when_AsyncFifo_l66 = (io_push && (! fullFlag));
  assign _zz_wrPtr = (wrPtr + 3'b001);
  assign _zz_io_dout = rdPtr[1 : 0];
  assign io_dout = mem_spinal_port1;
  assign when_AsyncFifo_l76 = (io_pop && (! emptyFlag));
  assign _zz_rdPtr = (rdPtr + 3'b001);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      wrPtr <= 3'b000;
      rdPtr <= 3'b000;
      wrPtrGray <= 3'b000;
      rdPtrGray <= 3'b000;
      rdPtrGraySync0 <= 3'b000;
      rdPtrGraySync1 <= 3'b000;
      wrPtrGraySync0 <= 3'b000;
      wrPtrGraySync1 <= 3'b000;
    end else begin
      rdPtrGraySync0 <= rdPtrGray;
      rdPtrGraySync1 <= rdPtrGraySync0;
      wrPtrGraySync0 <= wrPtrGray;
      wrPtrGraySync1 <= wrPtrGraySync0;
      if(when_AsyncFifo_l66) begin
        wrPtr <= _zz_wrPtr;
        wrPtrGray <= (_zz_wrPtr ^ _zz_wrPtrGray);
      end
      if(when_AsyncFifo_l76) begin
        rdPtr <= _zz_rdPtr;
        rdPtrGray <= (_zz_rdPtr ^ _zz_rdPtrGray);
      end
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((wrPtrGray == (wrPtr ^ _zz_4))); // AsyncFifo.scala:L88
        `else
          if(!(wrPtrGray == (wrPtr ^ _zz_4))) begin
            $display("FAILURE "); // AsyncFifo.scala:L88
            $finish;
          end
        `endif
      `endif
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((rdPtrGray == (rdPtr ^ _zz_5))); // AsyncFifo.scala:L89
        `else
          if(!(rdPtrGray == (rdPtr ^ _zz_5))) begin
            $display("FAILURE "); // AsyncFifo.scala:L89
            $finish;
          end
        `endif
      `endif
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((_zz_6 <= 3'b100)); // AsyncFifo.scala:L91
        `else
          if(!(_zz_6 <= 3'b100)) begin
            $display("FAILURE "); // AsyncFifo.scala:L91
            $finish;
          end
        `endif
      `endif
    end
  end


endmodule
