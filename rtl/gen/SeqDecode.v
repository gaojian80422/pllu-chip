// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : SeqDecode
// Git hash  : 88bb3a91a05eee176d8f6cd8ce4cd40cfcd3c2e3

`timescale 1ns/1ps

module SeqDecode (
  input  wire [31:0]   io_inst,
  output wire [5:0]    io_decoded_opcode,
  output wire [3:0]    io_decoded_dst,
  output wire [3:0]    io_decoded_src1,
  output wire [3:0]    io_decoded_src2,
  output wire [13:0]   io_decoded_imm,
  output wire [15:0]   io_decoded_imm16,
  output reg           io_decoded_isNop,
  output reg           io_decoded_isHalt,
  output reg           io_decoded_isReserved,
  output reg           io_decoded_regWriteEn,
  output reg  [2:0]    io_decoded_regWriteSrc,
  output reg           io_decoded_isLoadImm,
  output reg           io_decoded_isLoadL1,
  output reg           io_decoded_isStoreL1,
  output reg           io_decoded_isLoadL1R,
  output reg           io_decoded_isStoreL1R,
  output reg           io_decoded_isLoadImm16,
  output reg           io_decoded_isLoadL1V,
  output reg           io_decoded_isMove,
  output reg           io_decoded_isMacStart,
  output reg           io_decoded_isMacConfig,
  output reg           io_decoded_isVecOp,
  output reg           io_decoded_isLutExec,
  output reg           io_decoded_isReduceOp,
  output reg           io_decoded_isPqPush,
  output reg           io_decoded_isPqPop,
  output reg           io_decoded_isPqReset,
  output reg           io_decoded_isSetRoute,
  output reg           io_decoded_isSetLut,
  output reg           io_decoded_isSetPrec,
  output reg           io_decoded_isConfigMsg,
  output reg           io_decoded_isMacSetScale,
  output reg           io_decoded_isDmaReq,
  output reg           io_decoded_isDmaReq2d,
  output reg           io_decoded_isSwapBuffer,
  output reg           io_decoded_isDmaWait,
  output reg           io_decoded_isWaitDone,
  output reg           io_decoded_isWaitMsg,
  output reg           io_decoded_isBarrier,
  output reg           io_decoded_isSendMsg,
  output reg           io_decoded_isLoopStart,
  output reg           io_decoded_isLoopEnd,
  output reg           io_decoded_isBranchIf,
  output reg           io_decoded_isBranch,
  output reg           io_decoded_isAddR,
  output reg           io_decoded_isSubR,
  output reg           io_decoded_isMulR,
  output reg           io_decoded_isShlR,
  output reg           io_decoded_isShrR,
  output reg           io_decoded_isAndR,
  output reg           io_decoded_isOrR,
  output reg           io_decoded_isCmpR,
  output reg           io_decoded_isCall,
  output reg           io_decoded_isRet,
  output reg           io_decoded_isPush,
  output reg           io_decoded_isPop,
  output reg           io_decoded_isL2LoadV,
  output reg           io_decoded_isL2StoreV,
  output reg           io_decoded_isStall,
  output reg           io_decoded_isBranchInst,
  output reg           io_decoded_isAlu
);

  wire       [5:0]    opcode;
  wire       [3:0]    dst;
  wire       [3:0]    src1;
  wire       [3:0]    src2;
  wire       [13:0]   imm;
  wire       [2:0]    SRC_IMM;
  wire       [2:0]    SRC_L1;
  wire       [2:0]    SRC_VEC;
  wire       [2:0]    SRC_REG;
  wire       [2:0]    SRC_REDUCE;
  wire       [2:0]    SRC_PQ;
  wire       [2:0]    SRC_ALU;
  wire       [2:0]    SRC_IMM16;

  assign opcode = io_inst[31 : 26];
  assign dst = io_inst[25 : 22];
  assign src1 = io_inst[21 : 18];
  assign src2 = io_inst[17 : 14];
  assign imm = io_inst[13 : 0];
  assign io_decoded_opcode = opcode;
  assign io_decoded_dst = dst;
  assign io_decoded_src1 = src1;
  assign io_decoded_src2 = src2;
  assign io_decoded_imm = imm;
  assign io_decoded_imm16 = io_inst[21 : 6];
  always @(*) begin
    io_decoded_isNop = 1'b0;
    case(opcode)
      6'h0 : begin
        io_decoded_isNop = 1'b1;
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isHalt = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
        io_decoded_isHalt = 1'b1;
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
        io_decoded_isHalt = 1'b1;
      end
    endcase
  end

  always @(*) begin
    io_decoded_isReserved = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
        io_decoded_isReserved = 1'b1;
      end
    endcase
  end

  always @(*) begin
    io_decoded_regWriteEn = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h02 : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h03 : begin
      end
      6'h04 : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h05 : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h0d : begin
      end
      6'h0e : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h16 : begin
      end
      6'h17 : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h29 : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h2a : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h2b : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h2c : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h2d : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h2e : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h2f : begin
        io_decoded_regWriteEn = 1'b1;
      end
      6'h31 : begin
        io_decoded_regWriteEn = 1'b1;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_regWriteSrc = 3'b000;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
        io_decoded_regWriteSrc = SRC_IMM;
      end
      6'h02 : begin
        io_decoded_regWriteSrc = SRC_L1;
      end
      6'h03 : begin
      end
      6'h04 : begin
        io_decoded_regWriteSrc = SRC_VEC;
      end
      6'h05 : begin
        io_decoded_regWriteSrc = SRC_REG;
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
        io_decoded_regWriteSrc = SRC_REDUCE;
      end
      6'h0d : begin
      end
      6'h0e : begin
        io_decoded_regWriteSrc = SRC_PQ;
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
        io_decoded_regWriteSrc = SRC_L1;
      end
      6'h16 : begin
      end
      6'h17 : begin
        io_decoded_regWriteSrc = SRC_IMM16;
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
        io_decoded_regWriteSrc = SRC_ALU;
      end
      6'h29 : begin
        io_decoded_regWriteSrc = SRC_ALU;
      end
      6'h2a : begin
        io_decoded_regWriteSrc = SRC_ALU;
      end
      6'h2b : begin
        io_decoded_regWriteSrc = SRC_ALU;
      end
      6'h2c : begin
        io_decoded_regWriteSrc = SRC_ALU;
      end
      6'h2d : begin
        io_decoded_regWriteSrc = SRC_ALU;
      end
      6'h2e : begin
        io_decoded_regWriteSrc = SRC_ALU;
      end
      6'h2f : begin
        io_decoded_regWriteSrc = SRC_ALU;
      end
      6'h31 : begin
        io_decoded_regWriteSrc = SRC_L1;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isLoadImm = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
        io_decoded_isLoadImm = 1'b1;
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isLoadL1 = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
        io_decoded_isLoadL1 = 1'b1;
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isStoreL1 = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
        io_decoded_isStoreL1 = 1'b1;
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isLoadL1R = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
        io_decoded_isLoadL1R = 1'b1;
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isStoreL1R = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
        io_decoded_isStoreL1R = 1'b1;
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isLoadImm16 = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
        io_decoded_isLoadImm16 = 1'b1;
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isLoadL1V = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
        io_decoded_isLoadL1V = 1'b1;
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isMove = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
        io_decoded_isMove = 1'b1;
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isMacStart = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
        io_decoded_isMacStart = 1'b1;
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isMacConfig = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
        io_decoded_isMacConfig = 1'b1;
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isVecOp = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
        io_decoded_isVecOp = 1'b1;
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isLutExec = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
        io_decoded_isLutExec = 1'b1;
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isReduceOp = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
        io_decoded_isReduceOp = 1'b1;
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isPqPush = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
        io_decoded_isPqPush = 1'b1;
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isPqPop = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
        io_decoded_isPqPop = 1'b1;
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isPqReset = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
        io_decoded_isPqReset = 1'b1;
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isSetRoute = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
        io_decoded_isSetRoute = 1'b1;
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isSetLut = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
        io_decoded_isSetLut = 1'b1;
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isSetPrec = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
        io_decoded_isSetPrec = 1'b1;
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isConfigMsg = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
        io_decoded_isConfigMsg = 1'b1;
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isMacSetScale = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
        io_decoded_isMacSetScale = 1'b1;
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isDmaReq = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
        io_decoded_isDmaReq = 1'b1;
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isDmaReq2d = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
        io_decoded_isDmaReq2d = 1'b1;
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isSwapBuffer = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
        io_decoded_isSwapBuffer = 1'b1;
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isDmaWait = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
        io_decoded_isDmaWait = 1'b1;
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isWaitDone = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
        io_decoded_isWaitDone = 1'b1;
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isWaitMsg = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
        io_decoded_isWaitMsg = 1'b1;
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isBarrier = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
        io_decoded_isBarrier = 1'b1;
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isSendMsg = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
        io_decoded_isSendMsg = 1'b1;
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isLoopStart = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
        io_decoded_isLoopStart = 1'b1;
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isLoopEnd = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
        io_decoded_isLoopEnd = 1'b1;
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isBranchIf = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
        io_decoded_isBranchIf = 1'b1;
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isBranch = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
        io_decoded_isBranch = 1'b1;
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isAddR = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
        io_decoded_isAddR = 1'b1;
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isSubR = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
        io_decoded_isSubR = 1'b1;
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isMulR = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
        io_decoded_isMulR = 1'b1;
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isShlR = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
        io_decoded_isShlR = 1'b1;
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isShrR = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
        io_decoded_isShrR = 1'b1;
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isAndR = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
        io_decoded_isAndR = 1'b1;
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isOrR = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
        io_decoded_isOrR = 1'b1;
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isCmpR = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
        io_decoded_isCmpR = 1'b1;
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isCall = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
        io_decoded_isCall = 1'b1;
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isRet = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
        io_decoded_isRet = 1'b1;
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isPush = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
        io_decoded_isPush = 1'b1;
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isPop = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
        io_decoded_isPop = 1'b1;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isL2LoadV = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
        io_decoded_isL2LoadV = 1'b1;
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isL2StoreV = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
        io_decoded_isL2StoreV = 1'b1;
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isStall = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
        io_decoded_isStall = 1'b1;
      end
      6'h07 : begin
        io_decoded_isStall = 1'b1;
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
        io_decoded_isStall = 1'b1;
      end
      6'h1c : begin
        io_decoded_isStall = 1'b1;
      end
      6'h1d : begin
        io_decoded_isStall = 1'b1;
      end
      6'h1e : begin
        io_decoded_isStall = 1'b1;
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isBranchInst = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
        io_decoded_isBranchInst = 1'b1;
      end
      6'h23 : begin
        io_decoded_isBranchInst = 1'b1;
      end
      6'h24 : begin
      end
      6'h25 : begin
        io_decoded_isBranchInst = 1'b1;
      end
      6'h26 : begin
        io_decoded_isBranchInst = 1'b1;
      end
      6'h27 : begin
      end
      6'h28 : begin
      end
      6'h29 : begin
      end
      6'h2a : begin
      end
      6'h2b : begin
      end
      6'h2c : begin
      end
      6'h2d : begin
      end
      6'h2e : begin
      end
      6'h2f : begin
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_decoded_isAlu = 1'b0;
    case(opcode)
      6'h0 : begin
      end
      6'h01 : begin
      end
      6'h02 : begin
      end
      6'h03 : begin
      end
      6'h04 : begin
      end
      6'h05 : begin
      end
      6'h06 : begin
      end
      6'h07 : begin
      end
      6'h08 : begin
      end
      6'h09 : begin
      end
      6'h0a : begin
      end
      6'h0b : begin
      end
      6'h0c : begin
      end
      6'h0d : begin
      end
      6'h0e : begin
      end
      6'h0f : begin
      end
      6'h10 : begin
      end
      6'h11 : begin
      end
      6'h12 : begin
      end
      6'h13 : begin
      end
      6'h14 : begin
      end
      6'h15 : begin
      end
      6'h16 : begin
      end
      6'h17 : begin
      end
      6'h18 : begin
      end
      6'h19 : begin
      end
      6'h1a : begin
      end
      6'h1b : begin
      end
      6'h1c : begin
      end
      6'h1d : begin
      end
      6'h1e : begin
      end
      6'h1f : begin
      end
      6'h20 : begin
      end
      6'h21 : begin
      end
      6'h22 : begin
      end
      6'h23 : begin
      end
      6'h24 : begin
      end
      6'h25 : begin
      end
      6'h26 : begin
      end
      6'h27 : begin
      end
      6'h28 : begin
        io_decoded_isAlu = 1'b1;
      end
      6'h29 : begin
        io_decoded_isAlu = 1'b1;
      end
      6'h2a : begin
        io_decoded_isAlu = 1'b1;
      end
      6'h2b : begin
        io_decoded_isAlu = 1'b1;
      end
      6'h2c : begin
        io_decoded_isAlu = 1'b1;
      end
      6'h2d : begin
        io_decoded_isAlu = 1'b1;
      end
      6'h2e : begin
        io_decoded_isAlu = 1'b1;
      end
      6'h2f : begin
        io_decoded_isAlu = 1'b1;
      end
      6'h31 : begin
      end
      default : begin
      end
    endcase
  end

  assign SRC_IMM = 3'b000;
  assign SRC_L1 = 3'b001;
  assign SRC_VEC = 3'b010;
  assign SRC_REG = 3'b011;
  assign SRC_REDUCE = 3'b100;
  assign SRC_PQ = 3'b101;
  assign SRC_ALU = 3'b110;
  assign SRC_IMM16 = 3'b111;

endmodule
