// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : HandshakeSync
// Git hash  : 9aa6423c5464ace411a7c8c99f8e402e912808b9

`timescale 1ns/1ps

module HandshakeSync (
  input  wire          io_srcValid,
  output wire          io_srcReady,
  input  wire [7:0]    io_srcData,
  output wire          io_dstValid,
  input  wire          io_dstReady,
  output wire [7:0]    io_dstData,
  input  wire          clk,
  input  wire          reset
);

  wire                ackSync_io_dout;
  wire                reqSync_io_dout;
  reg                 srcReq;
  (* async_reg = "true" *) reg        [7:0]    srcHold;
  wire                srcIdle;
  wire                when_HandshakeSync_l33;
  wire                when_HandshakeSync_l36;
  reg                 dstAck;
  (* async_reg = "true" *) reg        [7:0]    dstDataReg;
  wire                when_HandshakeSync_l50;
  wire                when_HandshakeSync_l55;

  Sync2FF ackSync (
    .io_din  (dstAck         ), //i
    .io_dout (ackSync_io_dout), //o
    .clk     (clk            ), //i
    .reset   (reset          )  //i
  );
  Sync2FF reqSync (
    .io_din  (srcReq         ), //i
    .io_dout (reqSync_io_dout), //o
    .clk     (clk            ), //i
    .reset   (reset          )  //i
  );
  assign srcIdle = ((! srcReq) && (! ackSync_io_dout));
  assign io_srcReady = srcIdle;
  assign when_HandshakeSync_l33 = (srcIdle && io_srcValid);
  assign when_HandshakeSync_l36 = (srcReq && ackSync_io_dout);
  assign when_HandshakeSync_l50 = (reqSync_io_dout && (! dstAck));
  assign when_HandshakeSync_l55 = (dstAck && io_dstReady);
  assign io_dstValid = dstAck;
  assign io_dstData = dstDataReg;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      srcReq <= 1'b0;
      srcHold <= 8'h0;
      dstAck <= 1'b0;
      dstDataReg <= 8'h0;
    end else begin
      if(when_HandshakeSync_l33) begin
        srcReq <= 1'b1;
        srcHold <= io_srcData;
      end else begin
        if(when_HandshakeSync_l36) begin
          srcReq <= 1'b0;
        end
      end
      if(when_HandshakeSync_l50) begin
        dstDataReg <= srcHold;
        dstAck <= 1'b1;
      end else begin
        if(when_HandshakeSync_l55) begin
          dstAck <= 1'b0;
        end
      end
    end
  end


endmodule

//Sync2FF_1 replaced by Sync2FF

module Sync2FF (
  input  wire          io_din,
  output wire          io_dout,
  input  wire          clk,
  input  wire          reset
);

  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 stage0;
  (* ASYNC_REG = "TRUE" *) reg                 stage1;

  assign io_dout = stage1;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      stage0 <= 1'b0;
      stage1 <= 1'b0;
    end else begin
      stage0 <= io_din;
      stage1 <= stage0;
    end
  end


endmodule
