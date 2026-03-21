// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : SeqLoopStack
// Git hash  : ede15e1ebefd342954fd20f5bc80857f4deb4abb

`timescale 1ns/1ps

module SeqLoopStack (
  input  wire          io_push,
  input  wire          io_pop,
  input  wire          io_decr,
  input  wire [7:0]    io_pushPc,
  input  wire [13:0]   io_pushCount,
  output reg  [7:0]    io_topPc,
  output reg  [3:0]    io_topReg,
  output wire [1:0]    io_depth,
  output wire          io_empty,
  output reg           io_overflow,
  output reg           io_regWen,
  output reg  [3:0]    io_regAddr,
  output reg  [15:0]   io_regData,
  input  wire          reset,
  input  wire          clk
);

  wire       [3:0]    _zz__zz_io_regAddr;
  reg        [7:0]    stackPc_0;
  reg        [7:0]    stackPc_1;
  reg        [7:0]    stackPc_2;
  reg        [3:0]    stackReg_0;
  reg        [3:0]    stackReg_1;
  reg        [3:0]    stackReg_2;
  reg        [1:0]    depthReg;
  wire                when_SeqLoopStack_l47;
  wire                when_SeqLoopStack_l50;
  wire                when_SeqLoopStack_l53;
  wire                when_SeqLoopStack_l63;
  wire       [3:0]    _zz_io_regAddr;
  wire                when_SeqLoopStack_l93;
  wire                when_SeqLoopStack_l109;

  assign _zz__zz_io_regAddr = {2'd0, depthReg};
  initial begin
    `ifndef SYNTHESIS
      `ifdef FORMAL
        assume(reset); // SeqLoopStack.scala:L107
      `else
        if(!reset) begin
          $display("ERROR "); // SeqLoopStack.scala:L107
        end
      `endif
    `endif
  end

  assign io_depth = depthReg;
  assign io_empty = (depthReg == 2'b00);
  always @(*) begin
    io_overflow = 1'b0;
    if(io_push) begin
      if(when_SeqLoopStack_l63) begin
        io_overflow = 1'b1;
      end
    end
  end

  always @(*) begin
    io_regWen = 1'b0;
    if(io_push) begin
      if(!when_SeqLoopStack_l63) begin
        io_regWen = 1'b1;
      end
    end else begin
      if(io_pop) begin
        if(when_SeqLoopStack_l93) begin
          io_regWen = 1'b1;
        end
      end
    end
  end

  always @(*) begin
    io_regAddr = 4'b0000;
    if(io_push) begin
      if(!when_SeqLoopStack_l63) begin
        io_regAddr = _zz_io_regAddr;
      end
    end else begin
      if(io_pop) begin
        if(when_SeqLoopStack_l93) begin
          io_regAddr = io_topReg;
        end
      end
    end
  end

  always @(*) begin
    io_regData = 16'h0;
    if(io_push) begin
      if(!when_SeqLoopStack_l63) begin
        io_regData = {2'd0, io_pushCount};
      end
    end else begin
      if(io_pop) begin
        if(when_SeqLoopStack_l93) begin
          io_regData = 16'h0;
        end
      end
    end
  end

  assign when_SeqLoopStack_l47 = (depthReg == 2'b00);
  always @(*) begin
    if(when_SeqLoopStack_l47) begin
      io_topPc = 8'h0;
    end else begin
      if(when_SeqLoopStack_l50) begin
        io_topPc = stackPc_0;
      end else begin
        if(when_SeqLoopStack_l53) begin
          io_topPc = stackPc_1;
        end else begin
          io_topPc = stackPc_2;
        end
      end
    end
  end

  always @(*) begin
    if(when_SeqLoopStack_l47) begin
      io_topReg = 4'b0000;
    end else begin
      if(when_SeqLoopStack_l50) begin
        io_topReg = stackReg_0;
      end else begin
        if(when_SeqLoopStack_l53) begin
          io_topReg = stackReg_1;
        end else begin
          io_topReg = stackReg_2;
        end
      end
    end
  end

  assign when_SeqLoopStack_l50 = (depthReg == 2'b01);
  assign when_SeqLoopStack_l53 = (depthReg == 2'b10);
  assign when_SeqLoopStack_l63 = (2'b11 <= depthReg);
  assign _zz_io_regAddr = (4'b1101 + _zz__zz_io_regAddr);
  assign when_SeqLoopStack_l93 = (2'b00 < depthReg);
  assign when_SeqLoopStack_l109 = (io_push && (2'b11 <= depthReg));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      stackPc_0 <= 8'h0;
      stackPc_1 <= 8'h0;
      stackPc_2 <= 8'h0;
      stackReg_0 <= 4'b0000;
      stackReg_1 <= 4'b0000;
      stackReg_2 <= 4'b0000;
      depthReg <= 2'b00;
    end else begin
      if(io_push) begin
        if(!when_SeqLoopStack_l63) begin
          case(depthReg)
            2'b00 : begin
              stackPc_0 <= io_pushPc;
              stackReg_0 <= _zz_io_regAddr;
            end
            2'b01 : begin
              stackPc_1 <= io_pushPc;
              stackReg_1 <= _zz_io_regAddr;
            end
            2'b10 : begin
              stackPc_2 <= io_pushPc;
              stackReg_2 <= _zz_io_regAddr;
            end
            default : begin
            end
          endcase
          depthReg <= (depthReg + 2'b01);
        end
      end else begin
        if(io_pop) begin
          if(when_SeqLoopStack_l93) begin
            depthReg <= (depthReg - 2'b01);
          end
        end
      end
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((depthReg <= 2'b11)); // SeqLoopStack.scala:L108
        `else
          if(!(depthReg <= 2'b11)) begin
            $display("FAILURE "); // SeqLoopStack.scala:L108
            $finish;
          end
        `endif
      `endif
      if(when_SeqLoopStack_l109) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(io_overflow); // SeqLoopStack.scala:L110
          `else
            if(!io_overflow) begin
              $display("FAILURE "); // SeqLoopStack.scala:L110
              $finish;
            end
          `endif
        `endif
      end
    end
  end


endmodule
