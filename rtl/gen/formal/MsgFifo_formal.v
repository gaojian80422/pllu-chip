// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : MsgFifo
// Git hash  : 4ad90228ab436704b4b1e15c0c068edf8fbed810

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
    end
  end


  // 形式验证断言: FIFO count 永不超过 depth (4)
`ifdef FORMAL
  // 追踪是否经历过复位 (确保从已知状态开始)
  reg f_past_valid;
  initial f_past_valid = 0;
  always @(posedge clk) f_past_valid <= 1;

  // 假设第一个周期 reset 有效 (BMC 从复位态开始)
  always @(*) begin
    if (!f_past_valid) assume (reset);
  end

  always @(posedge clk) begin
    if (f_past_valid && !reset) begin
      assert (cnt <= 3'd4);
      assert (!(io_full && io_empty));
      if (io_full)  assert (cnt == 3'd4);
      if (io_empty) assert (cnt == 3'd0);
    end
  end
`endif

endmodule
