// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : FeedbackMux
// Git hash  : 612014e9b3650ba2a7b7b6f371745732c8bfdfb4

`timescale 1ns/1ps

module FeedbackMux (
  input  wire [7:0]    io_config,
  input  wire [127:0]  io_mac_out,
  input  wire [127:0]  io_vec_out,
  input  wire [127:0]  io_lut_out,
  input  wire [127:0]  io_reduce_out,
  output wire [127:0]  io_mac_in,
  output wire [127:0]  io_vec_in,
  output wire [127:0]  io_lut_in,
  output wire [127:0]  io_reduce_in
);

  reg        [127:0]  _zz_io_mac_in;
  wire       [1:0]    _zz_io_mac_in_1;
  reg        [127:0]  _zz_io_vec_in;
  wire       [1:0]    _zz_io_vec_in_1;
  reg        [127:0]  _zz_io_lut_in;
  wire       [1:0]    _zz_io_lut_in_1;
  reg        [127:0]  _zz_io_reduce_in;
  wire       [1:0]    _zz_io_reduce_in_1;

  assign _zz_io_mac_in_1 = io_config[1 : 0];
  assign _zz_io_vec_in_1 = io_config[3 : 2];
  assign _zz_io_lut_in_1 = io_config[5 : 4];
  assign _zz_io_reduce_in_1 = io_config[7 : 6];
  always @(*) begin
    case(_zz_io_mac_in_1)
      2'b00 : _zz_io_mac_in = io_mac_out;
      2'b01 : _zz_io_mac_in = io_vec_out;
      2'b10 : _zz_io_mac_in = io_lut_out;
      default : _zz_io_mac_in = io_reduce_out;
    endcase
  end

  always @(*) begin
    case(_zz_io_vec_in_1)
      2'b00 : _zz_io_vec_in = io_mac_out;
      2'b01 : _zz_io_vec_in = io_vec_out;
      2'b10 : _zz_io_vec_in = io_lut_out;
      default : _zz_io_vec_in = io_reduce_out;
    endcase
  end

  always @(*) begin
    case(_zz_io_lut_in_1)
      2'b00 : _zz_io_lut_in = io_mac_out;
      2'b01 : _zz_io_lut_in = io_vec_out;
      2'b10 : _zz_io_lut_in = io_lut_out;
      default : _zz_io_lut_in = io_reduce_out;
    endcase
  end

  always @(*) begin
    case(_zz_io_reduce_in_1)
      2'b00 : _zz_io_reduce_in = io_mac_out;
      2'b01 : _zz_io_reduce_in = io_vec_out;
      2'b10 : _zz_io_reduce_in = io_lut_out;
      default : _zz_io_reduce_in = io_reduce_out;
    endcase
  end

  assign io_mac_in = _zz_io_mac_in;
  assign io_vec_in = _zz_io_vec_in;
  assign io_lut_in = _zz_io_lut_in;
  assign io_reduce_in = _zz_io_reduce_in;

endmodule
