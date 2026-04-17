// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : BarrierTreeSim
// Git hash  : 1e0de71b9f920cddfcfc5f85ce6369edba4fcb24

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
  reg        [4:0]    releasePipe;
  reg                 releasedReg;
  reg                 activeReg;
  reg        [3:0]    holdCountdown;
  wire                allArrived;
  wire                pipeOut;
  wire                selfReset;
  wire                doReset;
  wire                when_BarrierTree_l42;
  wire                when_BarrierTree_l44;
  wire                when_BarrierTree_l73;
  reg        [16:0]   timeoutCnt;
  reg                 errorTimeoutReg;
  wire                when_BarrierTree_l88;
  wire                when_BarrierTree_l85;

  assign _zz_releasePipe = {releasePipe,allArrived};
  assign allArrived = ((arrivedReg & io_barrierMask) == io_barrierMask);
  assign pipeOut = releasePipe[4];
  assign selfReset = (holdCountdown == 4'b0001);
  assign doReset = (io_barrierReset || selfReset);
  assign when_BarrierTree_l42 = (pipeOut && (! releasedReg));
  assign when_BarrierTree_l44 = (holdCountdown != 4'b0000);
  assign io_released = releasedReg;
  assign when_BarrierTree_l73 = (|io_arrive);
  assign when_BarrierTree_l88 = (timeoutCnt == 17'h1869f);
  assign when_BarrierTree_l85 = ((activeReg && (! releasedReg)) && (! allArrived));
  assign io_errorTimeout = errorTimeoutReg;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      arrivedReg <= 4'b0000;
      releasePipe <= 5'h0;
      releasedReg <= 1'b0;
      activeReg <= 1'b0;
      holdCountdown <= 4'b0000;
      timeoutCnt <= 17'h0;
      errorTimeoutReg <= 1'b0;
    end else begin
      if(io_barrierReset) begin
        holdCountdown <= 4'b0000;
      end else begin
        if(when_BarrierTree_l42) begin
          holdCountdown <= 4'b1000;
        end else begin
          if(when_BarrierTree_l44) begin
            holdCountdown <= (holdCountdown - 4'b0001);
          end
        end
      end
      if(doReset) begin
        arrivedReg <= 4'b0000;
      end else begin
        arrivedReg <= (arrivedReg | io_arrive);
      end
      if(doReset) begin
        releasePipe <= 5'h0;
      end else begin
        releasePipe <= _zz_releasePipe[4:0];
      end
      if(doReset) begin
        releasedReg <= 1'b0;
      end else begin
        if(pipeOut) begin
          releasedReg <= 1'b1;
        end
      end
      if(doReset) begin
        activeReg <= 1'b0;
      end else begin
        if(when_BarrierTree_l73) begin
          activeReg <= 1'b1;
        end
      end
      if(doReset) begin
        timeoutCnt <= 17'h0;
        errorTimeoutReg <= 1'b0;
      end else begin
        if(when_BarrierTree_l85) begin
          timeoutCnt <= (timeoutCnt + 17'h00001);
          if(when_BarrierTree_l88) begin
            errorTimeoutReg <= 1'b1;
            releasedReg <= 1'b1;
          end
        end
      end
    end
  end


endmodule
