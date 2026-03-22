// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : BarrierTree
// Git hash  : b8ff5bdd9a21195a427a3531279c7dd655f57ede

`timescale 1ns/1ps

module BarrierTree (
  input  wire [3:0]    io_arrive,
  input  wire [3:0]    io_barrierMask,
  output wire          io_released,
  output wire          io_errorTimeout,
  input  wire          io_barrierReset,
  input  wire          reset,
  input  wire          clk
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
  reg                 io_released_past_1;
  reg                 io_barrierReset_past_1;
  wire                when_BarrierTree_l89;
  reg                 io_barrierReset_past_1_1;
  wire                when_BarrierTree_l94;
  reg        [3:0]    arrivedReg_past_1;
  reg        [3:0]    arrivedReg_past_1_1;

  assign _zz_releasePipe = {releasePipe,allArrived};
  initial begin
    `ifndef SYNTHESIS
      `ifdef FORMAL
        assume(reset); // BarrierTree.scala:L85
      `else
        if(!reset) begin
          $display("ERROR "); // BarrierTree.scala:L85
        end
      `endif
    `endif
  end

  assign allArrived = ((arrivedReg & io_barrierMask) == io_barrierMask);
  assign pipeOut = releasePipe[4];
  assign io_released = releasedReg;
  assign when_BarrierTree_l57 = (|io_arrive);
  assign when_BarrierTree_l72 = (timeoutCnt == 17'h1869f);
  assign when_BarrierTree_l69 = ((activeReg && (! releasedReg)) && (! allArrived));
  assign io_errorTimeout = errorTimeoutReg;
  assign when_BarrierTree_l89 = ((io_released_past_1 && (! io_barrierReset)) && (! io_barrierReset_past_1));
  assign when_BarrierTree_l94 = ((! io_barrierReset) && (! io_barrierReset_past_1_1));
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
      if(when_BarrierTree_l89) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(io_released); // BarrierTree.scala:L90
          `else
            if(!io_released) begin
              $display("FAILURE "); // BarrierTree.scala:L90
              $finish;
            end
          `endif
        `endif
      end
      if(when_BarrierTree_l94) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(((arrivedReg_past_1 & arrivedReg) == arrivedReg_past_1_1)); // BarrierTree.scala:L95
          `else
            if(!((arrivedReg_past_1 & arrivedReg) == arrivedReg_past_1_1)) begin
              $display("FAILURE "); // BarrierTree.scala:L95
              $finish;
            end
          `endif
        `endif
      end
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((allArrived == ((arrivedReg & io_barrierMask) == io_barrierMask))); // BarrierTree.scala:L103
        `else
          if(!(allArrived == ((arrivedReg & io_barrierMask) == io_barrierMask))) begin
            $display("FAILURE "); // BarrierTree.scala:L103
            $finish;
          end
        `endif
      `endif
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((timeoutCnt <= 17'h186a0)); // BarrierTree.scala:L106
        `else
          if(!(timeoutCnt <= 17'h186a0)) begin
            $display("FAILURE "); // BarrierTree.scala:L106
            $finish;
          end
        `endif
      `endif
    end
  end

  always @(posedge clk) begin
    io_released_past_1 <= io_released;
    io_barrierReset_past_1 <= io_barrierReset;
    io_barrierReset_past_1_1 <= io_barrierReset;
  end

  always @(posedge clk) begin
    arrivedReg_past_1 <= arrivedReg;
    arrivedReg_past_1_1 <= arrivedReg;
  end


endmodule
