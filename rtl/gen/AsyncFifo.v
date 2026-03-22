// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : AsyncFifo
// Git hash  : 6764b6c0cfdde32d2ee12cdf7d0a255187965f2c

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
  wire       [3:0]    _zz_pushArea_wrPtrGray;
  wire       [2:0]    _zz_mem_port;
  wire       [3:0]    _zz_popArea_rdPtrGray;
  reg                 _zz_1;
  reg        [3:0]    pushArea_wrPtr;
  reg        [3:0]    pushArea_wrPtrGray;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg        [3:0]    pushArea_rdPtrGraySync0;
  (* ASYNC_REG = "TRUE" *) reg        [3:0]    pushArea_rdPtrGraySync1;
  wire                pushArea_fullFlag;
  wire                when_AsyncFifo_l74;
  wire       [3:0]    _zz_pushArea_wrPtr;
  reg        [3:0]    popArea_rdPtr;
  reg        [3:0]    popArea_rdPtrGray;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg        [3:0]    popArea_wrPtrGraySync0;
  (* ASYNC_REG = "TRUE" *) reg        [3:0]    popArea_wrPtrGraySync1;
  wire                popArea_emptyFlag;
  wire       [2:0]    _zz_io_dout;
  wire                when_AsyncFifo_l106;
  wire       [3:0]    _zz_popArea_rdPtr;
  (* ram_style = "distributed" *) reg [7:0] mem [0:7];

  assign _zz_pushArea_wrPtrGray = (_zz_pushArea_wrPtr >>> 1);
  assign _zz_popArea_rdPtrGray = (_zz_popArea_rdPtr >>> 1);
  assign _zz_mem_port = pushArea_wrPtr[2 : 0];
  always @(posedge clk) begin
    if(_zz_1) begin
      mem[_zz_mem_port] <= io_din;
    end
  end

  assign mem_spinal_port1 = mem[_zz_io_dout];
  always @(*) begin
    _zz_1 = 1'b0;
    if(when_AsyncFifo_l74) begin
      _zz_1 = 1'b1;
    end
  end

  assign pushArea_fullFlag = (((pushArea_wrPtrGray[3] != pushArea_rdPtrGraySync1[3]) && (pushArea_wrPtrGray[2] != pushArea_rdPtrGraySync1[2])) && (pushArea_wrPtrGray[1 : 0] == pushArea_rdPtrGraySync1[1 : 0]));
  assign when_AsyncFifo_l74 = (io_push && (! pushArea_fullFlag));
  assign _zz_pushArea_wrPtr = (pushArea_wrPtr + 4'b0001);
  assign io_full = pushArea_fullFlag;
  assign popArea_emptyFlag = (popArea_rdPtrGray == popArea_wrPtrGraySync1);
  assign _zz_io_dout = popArea_rdPtr[2 : 0];
  assign io_dout = mem_spinal_port1;
  assign when_AsyncFifo_l106 = (io_pop && (! popArea_emptyFlag));
  assign _zz_popArea_rdPtr = (popArea_rdPtr + 4'b0001);
  assign io_empty = popArea_emptyFlag;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      pushArea_wrPtr <= 4'b0000;
      pushArea_wrPtrGray <= 4'b0000;
      pushArea_rdPtrGraySync0 <= 4'b0000;
      pushArea_rdPtrGraySync1 <= 4'b0000;
      popArea_rdPtr <= 4'b0000;
      popArea_rdPtrGray <= 4'b0000;
      popArea_wrPtrGraySync0 <= 4'b0000;
      popArea_wrPtrGraySync1 <= 4'b0000;
    end else begin
      if(when_AsyncFifo_l74) begin
        pushArea_wrPtr <= _zz_pushArea_wrPtr;
        pushArea_wrPtrGray <= (_zz_pushArea_wrPtr ^ _zz_pushArea_wrPtrGray);
      end
      if(when_AsyncFifo_l106) begin
        popArea_rdPtr <= _zz_popArea_rdPtr;
        popArea_rdPtrGray <= (_zz_popArea_rdPtr ^ _zz_popArea_rdPtrGray);
      end
      pushArea_rdPtrGraySync0 <= popArea_rdPtrGray;
      pushArea_rdPtrGraySync1 <= pushArea_rdPtrGraySync0;
      popArea_wrPtrGraySync0 <= pushArea_wrPtrGray;
      popArea_wrPtrGraySync1 <= popArea_wrPtrGraySync0;
    end
  end


endmodule
