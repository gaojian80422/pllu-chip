// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : PriorityQueue
// Git hash  : e88e72b2ff2202ab6f336e79d6f0e71a761b8d12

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
  wire                _zz_1;
  wire                _zz_2;
  wire       [14:0]   _zz_3;
  wire       [14:0]   _zz_4;
  wire                _zz_5;
  wire                _zz_6;
  wire       [14:0]   _zz_7;
  wire       [14:0]   _zz_8;
  wire                _zz_9;
  wire                _zz_10;
  wire       [14:0]   _zz_11;
  wire       [14:0]   _zz_12;
  wire                _zz_13;
  wire                _zz_14;
  wire       [14:0]   _zz_15;
  wire       [14:0]   _zz_16;
  wire                _zz_17;
  wire                _zz_18;
  wire       [14:0]   _zz_19;
  wire       [14:0]   _zz_20;
  wire                _zz_21;
  wire                _zz_22;
  wire       [14:0]   _zz_23;
  wire       [14:0]   _zz_24;
  wire                _zz_25;
  wire                _zz_26;
  wire       [14:0]   _zz_27;
  wire       [14:0]   _zz_28;
  wire                _zz_29;
  wire                _zz_30;
  wire       [14:0]   _zz_31;
  wire       [14:0]   _zz_32;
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
  assign _zz_1 = entryValues_0[15];
  assign _zz_2 = io_push_value[15];
  assign _zz_3 = entryValues_0[14 : 0];
  assign _zz_4 = io_push_value[14 : 0];
  assign _zz_5 = entryValues_1[15];
  assign _zz_6 = io_push_value[15];
  assign _zz_7 = entryValues_1[14 : 0];
  assign _zz_8 = io_push_value[14 : 0];
  assign _zz_9 = entryValues_2[15];
  assign _zz_10 = io_push_value[15];
  assign _zz_11 = entryValues_2[14 : 0];
  assign _zz_12 = io_push_value[14 : 0];
  assign _zz_13 = entryValues_3[15];
  assign _zz_14 = io_push_value[15];
  assign _zz_15 = entryValues_3[14 : 0];
  assign _zz_16 = io_push_value[14 : 0];
  assign _zz_17 = entryValues_4[15];
  assign _zz_18 = io_push_value[15];
  assign _zz_19 = entryValues_4[14 : 0];
  assign _zz_20 = io_push_value[14 : 0];
  assign _zz_21 = entryValues_5[15];
  assign _zz_22 = io_push_value[15];
  assign _zz_23 = entryValues_5[14 : 0];
  assign _zz_24 = io_push_value[14 : 0];
  assign _zz_25 = entryValues_6[15];
  assign _zz_26 = io_push_value[15];
  assign _zz_27 = entryValues_6[14 : 0];
  assign _zz_28 = io_push_value[14 : 0];
  assign _zz_29 = entryValues_7[15];
  assign _zz_30 = io_push_value[15];
  assign _zz_31 = entryValues_7[14 : 0];
  assign _zz_32 = io_push_value[14 : 0];
  always @(*) begin
    _zz_when_PriorityQueue_l91 = count;
    if(((4'b0111 < count) && ((((entryValues_7[14 : 10] == 5'h1f) && (entryValues_7[9 : 0] != 10'h0)) || ((io_push_value[14 : 10] == 5'h1f) && (io_push_value[9 : 0] != 10'h0))) ? 1'b0 : (((((! _zz_29) && _zz_30) && (! ((entryValues_7[14 : 0] == 15'h0) && (io_push_value[14 : 0] == 15'h0)))) || (((! _zz_29) && (! _zz_30)) && (_zz_32 < _zz_31))) || ((_zz_29 && _zz_30) && (_zz_31 < _zz_32)))))) begin
      _zz_when_PriorityQueue_l91 = 4'b0111;
    end
    if(((4'b0110 < count) && ((((entryValues_6[14 : 10] == 5'h1f) && (entryValues_6[9 : 0] != 10'h0)) || ((io_push_value[14 : 10] == 5'h1f) && (io_push_value[9 : 0] != 10'h0))) ? 1'b0 : (((((! _zz_25) && _zz_26) && (! ((entryValues_6[14 : 0] == 15'h0) && (io_push_value[14 : 0] == 15'h0)))) || (((! _zz_25) && (! _zz_26)) && (_zz_28 < _zz_27))) || ((_zz_25 && _zz_26) && (_zz_27 < _zz_28)))))) begin
      _zz_when_PriorityQueue_l91 = 4'b0110;
    end
    if(((4'b0101 < count) && ((((entryValues_5[14 : 10] == 5'h1f) && (entryValues_5[9 : 0] != 10'h0)) || ((io_push_value[14 : 10] == 5'h1f) && (io_push_value[9 : 0] != 10'h0))) ? 1'b0 : (((((! _zz_21) && _zz_22) && (! ((entryValues_5[14 : 0] == 15'h0) && (io_push_value[14 : 0] == 15'h0)))) || (((! _zz_21) && (! _zz_22)) && (_zz_24 < _zz_23))) || ((_zz_21 && _zz_22) && (_zz_23 < _zz_24)))))) begin
      _zz_when_PriorityQueue_l91 = 4'b0101;
    end
    if(((4'b0100 < count) && ((((entryValues_4[14 : 10] == 5'h1f) && (entryValues_4[9 : 0] != 10'h0)) || ((io_push_value[14 : 10] == 5'h1f) && (io_push_value[9 : 0] != 10'h0))) ? 1'b0 : (((((! _zz_17) && _zz_18) && (! ((entryValues_4[14 : 0] == 15'h0) && (io_push_value[14 : 0] == 15'h0)))) || (((! _zz_17) && (! _zz_18)) && (_zz_20 < _zz_19))) || ((_zz_17 && _zz_18) && (_zz_19 < _zz_20)))))) begin
      _zz_when_PriorityQueue_l91 = 4'b0100;
    end
    if(((4'b0011 < count) && ((((entryValues_3[14 : 10] == 5'h1f) && (entryValues_3[9 : 0] != 10'h0)) || ((io_push_value[14 : 10] == 5'h1f) && (io_push_value[9 : 0] != 10'h0))) ? 1'b0 : (((((! _zz_13) && _zz_14) && (! ((entryValues_3[14 : 0] == 15'h0) && (io_push_value[14 : 0] == 15'h0)))) || (((! _zz_13) && (! _zz_14)) && (_zz_16 < _zz_15))) || ((_zz_13 && _zz_14) && (_zz_15 < _zz_16)))))) begin
      _zz_when_PriorityQueue_l91 = 4'b0011;
    end
    if(((4'b0010 < count) && ((((entryValues_2[14 : 10] == 5'h1f) && (entryValues_2[9 : 0] != 10'h0)) || ((io_push_value[14 : 10] == 5'h1f) && (io_push_value[9 : 0] != 10'h0))) ? 1'b0 : (((((! _zz_9) && _zz_10) && (! ((entryValues_2[14 : 0] == 15'h0) && (io_push_value[14 : 0] == 15'h0)))) || (((! _zz_9) && (! _zz_10)) && (_zz_12 < _zz_11))) || ((_zz_9 && _zz_10) && (_zz_11 < _zz_12)))))) begin
      _zz_when_PriorityQueue_l91 = 4'b0010;
    end
    if(((4'b0001 < count) && ((((entryValues_1[14 : 10] == 5'h1f) && (entryValues_1[9 : 0] != 10'h0)) || ((io_push_value[14 : 10] == 5'h1f) && (io_push_value[9 : 0] != 10'h0))) ? 1'b0 : (((((! _zz_5) && _zz_6) && (! ((entryValues_1[14 : 0] == 15'h0) && (io_push_value[14 : 0] == 15'h0)))) || (((! _zz_5) && (! _zz_6)) && (_zz_8 < _zz_7))) || ((_zz_5 && _zz_6) && (_zz_7 < _zz_8)))))) begin
      _zz_when_PriorityQueue_l91 = 4'b0001;
    end
    if(((4'b0000 < count) && ((((entryValues_0[14 : 10] == 5'h1f) && (entryValues_0[9 : 0] != 10'h0)) || ((io_push_value[14 : 10] == 5'h1f) && (io_push_value[9 : 0] != 10'h0))) ? 1'b0 : (((((! _zz_1) && _zz_2) && (! ((entryValues_0[14 : 0] == 15'h0) && (io_push_value[14 : 0] == 15'h0)))) || (((! _zz_1) && (! _zz_2)) && (_zz_4 < _zz_3))) || ((_zz_1 && _zz_2) && (_zz_3 < _zz_4)))))) begin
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
