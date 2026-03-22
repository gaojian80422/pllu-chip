// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : BarrierTreeSim
// Git hash  : 9aa6423c5464ace411a7c8c99f8e402e912808b9

`timescale 1ns/1ps

module BarrierTreeSim (
  input  wire [3:0]    io_arrive,
  input  wire [3:0]    io_barrierMask,
  output wire          io_released,
  output wire          io_errorTimeout,
  input  wire          io_barrierReset,
  input  wire          clk,
  input  wire          reset
);

  wire       [5:0]    _zz_releasePipe;
  reg        [3:0]    arrivedReg;
  wire                allArrived;
  reg        [4:0]    releasePipe;
  wire                pipeOut;
  reg                 releasedReg;
  reg                 activeReg;
  wire                when_BarrierTree_l57;
  reg        [16:0]   timeoutCnt;
  reg                 errorTimeoutReg;
  wire                when_BarrierTree_l72;
  wire                when_BarrierTree_l69;

  assign _zz_releasePipe = {releasePipe,allArrived};
  assign allArrived = ((arrivedReg & io_barrierMask) == io_barrierMask);
  assign pipeOut = releasePipe[4];
  assign io_released = releasedReg;
  assign when_BarrierTree_l57 = (|io_arrive);
  assign when_BarrierTree_l72 = (timeoutCnt == 17'h1869f);
  assign when_BarrierTree_l69 = ((activeReg && (! releasedReg)) && (! allArrived));
  assign io_errorTimeout = errorTimeoutReg;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      arrivedReg <= 4'b0000;
      releasePipe <= 5'h0;
      releasedReg <= 1'b0;
      activeReg <= 1'b0;
      timeoutCnt <= 17'h0;
      errorTimeoutReg <= 1'b0;
    end else begin
      if(io_barrierReset) begin
        arrivedReg <= 4'b0000;
      end else begin
        arrivedReg <= (arrivedReg | io_arrive);
      end
      if(io_barrierReset) begin
        releasePipe <= 5'h0;
      end else begin
        releasePipe <= _zz_releasePipe[4:0];
      end
      if(io_barrierReset) begin
        releasedReg <= 1'b0;
      end else begin
        if(pipeOut) begin
          releasedReg <= 1'b1;
        end
      end
      if(io_barrierReset) begin
        activeReg <= 1'b0;
      end else begin
        if(when_BarrierTree_l57) begin
          activeReg <= 1'b1;
        end
      end
      if(io_barrierReset) begin
        timeoutCnt <= 17'h0;
        errorTimeoutReg <= 1'b0;
      end else begin
        if(when_BarrierTree_l69) begin
          timeoutCnt <= (timeoutCnt + 17'h00001);
          if(when_BarrierTree_l72) begin
            errorTimeoutReg <= 1'b1;
            releasedReg <= 1'b1;
          end
        end
      end
    end
  end


endmodule
