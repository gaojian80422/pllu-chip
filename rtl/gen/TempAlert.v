// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : TempAlert
// Git hash  : 6764b6c0cfdde32d2ee12cdf7d0a255187965f2c

`timescale 1ns/1ps

module TempAlert (
  input  wire [15:0]   io_temp_adc,
  input  wire [15:0]   io_threshold,
  output wire          io_alert
);


  assign io_alert = (io_threshold <= io_temp_adc);

endmodule
