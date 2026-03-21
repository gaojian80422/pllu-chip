// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : PriorityQueue
// Git hash  : 379b308fce8054166c1c9d70a8a238cf180e5c5f

`timescale 1ns/1ps

module PriorityQueue (
  input  wire          io_push,
  input  wire          io_pop,
  input  wire          io_reset_k,
  input  wire [15:0]   io_push_value,
  input  wire [15:0]   io_push_index,
  input  wire [2:0]    io_k,
  output wire [15:0]   io_pop_value,
  output wire [15:0]   io_pop_index,
  output wire          io_empty,
  output wire          io_full,
  output wire          io_done,
  input  wire          clk,
  input  wire          reset
);

  wire       [3:0]    _zz_kReg;
  reg        [15:0]   entryValues_0;
  reg        [15:0]   entryValues_1;
  reg        [15:0]   entryValues_2;
  reg        [15:0]   entryValues_3;
  reg        [15:0]   entryValues_4;
  reg        [15:0]   entryValues_5;
  reg        [15:0]   entryValues_6;
  reg        [15:0]   entryValues_7;
  reg        [15:0]   entryIndices_0;
  reg        [15:0]   entryIndices_1;
  reg        [15:0]   entryIndices_2;
  reg        [15:0]   entryIndices_3;
  reg        [15:0]   entryIndices_4;
  reg        [15:0]   entryIndices_5;
  reg        [15:0]   entryIndices_6;
  reg        [15:0]   entryIndices_7;
  reg        [3:0]    count;
  reg        [3:0]    kReg;
  reg        [3:0]    _zz_when_PriorityQueue_l91;
  wire                when_PriorityQueue_l91;
  wire                when_PriorityQueue_l91_1;
  wire                when_PriorityQueue_l91_2;
  wire                when_PriorityQueue_l91_3;
  wire                when_PriorityQueue_l91_4;
  wire                when_PriorityQueue_l91_5;
  wire                when_PriorityQueue_l91_6;
  wire                when_PriorityQueue_l99;
  wire                when_PriorityQueue_l99_1;
  wire                when_PriorityQueue_l99_2;
  wire                when_PriorityQueue_l99_3;
  wire                when_PriorityQueue_l99_4;
  wire                when_PriorityQueue_l99_5;
  wire                when_PriorityQueue_l99_6;
  wire                when_PriorityQueue_l99_7;
  wire                when_PriorityQueue_l59;
  wire                when_PriorityQueue_l107;

  assign _zz_kReg = {1'd0, io_k};
  assign io_pop_value = entryValues_0;
  assign io_pop_index = entryIndices_0;
  assign io_empty = (count == 4'b0000);
  assign io_full = (kReg <= count);
  assign io_done = 1'b1;
  always @(*) begin
    _zz_when_PriorityQueue_l91 = count;
    if(((4'b0111 < count) && (io_push_value < entryValues_7))) begin
      _zz_when_PriorityQueue_l91 = 4'b0111;
    end
    if(((4'b0110 < count) && (io_push_value < entryValues_6))) begin
      _zz_when_PriorityQueue_l91 = 4'b0110;
    end
    if(((4'b0101 < count) && (io_push_value < entryValues_5))) begin
      _zz_when_PriorityQueue_l91 = 4'b0101;
    end
    if(((4'b0100 < count) && (io_push_value < entryValues_4))) begin
      _zz_when_PriorityQueue_l91 = 4'b0100;
    end
    if(((4'b0011 < count) && (io_push_value < entryValues_3))) begin
      _zz_when_PriorityQueue_l91 = 4'b0011;
    end
    if(((4'b0010 < count) && (io_push_value < entryValues_2))) begin
      _zz_when_PriorityQueue_l91 = 4'b0010;
    end
    if(((4'b0001 < count) && (io_push_value < entryValues_1))) begin
      _zz_when_PriorityQueue_l91 = 4'b0001;
    end
    if(((4'b0000 < count) && (io_push_value < entryValues_0))) begin
      _zz_when_PriorityQueue_l91 = 4'b0000;
    end
  end

  assign when_PriorityQueue_l91 = ((_zz_when_PriorityQueue_l91 < 4'b0111) && (4'b0111 <= count));
  assign when_PriorityQueue_l91_1 = ((_zz_when_PriorityQueue_l91 < 4'b0110) && (4'b0110 <= count));
  assign when_PriorityQueue_l91_2 = ((_zz_when_PriorityQueue_l91 < 4'b0101) && (4'b0101 <= count));
  assign when_PriorityQueue_l91_3 = ((_zz_when_PriorityQueue_l91 < 4'b0100) && (4'b0100 <= count));
  assign when_PriorityQueue_l91_4 = ((_zz_when_PriorityQueue_l91 < 4'b0011) && (4'b0011 <= count));
  assign when_PriorityQueue_l91_5 = ((_zz_when_PriorityQueue_l91 < 4'b0010) && (4'b0010 <= count));
  assign when_PriorityQueue_l91_6 = ((_zz_when_PriorityQueue_l91 < 4'b0001) && (4'b0001 <= count));
  assign when_PriorityQueue_l99 = (_zz_when_PriorityQueue_l91 == 4'b0000);
  assign when_PriorityQueue_l99_1 = (_zz_when_PriorityQueue_l91 == 4'b0001);
  assign when_PriorityQueue_l99_2 = (_zz_when_PriorityQueue_l91 == 4'b0010);
  assign when_PriorityQueue_l99_3 = (_zz_when_PriorityQueue_l91 == 4'b0011);
  assign when_PriorityQueue_l99_4 = (_zz_when_PriorityQueue_l91 == 4'b0100);
  assign when_PriorityQueue_l99_5 = (_zz_when_PriorityQueue_l91 == 4'b0101);
  assign when_PriorityQueue_l99_6 = (_zz_when_PriorityQueue_l91 == 4'b0110);
  assign when_PriorityQueue_l99_7 = (_zz_when_PriorityQueue_l91 == 4'b0111);
  assign when_PriorityQueue_l59 = (io_push && (! io_full));
  assign when_PriorityQueue_l107 = (io_pop && (! io_empty));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      entryValues_0 <= 16'h0;
      entryValues_1 <= 16'h0;
      entryValues_2 <= 16'h0;
      entryValues_3 <= 16'h0;
      entryValues_4 <= 16'h0;
      entryValues_5 <= 16'h0;
      entryValues_6 <= 16'h0;
      entryValues_7 <= 16'h0;
      entryIndices_0 <= 16'h0;
      entryIndices_1 <= 16'h0;
      entryIndices_2 <= 16'h0;
      entryIndices_3 <= 16'h0;
      entryIndices_4 <= 16'h0;
      entryIndices_5 <= 16'h0;
      entryIndices_6 <= 16'h0;
      entryIndices_7 <= 16'h0;
      count <= 4'b0000;
      kReg <= 4'b1000;
    end else begin
      if(io_reset_k) begin
        count <= 4'b0000;
        kReg <= (_zz_kReg + 4'b0001);
        entryValues_0 <= 16'h0;
        entryIndices_0 <= 16'h0;
        entryValues_1 <= 16'h0;
        entryIndices_1 <= 16'h0;
        entryValues_2 <= 16'h0;
        entryIndices_2 <= 16'h0;
        entryValues_3 <= 16'h0;
        entryIndices_3 <= 16'h0;
        entryValues_4 <= 16'h0;
        entryIndices_4 <= 16'h0;
        entryValues_5 <= 16'h0;
        entryIndices_5 <= 16'h0;
        entryValues_6 <= 16'h0;
        entryIndices_6 <= 16'h0;
        entryValues_7 <= 16'h0;
        entryIndices_7 <= 16'h0;
      end else begin
        if(when_PriorityQueue_l59) begin
          if(when_PriorityQueue_l91) begin
            entryValues_7 <= entryValues_6;
            entryIndices_7 <= entryIndices_6;
          end
          if(when_PriorityQueue_l91_1) begin
            entryValues_6 <= entryValues_5;
            entryIndices_6 <= entryIndices_5;
          end
          if(when_PriorityQueue_l91_2) begin
            entryValues_5 <= entryValues_4;
            entryIndices_5 <= entryIndices_4;
          end
          if(when_PriorityQueue_l91_3) begin
            entryValues_4 <= entryValues_3;
            entryIndices_4 <= entryIndices_3;
          end
          if(when_PriorityQueue_l91_4) begin
            entryValues_3 <= entryValues_2;
            entryIndices_3 <= entryIndices_2;
          end
          if(when_PriorityQueue_l91_5) begin
            entryValues_2 <= entryValues_1;
            entryIndices_2 <= entryIndices_1;
          end
          if(when_PriorityQueue_l91_6) begin
            entryValues_1 <= entryValues_0;
            entryIndices_1 <= entryIndices_0;
          end
          if(when_PriorityQueue_l99) begin
            entryValues_0 <= io_push_value;
            entryIndices_0 <= io_push_index;
          end
          if(when_PriorityQueue_l99_1) begin
            entryValues_1 <= io_push_value;
            entryIndices_1 <= io_push_index;
          end
          if(when_PriorityQueue_l99_2) begin
            entryValues_2 <= io_push_value;
            entryIndices_2 <= io_push_index;
          end
          if(when_PriorityQueue_l99_3) begin
            entryValues_3 <= io_push_value;
            entryIndices_3 <= io_push_index;
          end
          if(when_PriorityQueue_l99_4) begin
            entryValues_4 <= io_push_value;
            entryIndices_4 <= io_push_index;
          end
          if(when_PriorityQueue_l99_5) begin
            entryValues_5 <= io_push_value;
            entryIndices_5 <= io_push_index;
          end
          if(when_PriorityQueue_l99_6) begin
            entryValues_6 <= io_push_value;
            entryIndices_6 <= io_push_index;
          end
          if(when_PriorityQueue_l99_7) begin
            entryValues_7 <= io_push_value;
            entryIndices_7 <= io_push_index;
          end
          count <= (count + 4'b0001);
        end else begin
          if(when_PriorityQueue_l107) begin
            entryValues_0 <= entryValues_1;
            entryIndices_0 <= entryIndices_1;
            entryValues_1 <= entryValues_2;
            entryIndices_1 <= entryIndices_2;
            entryValues_2 <= entryValues_3;
            entryIndices_2 <= entryIndices_3;
            entryValues_3 <= entryValues_4;
            entryIndices_3 <= entryIndices_4;
            entryValues_4 <= entryValues_5;
            entryIndices_4 <= entryIndices_5;
            entryValues_5 <= entryValues_6;
            entryIndices_5 <= entryIndices_6;
            entryValues_6 <= entryValues_7;
            entryIndices_6 <= entryIndices_7;
            entryValues_7 <= 16'h0;
            entryIndices_7 <= 16'h0;
            count <= (count - 4'b0001);
          end
        end
      end
    end
  end


endmodule
