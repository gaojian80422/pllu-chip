// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : AsyncFifo
// Git hash  : 43a05bdd98d63eccfabb4c472a4803e1544f7ba1

`timescale 1ns/1ps

module AsyncFifo (
  input  wire          io_push,
  input  wire [7:0]    io_din,
  output wire          io_full,
  input  wire          io_pop,
  output wire [7:0]    io_dout,
  output wire          io_empty,
  input  wire          clk,
  input  wire          reset
);

  wire       [7:0]    mem_spinal_port1;
  wire       [3:0]    _zz_wrPtrGray;
  wire       [2:0]    _zz_mem_port;
  wire       [3:0]    _zz_rdPtrGray;
  reg                 _zz_1;
  reg        [3:0]    wrPtr;
  reg        [3:0]    rdPtr;
  reg        [3:0]    wrPtrGray;
  reg        [3:0]    rdPtrGray;
  (* ASYNC_REG = "TRUE" *) reg        [3:0]    rdPtrGraySync0;
  (* ASYNC_REG = "TRUE" *) reg        [3:0]    rdPtrGraySync1;
  (* ASYNC_REG = "TRUE" *) reg        [3:0]    wrPtrGraySync0;
  (* ASYNC_REG = "TRUE" *) reg        [3:0]    wrPtrGraySync1;
  wire                fullFlag;
  wire                emptyFlag;
  wire                when_AsyncFifo_l66;
  wire       [3:0]    _zz_wrPtr;
  wire       [2:0]    _zz_io_dout;
  wire                when_AsyncFifo_l76;
  wire       [3:0]    _zz_rdPtr;
  (* ram_style = "distributed" *) reg [7:0] mem [0:7];

  assign _zz_wrPtrGray = (_zz_wrPtr >>> 1);
  assign _zz_rdPtrGray = (_zz_rdPtr >>> 1);
  assign _zz_mem_port = wrPtr[2 : 0];
  always @(posedge clk) begin
    if(_zz_1) begin
      mem[_zz_mem_port] <= io_din;
    end
  end

  assign mem_spinal_port1 = mem[_zz_io_dout];
  always @(*) begin
    _zz_1 = 1'b0;
    if(when_AsyncFifo_l66) begin
      _zz_1 = 1'b1;
    end
  end

  assign fullFlag = (((wrPtrGray[3] != rdPtrGraySync1[3]) && (wrPtrGray[2] != rdPtrGraySync1[2])) && (wrPtrGray[1 : 0] == rdPtrGraySync1[1 : 0]));
  assign io_full = fullFlag;
  assign emptyFlag = (rdPtrGray == wrPtrGraySync1);
  assign io_empty = emptyFlag;
  assign when_AsyncFifo_l66 = (io_push && (! fullFlag));
  assign _zz_wrPtr = (wrPtr + 4'b0001);
  assign _zz_io_dout = rdPtr[2 : 0];
  assign io_dout = mem_spinal_port1;
  assign when_AsyncFifo_l76 = (io_pop && (! emptyFlag));
  assign _zz_rdPtr = (rdPtr + 4'b0001);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      wrPtr <= 4'b0000;
      rdPtr <= 4'b0000;
      wrPtrGray <= 4'b0000;
      rdPtrGray <= 4'b0000;
      rdPtrGraySync0 <= 4'b0000;
      rdPtrGraySync1 <= 4'b0000;
      wrPtrGraySync0 <= 4'b0000;
      wrPtrGraySync1 <= 4'b0000;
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
    end
  end


endmodule
