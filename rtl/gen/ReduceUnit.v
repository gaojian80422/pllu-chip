// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : ReduceUnit
// Git hash  : 379b308fce8054166c1c9d70a8a238cf180e5c5f

`timescale 1ns/1ps

module ReduceUnit (
  input  wire          io_start,
  input  wire [2:0]    io_op,
  input  wire [3:0]    io_length,
  input  wire [127:0]  io_in_data,
  output wire          io_done,
  output wire [31:0]   io_result,
  output wire [127:0]  io_prefix_out
);

  wire       [16:0]   _zz_sumL0_0;
  wire       [15:0]   _zz_sumL0_0_1;
  wire       [16:0]   _zz_sumL0_0_2;
  wire       [15:0]   _zz_sumL0_0_3;
  wire       [16:0]   _zz_sumL0_1;
  wire       [15:0]   _zz_sumL0_1_1;
  wire       [16:0]   _zz_sumL0_1_2;
  wire       [15:0]   _zz_sumL0_1_3;
  wire       [16:0]   _zz_sumL0_2;
  wire       [15:0]   _zz_sumL0_2_1;
  wire       [16:0]   _zz_sumL0_2_2;
  wire       [15:0]   _zz_sumL0_2_3;
  wire       [16:0]   _zz_sumL0_3;
  wire       [15:0]   _zz_sumL0_3_1;
  wire       [16:0]   _zz_sumL0_3_2;
  wire       [15:0]   _zz_sumL0_3_3;
  wire       [17:0]   _zz_sumL1_0;
  wire       [17:0]   _zz_sumL1_0_1;
  wire       [17:0]   _zz_sumL1_1;
  wire       [17:0]   _zz_sumL1_1_1;
  wire       [18:0]   _zz_sumL2;
  wire       [18:0]   _zz_sumL2_1;
  wire       [16:0]   _zz_prefixVals_1;
  wire       [16:0]   _zz_prefixVals_1_1;
  wire       [15:0]   _zz_prefixVals_1_2;
  wire       [16:0]   _zz_prefixVals_1_3;
  wire       [15:0]   _zz_prefixVals_1_4;
  wire       [16:0]   _zz_prefixVals_2;
  wire       [16:0]   _zz_prefixVals_2_1;
  wire       [15:0]   _zz_prefixVals_2_2;
  wire       [16:0]   _zz_prefixVals_2_3;
  wire       [15:0]   _zz_prefixVals_2_4;
  wire       [16:0]   _zz_prefixVals_3;
  wire       [16:0]   _zz_prefixVals_3_1;
  wire       [15:0]   _zz_prefixVals_3_2;
  wire       [16:0]   _zz_prefixVals_3_3;
  wire       [15:0]   _zz_prefixVals_3_4;
  wire       [16:0]   _zz_prefixVals_4;
  wire       [16:0]   _zz_prefixVals_4_1;
  wire       [15:0]   _zz_prefixVals_4_2;
  wire       [16:0]   _zz_prefixVals_4_3;
  wire       [15:0]   _zz_prefixVals_4_4;
  wire       [16:0]   _zz_prefixVals_5;
  wire       [16:0]   _zz_prefixVals_5_1;
  wire       [15:0]   _zz_prefixVals_5_2;
  wire       [16:0]   _zz_prefixVals_5_3;
  wire       [15:0]   _zz_prefixVals_5_4;
  wire       [16:0]   _zz_prefixVals_6;
  wire       [16:0]   _zz_prefixVals_6_1;
  wire       [15:0]   _zz_prefixVals_6_2;
  wire       [16:0]   _zz_prefixVals_6_3;
  wire       [15:0]   _zz_prefixVals_6_4;
  wire       [16:0]   _zz_prefixVals_7;
  wire       [16:0]   _zz_prefixVals_7_1;
  wire       [15:0]   _zz_prefixVals_7_2;
  wire       [16:0]   _zz_prefixVals_7_3;
  wire       [15:0]   _zz_prefixVals_7_4;
  wire       [15:0]   _zz_io_result;
  wire       [15:0]   elems_0;
  wire       [15:0]   elems_1;
  wire       [15:0]   elems_2;
  wire       [15:0]   elems_3;
  wire       [15:0]   elems_4;
  wire       [15:0]   elems_5;
  wire       [15:0]   elems_6;
  wire       [15:0]   elems_7;
  wire                valid_0;
  wire                valid_1;
  wire                valid_2;
  wire                valid_3;
  wire                valid_4;
  wire                valid_5;
  wire                valid_6;
  wire                valid_7;
  wire       [15:0]   NEG_INF;
  wire       [15:0]   POS_INF;
  wire       [15:0]   maxElems_0;
  wire       [15:0]   maxElems_1;
  wire       [15:0]   maxElems_2;
  wire       [15:0]   maxElems_3;
  wire       [15:0]   maxElems_4;
  wire       [15:0]   maxElems_5;
  wire       [15:0]   maxElems_6;
  wire       [15:0]   maxElems_7;
  wire       [15:0]   minElems_0;
  wire       [15:0]   minElems_1;
  wire       [15:0]   minElems_2;
  wire       [15:0]   minElems_3;
  wire       [15:0]   minElems_4;
  wire       [15:0]   minElems_5;
  wire       [15:0]   minElems_6;
  wire       [15:0]   minElems_7;
  wire       [15:0]   maxVal0_0;
  wire       [15:0]   maxVal0_1;
  wire       [15:0]   maxVal0_2;
  wire       [15:0]   maxVal0_3;
  wire       [2:0]    maxIdx0_0;
  wire       [2:0]    maxIdx0_1;
  wire       [2:0]    maxIdx0_2;
  wire       [2:0]    maxIdx0_3;
  wire                _zz_maxVal0_0;
  wire                _zz_maxVal0_0_1;
  wire       [14:0]   _zz_maxVal0_0_2;
  wire       [14:0]   _zz_maxVal0_0_3;
  wire                _zz_maxVal0_0_4;
  wire                _zz_maxVal0_1;
  wire                _zz_maxVal0_1_1;
  wire       [14:0]   _zz_maxVal0_1_2;
  wire       [14:0]   _zz_maxVal0_1_3;
  wire                _zz_maxVal0_1_4;
  wire                _zz_maxVal0_2;
  wire                _zz_maxVal0_2_1;
  wire       [14:0]   _zz_maxVal0_2_2;
  wire       [14:0]   _zz_maxVal0_2_3;
  wire                _zz_maxVal0_2_4;
  wire                _zz_maxVal0_3;
  wire                _zz_maxVal0_3_1;
  wire       [14:0]   _zz_maxVal0_3_2;
  wire       [14:0]   _zz_maxVal0_3_3;
  wire                _zz_maxVal0_3_4;
  wire       [15:0]   maxVal1_0;
  wire       [15:0]   maxVal1_1;
  wire       [2:0]    maxIdx1_0;
  wire       [2:0]    maxIdx1_1;
  wire                _zz_maxVal1_0;
  wire                _zz_maxVal1_0_1;
  wire       [14:0]   _zz_maxVal1_0_2;
  wire       [14:0]   _zz_maxVal1_0_3;
  wire                _zz_maxVal1_0_4;
  wire                _zz_maxVal1_1;
  wire                _zz_maxVal1_1_1;
  wire       [14:0]   _zz_maxVal1_1_2;
  wire       [14:0]   _zz_maxVal1_1_3;
  wire                _zz_maxVal1_1_4;
  wire       [15:0]   maxValFinal;
  wire       [2:0]    maxIdxFinal;
  wire                _zz_maxAGtB;
  wire                _zz_maxAGtB_1;
  wire       [14:0]   _zz_maxAGtB_2;
  wire       [14:0]   _zz_maxAGtB_3;
  wire                maxAGtB;
  wire       [15:0]   minVal0_0;
  wire       [15:0]   minVal0_1;
  wire       [15:0]   minVal0_2;
  wire       [15:0]   minVal0_3;
  wire       [2:0]    minIdx0_0;
  wire       [2:0]    minIdx0_1;
  wire       [2:0]    minIdx0_2;
  wire       [2:0]    minIdx0_3;
  wire                _zz_minVal0_0;
  wire                _zz_minVal0_0_1;
  wire       [14:0]   _zz_minVal0_0_2;
  wire       [14:0]   _zz_minVal0_0_3;
  wire                _zz_minVal0_0_4;
  wire                _zz_minVal0_1;
  wire                _zz_minVal0_1_1;
  wire       [14:0]   _zz_minVal0_1_2;
  wire       [14:0]   _zz_minVal0_1_3;
  wire                _zz_minVal0_1_4;
  wire                _zz_minVal0_2;
  wire                _zz_minVal0_2_1;
  wire       [14:0]   _zz_minVal0_2_2;
  wire       [14:0]   _zz_minVal0_2_3;
  wire                _zz_minVal0_2_4;
  wire                _zz_minVal0_3;
  wire                _zz_minVal0_3_1;
  wire       [14:0]   _zz_minVal0_3_2;
  wire       [14:0]   _zz_minVal0_3_3;
  wire                _zz_minVal0_3_4;
  wire       [15:0]   minVal1_0;
  wire       [15:0]   minVal1_1;
  wire       [2:0]    minIdx1_0;
  wire       [2:0]    minIdx1_1;
  wire                _zz_minVal1_0;
  wire                _zz_minVal1_0_1;
  wire       [14:0]   _zz_minVal1_0_2;
  wire       [14:0]   _zz_minVal1_0_3;
  wire                _zz_minVal1_0_4;
  wire                _zz_minVal1_1;
  wire                _zz_minVal1_1_1;
  wire       [14:0]   _zz_minVal1_1_2;
  wire       [14:0]   _zz_minVal1_1_3;
  wire                _zz_minVal1_1_4;
  wire       [15:0]   minValFinal;
  wire       [2:0]    minIdxFinal;
  wire                _zz_minBGtA;
  wire                _zz_minBGtA_1;
  wire       [14:0]   _zz_minBGtA_2;
  wire       [14:0]   _zz_minBGtA_3;
  wire                minBGtA;
  wire       [15:0]   sumElems_0;
  wire       [15:0]   sumElems_1;
  wire       [15:0]   sumElems_2;
  wire       [15:0]   sumElems_3;
  wire       [15:0]   sumElems_4;
  wire       [15:0]   sumElems_5;
  wire       [15:0]   sumElems_6;
  wire       [15:0]   sumElems_7;
  wire       [16:0]   sumL0_0;
  wire       [16:0]   sumL0_1;
  wire       [16:0]   sumL0_2;
  wire       [16:0]   sumL0_3;
  wire       [17:0]   sumL1_0;
  wire       [17:0]   sumL1_1;
  wire       [18:0]   sumL2;
  wire       [15:0]   sumResult;
  wire       [15:0]   prefixVals_0;
  wire       [15:0]   prefixVals_1;
  wire       [15:0]   prefixVals_2;
  wire       [15:0]   prefixVals_3;
  wire       [15:0]   prefixVals_4;
  wire       [15:0]   prefixVals_5;
  wire       [15:0]   prefixVals_6;
  wire       [15:0]   prefixVals_7;
  reg        [127:0]  prefixOut;
  reg        [15:0]   resultVal;
  reg        [2:0]    resultIdx;

  assign _zz_sumL0_0_1 = sumElems_0;
  assign _zz_sumL0_0 = {1'd0, _zz_sumL0_0_1};
  assign _zz_sumL0_0_3 = sumElems_1;
  assign _zz_sumL0_0_2 = {1'd0, _zz_sumL0_0_3};
  assign _zz_sumL0_1_1 = sumElems_2;
  assign _zz_sumL0_1 = {1'd0, _zz_sumL0_1_1};
  assign _zz_sumL0_1_3 = sumElems_3;
  assign _zz_sumL0_1_2 = {1'd0, _zz_sumL0_1_3};
  assign _zz_sumL0_2_1 = sumElems_4;
  assign _zz_sumL0_2 = {1'd0, _zz_sumL0_2_1};
  assign _zz_sumL0_2_3 = sumElems_5;
  assign _zz_sumL0_2_2 = {1'd0, _zz_sumL0_2_3};
  assign _zz_sumL0_3_1 = sumElems_6;
  assign _zz_sumL0_3 = {1'd0, _zz_sumL0_3_1};
  assign _zz_sumL0_3_3 = sumElems_7;
  assign _zz_sumL0_3_2 = {1'd0, _zz_sumL0_3_3};
  assign _zz_sumL1_0 = {1'd0, sumL0_0};
  assign _zz_sumL1_0_1 = {1'd0, sumL0_1};
  assign _zz_sumL1_1 = {1'd0, sumL0_2};
  assign _zz_sumL1_1_1 = {1'd0, sumL0_3};
  assign _zz_sumL2 = {1'd0, sumL1_0};
  assign _zz_sumL2_1 = {1'd0, sumL1_1};
  assign _zz_prefixVals_1 = (_zz_prefixVals_1_1 + _zz_prefixVals_1_3);
  assign _zz_prefixVals_1_2 = prefixVals_0;
  assign _zz_prefixVals_1_1 = {1'd0, _zz_prefixVals_1_2};
  assign _zz_prefixVals_1_4 = sumElems_1;
  assign _zz_prefixVals_1_3 = {1'd0, _zz_prefixVals_1_4};
  assign _zz_prefixVals_2 = (_zz_prefixVals_2_1 + _zz_prefixVals_2_3);
  assign _zz_prefixVals_2_2 = prefixVals_1;
  assign _zz_prefixVals_2_1 = {1'd0, _zz_prefixVals_2_2};
  assign _zz_prefixVals_2_4 = sumElems_2;
  assign _zz_prefixVals_2_3 = {1'd0, _zz_prefixVals_2_4};
  assign _zz_prefixVals_3 = (_zz_prefixVals_3_1 + _zz_prefixVals_3_3);
  assign _zz_prefixVals_3_2 = prefixVals_2;
  assign _zz_prefixVals_3_1 = {1'd0, _zz_prefixVals_3_2};
  assign _zz_prefixVals_3_4 = sumElems_3;
  assign _zz_prefixVals_3_3 = {1'd0, _zz_prefixVals_3_4};
  assign _zz_prefixVals_4 = (_zz_prefixVals_4_1 + _zz_prefixVals_4_3);
  assign _zz_prefixVals_4_2 = prefixVals_3;
  assign _zz_prefixVals_4_1 = {1'd0, _zz_prefixVals_4_2};
  assign _zz_prefixVals_4_4 = sumElems_4;
  assign _zz_prefixVals_4_3 = {1'd0, _zz_prefixVals_4_4};
  assign _zz_prefixVals_5 = (_zz_prefixVals_5_1 + _zz_prefixVals_5_3);
  assign _zz_prefixVals_5_2 = prefixVals_4;
  assign _zz_prefixVals_5_1 = {1'd0, _zz_prefixVals_5_2};
  assign _zz_prefixVals_5_4 = sumElems_5;
  assign _zz_prefixVals_5_3 = {1'd0, _zz_prefixVals_5_4};
  assign _zz_prefixVals_6 = (_zz_prefixVals_6_1 + _zz_prefixVals_6_3);
  assign _zz_prefixVals_6_2 = prefixVals_5;
  assign _zz_prefixVals_6_1 = {1'd0, _zz_prefixVals_6_2};
  assign _zz_prefixVals_6_4 = sumElems_6;
  assign _zz_prefixVals_6_3 = {1'd0, _zz_prefixVals_6_4};
  assign _zz_prefixVals_7 = (_zz_prefixVals_7_1 + _zz_prefixVals_7_3);
  assign _zz_prefixVals_7_2 = prefixVals_6;
  assign _zz_prefixVals_7_1 = {1'd0, _zz_prefixVals_7_2};
  assign _zz_prefixVals_7_4 = sumElems_7;
  assign _zz_prefixVals_7_3 = {1'd0, _zz_prefixVals_7_4};
  assign _zz_io_result = {13'd0, resultIdx};
  assign elems_0 = io_in_data[15 : 0];
  assign elems_1 = io_in_data[31 : 16];
  assign elems_2 = io_in_data[47 : 32];
  assign elems_3 = io_in_data[63 : 48];
  assign elems_4 = io_in_data[79 : 64];
  assign elems_5 = io_in_data[95 : 80];
  assign elems_6 = io_in_data[111 : 96];
  assign elems_7 = io_in_data[127 : 112];
  assign valid_0 = (4'b0000 < io_length);
  assign valid_1 = (4'b0001 < io_length);
  assign valid_2 = (4'b0010 < io_length);
  assign valid_3 = (4'b0011 < io_length);
  assign valid_4 = (4'b0100 < io_length);
  assign valid_5 = (4'b0101 < io_length);
  assign valid_6 = (4'b0110 < io_length);
  assign valid_7 = (4'b0111 < io_length);
  assign NEG_INF = 16'hfc00;
  assign POS_INF = 16'h7c00;
  assign maxElems_0 = (valid_0 ? elems_0 : NEG_INF);
  assign minElems_0 = (valid_0 ? elems_0 : POS_INF);
  assign maxElems_1 = (valid_1 ? elems_1 : NEG_INF);
  assign minElems_1 = (valid_1 ? elems_1 : POS_INF);
  assign maxElems_2 = (valid_2 ? elems_2 : NEG_INF);
  assign minElems_2 = (valid_2 ? elems_2 : POS_INF);
  assign maxElems_3 = (valid_3 ? elems_3 : NEG_INF);
  assign minElems_3 = (valid_3 ? elems_3 : POS_INF);
  assign maxElems_4 = (valid_4 ? elems_4 : NEG_INF);
  assign minElems_4 = (valid_4 ? elems_4 : POS_INF);
  assign maxElems_5 = (valid_5 ? elems_5 : NEG_INF);
  assign minElems_5 = (valid_5 ? elems_5 : POS_INF);
  assign maxElems_6 = (valid_6 ? elems_6 : NEG_INF);
  assign minElems_6 = (valid_6 ? elems_6 : POS_INF);
  assign maxElems_7 = (valid_7 ? elems_7 : NEG_INF);
  assign minElems_7 = (valid_7 ? elems_7 : POS_INF);
  assign _zz_maxVal0_0 = maxElems_0[15];
  assign _zz_maxVal0_0_1 = maxElems_1[15];
  assign _zz_maxVal0_0_2 = maxElems_0[14 : 0];
  assign _zz_maxVal0_0_3 = maxElems_1[14 : 0];
  assign _zz_maxVal0_0_4 = ((((! _zz_maxVal0_0) && _zz_maxVal0_0_1) || (((! _zz_maxVal0_0) && (! _zz_maxVal0_0_1)) && (_zz_maxVal0_0_3 < _zz_maxVal0_0_2))) || ((_zz_maxVal0_0 && _zz_maxVal0_0_1) && (_zz_maxVal0_0_2 < _zz_maxVal0_0_3)));
  assign maxVal0_0 = (_zz_maxVal0_0_4 ? maxElems_0 : maxElems_1);
  assign maxIdx0_0 = (_zz_maxVal0_0_4 ? 3'b000 : 3'b001);
  assign _zz_maxVal0_1 = maxElems_2[15];
  assign _zz_maxVal0_1_1 = maxElems_3[15];
  assign _zz_maxVal0_1_2 = maxElems_2[14 : 0];
  assign _zz_maxVal0_1_3 = maxElems_3[14 : 0];
  assign _zz_maxVal0_1_4 = ((((! _zz_maxVal0_1) && _zz_maxVal0_1_1) || (((! _zz_maxVal0_1) && (! _zz_maxVal0_1_1)) && (_zz_maxVal0_1_3 < _zz_maxVal0_1_2))) || ((_zz_maxVal0_1 && _zz_maxVal0_1_1) && (_zz_maxVal0_1_2 < _zz_maxVal0_1_3)));
  assign maxVal0_1 = (_zz_maxVal0_1_4 ? maxElems_2 : maxElems_3);
  assign maxIdx0_1 = (_zz_maxVal0_1_4 ? 3'b010 : 3'b011);
  assign _zz_maxVal0_2 = maxElems_4[15];
  assign _zz_maxVal0_2_1 = maxElems_5[15];
  assign _zz_maxVal0_2_2 = maxElems_4[14 : 0];
  assign _zz_maxVal0_2_3 = maxElems_5[14 : 0];
  assign _zz_maxVal0_2_4 = ((((! _zz_maxVal0_2) && _zz_maxVal0_2_1) || (((! _zz_maxVal0_2) && (! _zz_maxVal0_2_1)) && (_zz_maxVal0_2_3 < _zz_maxVal0_2_2))) || ((_zz_maxVal0_2 && _zz_maxVal0_2_1) && (_zz_maxVal0_2_2 < _zz_maxVal0_2_3)));
  assign maxVal0_2 = (_zz_maxVal0_2_4 ? maxElems_4 : maxElems_5);
  assign maxIdx0_2 = (_zz_maxVal0_2_4 ? 3'b100 : 3'b101);
  assign _zz_maxVal0_3 = maxElems_6[15];
  assign _zz_maxVal0_3_1 = maxElems_7[15];
  assign _zz_maxVal0_3_2 = maxElems_6[14 : 0];
  assign _zz_maxVal0_3_3 = maxElems_7[14 : 0];
  assign _zz_maxVal0_3_4 = ((((! _zz_maxVal0_3) && _zz_maxVal0_3_1) || (((! _zz_maxVal0_3) && (! _zz_maxVal0_3_1)) && (_zz_maxVal0_3_3 < _zz_maxVal0_3_2))) || ((_zz_maxVal0_3 && _zz_maxVal0_3_1) && (_zz_maxVal0_3_2 < _zz_maxVal0_3_3)));
  assign maxVal0_3 = (_zz_maxVal0_3_4 ? maxElems_6 : maxElems_7);
  assign maxIdx0_3 = (_zz_maxVal0_3_4 ? 3'b110 : 3'b111);
  assign _zz_maxVal1_0 = maxVal0_0[15];
  assign _zz_maxVal1_0_1 = maxVal0_1[15];
  assign _zz_maxVal1_0_2 = maxVal0_0[14 : 0];
  assign _zz_maxVal1_0_3 = maxVal0_1[14 : 0];
  assign _zz_maxVal1_0_4 = ((((! _zz_maxVal1_0) && _zz_maxVal1_0_1) || (((! _zz_maxVal1_0) && (! _zz_maxVal1_0_1)) && (_zz_maxVal1_0_3 < _zz_maxVal1_0_2))) || ((_zz_maxVal1_0 && _zz_maxVal1_0_1) && (_zz_maxVal1_0_2 < _zz_maxVal1_0_3)));
  assign maxVal1_0 = (_zz_maxVal1_0_4 ? maxVal0_0 : maxVal0_1);
  assign maxIdx1_0 = (_zz_maxVal1_0_4 ? maxIdx0_0 : maxIdx0_1);
  assign _zz_maxVal1_1 = maxVal0_2[15];
  assign _zz_maxVal1_1_1 = maxVal0_3[15];
  assign _zz_maxVal1_1_2 = maxVal0_2[14 : 0];
  assign _zz_maxVal1_1_3 = maxVal0_3[14 : 0];
  assign _zz_maxVal1_1_4 = ((((! _zz_maxVal1_1) && _zz_maxVal1_1_1) || (((! _zz_maxVal1_1) && (! _zz_maxVal1_1_1)) && (_zz_maxVal1_1_3 < _zz_maxVal1_1_2))) || ((_zz_maxVal1_1 && _zz_maxVal1_1_1) && (_zz_maxVal1_1_2 < _zz_maxVal1_1_3)));
  assign maxVal1_1 = (_zz_maxVal1_1_4 ? maxVal0_2 : maxVal0_3);
  assign maxIdx1_1 = (_zz_maxVal1_1_4 ? maxIdx0_2 : maxIdx0_3);
  assign _zz_maxAGtB = maxVal1_0[15];
  assign _zz_maxAGtB_1 = maxVal1_1[15];
  assign _zz_maxAGtB_2 = maxVal1_0[14 : 0];
  assign _zz_maxAGtB_3 = maxVal1_1[14 : 0];
  assign maxAGtB = ((((! _zz_maxAGtB) && _zz_maxAGtB_1) || (((! _zz_maxAGtB) && (! _zz_maxAGtB_1)) && (_zz_maxAGtB_3 < _zz_maxAGtB_2))) || ((_zz_maxAGtB && _zz_maxAGtB_1) && (_zz_maxAGtB_2 < _zz_maxAGtB_3)));
  assign maxValFinal = (maxAGtB ? maxVal1_0 : maxVal1_1);
  assign maxIdxFinal = (maxAGtB ? maxIdx1_0 : maxIdx1_1);
  assign _zz_minVal0_0 = minElems_1[15];
  assign _zz_minVal0_0_1 = minElems_0[15];
  assign _zz_minVal0_0_2 = minElems_1[14 : 0];
  assign _zz_minVal0_0_3 = minElems_0[14 : 0];
  assign _zz_minVal0_0_4 = ((((! _zz_minVal0_0) && _zz_minVal0_0_1) || (((! _zz_minVal0_0) && (! _zz_minVal0_0_1)) && (_zz_minVal0_0_3 < _zz_minVal0_0_2))) || ((_zz_minVal0_0 && _zz_minVal0_0_1) && (_zz_minVal0_0_2 < _zz_minVal0_0_3)));
  assign minVal0_0 = (_zz_minVal0_0_4 ? minElems_0 : minElems_1);
  assign minIdx0_0 = (_zz_minVal0_0_4 ? 3'b000 : 3'b001);
  assign _zz_minVal0_1 = minElems_3[15];
  assign _zz_minVal0_1_1 = minElems_2[15];
  assign _zz_minVal0_1_2 = minElems_3[14 : 0];
  assign _zz_minVal0_1_3 = minElems_2[14 : 0];
  assign _zz_minVal0_1_4 = ((((! _zz_minVal0_1) && _zz_minVal0_1_1) || (((! _zz_minVal0_1) && (! _zz_minVal0_1_1)) && (_zz_minVal0_1_3 < _zz_minVal0_1_2))) || ((_zz_minVal0_1 && _zz_minVal0_1_1) && (_zz_minVal0_1_2 < _zz_minVal0_1_3)));
  assign minVal0_1 = (_zz_minVal0_1_4 ? minElems_2 : minElems_3);
  assign minIdx0_1 = (_zz_minVal0_1_4 ? 3'b010 : 3'b011);
  assign _zz_minVal0_2 = minElems_5[15];
  assign _zz_minVal0_2_1 = minElems_4[15];
  assign _zz_minVal0_2_2 = minElems_5[14 : 0];
  assign _zz_minVal0_2_3 = minElems_4[14 : 0];
  assign _zz_minVal0_2_4 = ((((! _zz_minVal0_2) && _zz_minVal0_2_1) || (((! _zz_minVal0_2) && (! _zz_minVal0_2_1)) && (_zz_minVal0_2_3 < _zz_minVal0_2_2))) || ((_zz_minVal0_2 && _zz_minVal0_2_1) && (_zz_minVal0_2_2 < _zz_minVal0_2_3)));
  assign minVal0_2 = (_zz_minVal0_2_4 ? minElems_4 : minElems_5);
  assign minIdx0_2 = (_zz_minVal0_2_4 ? 3'b100 : 3'b101);
  assign _zz_minVal0_3 = minElems_7[15];
  assign _zz_minVal0_3_1 = minElems_6[15];
  assign _zz_minVal0_3_2 = minElems_7[14 : 0];
  assign _zz_minVal0_3_3 = minElems_6[14 : 0];
  assign _zz_minVal0_3_4 = ((((! _zz_minVal0_3) && _zz_minVal0_3_1) || (((! _zz_minVal0_3) && (! _zz_minVal0_3_1)) && (_zz_minVal0_3_3 < _zz_minVal0_3_2))) || ((_zz_minVal0_3 && _zz_minVal0_3_1) && (_zz_minVal0_3_2 < _zz_minVal0_3_3)));
  assign minVal0_3 = (_zz_minVal0_3_4 ? minElems_6 : minElems_7);
  assign minIdx0_3 = (_zz_minVal0_3_4 ? 3'b110 : 3'b111);
  assign _zz_minVal1_0 = minVal0_1[15];
  assign _zz_minVal1_0_1 = minVal0_0[15];
  assign _zz_minVal1_0_2 = minVal0_1[14 : 0];
  assign _zz_minVal1_0_3 = minVal0_0[14 : 0];
  assign _zz_minVal1_0_4 = ((((! _zz_minVal1_0) && _zz_minVal1_0_1) || (((! _zz_minVal1_0) && (! _zz_minVal1_0_1)) && (_zz_minVal1_0_3 < _zz_minVal1_0_2))) || ((_zz_minVal1_0 && _zz_minVal1_0_1) && (_zz_minVal1_0_2 < _zz_minVal1_0_3)));
  assign minVal1_0 = (_zz_minVal1_0_4 ? minVal0_0 : minVal0_1);
  assign minIdx1_0 = (_zz_minVal1_0_4 ? minIdx0_0 : minIdx0_1);
  assign _zz_minVal1_1 = minVal0_3[15];
  assign _zz_minVal1_1_1 = minVal0_2[15];
  assign _zz_minVal1_1_2 = minVal0_3[14 : 0];
  assign _zz_minVal1_1_3 = minVal0_2[14 : 0];
  assign _zz_minVal1_1_4 = ((((! _zz_minVal1_1) && _zz_minVal1_1_1) || (((! _zz_minVal1_1) && (! _zz_minVal1_1_1)) && (_zz_minVal1_1_3 < _zz_minVal1_1_2))) || ((_zz_minVal1_1 && _zz_minVal1_1_1) && (_zz_minVal1_1_2 < _zz_minVal1_1_3)));
  assign minVal1_1 = (_zz_minVal1_1_4 ? minVal0_2 : minVal0_3);
  assign minIdx1_1 = (_zz_minVal1_1_4 ? minIdx0_2 : minIdx0_3);
  assign _zz_minBGtA = minVal1_1[15];
  assign _zz_minBGtA_1 = minVal1_0[15];
  assign _zz_minBGtA_2 = minVal1_1[14 : 0];
  assign _zz_minBGtA_3 = minVal1_0[14 : 0];
  assign minBGtA = ((((! _zz_minBGtA) && _zz_minBGtA_1) || (((! _zz_minBGtA) && (! _zz_minBGtA_1)) && (_zz_minBGtA_3 < _zz_minBGtA_2))) || ((_zz_minBGtA && _zz_minBGtA_1) && (_zz_minBGtA_2 < _zz_minBGtA_3)));
  assign minValFinal = (minBGtA ? minVal1_0 : minVal1_1);
  assign minIdxFinal = (minBGtA ? minIdx1_0 : minIdx1_1);
  assign sumElems_0 = (valid_0 ? elems_0 : 16'h0);
  assign sumElems_1 = (valid_1 ? elems_1 : 16'h0);
  assign sumElems_2 = (valid_2 ? elems_2 : 16'h0);
  assign sumElems_3 = (valid_3 ? elems_3 : 16'h0);
  assign sumElems_4 = (valid_4 ? elems_4 : 16'h0);
  assign sumElems_5 = (valid_5 ? elems_5 : 16'h0);
  assign sumElems_6 = (valid_6 ? elems_6 : 16'h0);
  assign sumElems_7 = (valid_7 ? elems_7 : 16'h0);
  assign sumL0_0 = (_zz_sumL0_0 + _zz_sumL0_0_2);
  assign sumL0_1 = (_zz_sumL0_1 + _zz_sumL0_1_2);
  assign sumL0_2 = (_zz_sumL0_2 + _zz_sumL0_2_2);
  assign sumL0_3 = (_zz_sumL0_3 + _zz_sumL0_3_2);
  assign sumL1_0 = (_zz_sumL1_0 + _zz_sumL1_0_1);
  assign sumL1_1 = (_zz_sumL1_1 + _zz_sumL1_1_1);
  assign sumL2 = (_zz_sumL2 + _zz_sumL2_1);
  assign sumResult = sumL2[15 : 0];
  assign prefixVals_0 = (valid_0 ? sumElems_0 : 16'h0);
  assign prefixVals_1 = (valid_1 ? _zz_prefixVals_1[15 : 0] : prefixVals_0);
  assign prefixVals_2 = (valid_2 ? _zz_prefixVals_2[15 : 0] : prefixVals_1);
  assign prefixVals_3 = (valid_3 ? _zz_prefixVals_3[15 : 0] : prefixVals_2);
  assign prefixVals_4 = (valid_4 ? _zz_prefixVals_4[15 : 0] : prefixVals_3);
  assign prefixVals_5 = (valid_5 ? _zz_prefixVals_5[15 : 0] : prefixVals_4);
  assign prefixVals_6 = (valid_6 ? _zz_prefixVals_6[15 : 0] : prefixVals_5);
  assign prefixVals_7 = (valid_7 ? _zz_prefixVals_7[15 : 0] : prefixVals_6);
  always @(*) begin
    prefixOut[15 : 0] = prefixVals_0;
    prefixOut[31 : 16] = prefixVals_1;
    prefixOut[47 : 32] = prefixVals_2;
    prefixOut[63 : 48] = prefixVals_3;
    prefixOut[79 : 64] = prefixVals_4;
    prefixOut[95 : 80] = prefixVals_5;
    prefixOut[111 : 96] = prefixVals_6;
    prefixOut[127 : 112] = prefixVals_7;
  end

  assign io_done = io_start;
  always @(*) begin
    resultVal = 16'h0;
    case(io_op)
      3'b000 : begin
        resultVal = sumResult;
      end
      3'b001 : begin
        resultVal = maxValFinal;
      end
      3'b010 : begin
        resultVal = minValFinal;
      end
      3'b011 : begin
        resultVal = maxValFinal;
      end
      3'b100 : begin
        resultVal = minValFinal;
      end
      3'b101 : begin
        resultVal = 16'h0;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    resultIdx = 3'b000;
    case(io_op)
      3'b000 : begin
        resultIdx = 3'b000;
      end
      3'b001 : begin
        resultIdx = 3'b000;
      end
      3'b010 : begin
        resultIdx = 3'b000;
      end
      3'b011 : begin
        resultIdx = maxIdxFinal;
      end
      3'b100 : begin
        resultIdx = minIdxFinal;
      end
      3'b101 : begin
        resultIdx = 3'b000;
      end
      default : begin
      end
    endcase
  end

  assign io_result = {_zz_io_result,resultVal};
  assign io_prefix_out = prefixOut;

endmodule
