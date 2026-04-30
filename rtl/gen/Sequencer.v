// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : Sequencer
// Git hash  : 612014e9b3650ba2a7b7b6f371745732c8bfdfb4

`timescale 1ns/1ps

module Sequencer (
  input  wire          io_start,
  input  wire          io_stop,
  output wire          io_halted,
  output wire          io_stalled,
  output wire [2:0]    io_stallType,
  output wire          io_errorIllegalInst,
  input  wire          io_iramWr,
  input  wire [11:0]   io_iramWrAddr,
  input  wire [31:0]   io_iramWrData,
  output wire [11:0]   io_debugPc,
  output wire [15:0]   io_debugRegs_0,
  output wire [15:0]   io_debugRegs_1,
  output wire [15:0]   io_debugRegs_2,
  output wire [15:0]   io_debugRegs_3,
  output wire [15:0]   io_debugRegs_4,
  output wire [15:0]   io_debugRegs_5,
  output wire [15:0]   io_debugRegs_6,
  output wire [15:0]   io_debugRegs_7,
  output wire [15:0]   io_debugRegs_8,
  output wire [15:0]   io_debugRegs_9,
  output wire [15:0]   io_debugRegs_10,
  output wire [15:0]   io_debugRegs_11,
  output wire [15:0]   io_debugRegs_12,
  output wire [15:0]   io_debugRegs_13,
  output wire [15:0]   io_debugRegs_14,
  output wire [15:0]   io_debugRegs_15,
  input  wire          io_debugRegWr,
  input  wire [3:0]    io_debugRegAddr,
  input  wire [15:0]   io_debugRegData,
  output reg           io_mac_start,
  output wire [1:0]    io_mac_mode,
  output wire          io_mac_accum,
  output wire          io_mac_outputMode,
  output reg  [15:0]   io_mac_weightAddr,
  output reg  [15:0]   io_mac_inputAddr,
  output reg  [13:0]   io_mac_kCount,
  output wire          io_mac_scaleLoad,
  output wire [15:0]   io_mac_scaleAddr,
  input  wire          io_mac_done,
  input  wire          io_mac_busy,
  output reg           io_vec_start,
  output reg  [3:0]    io_vec_opcode,
  output reg  [7:0]    io_vec_laneMask,
  output reg           io_vec_inputFp32,
  output reg           io_vec_outputFp32,
  output reg  [15:0]   io_vec_outAddr,
  output reg  [15:0]   io_vec_aAddr,
  output reg  [15:0]   io_vec_bAddr,
  input  wire          io_vec_done,
  input  wire          io_vec_busy,
  output reg           io_lut_exec,
  output wire          io_lut_load,
  output reg  [15:0]   io_lut_inAddr,
  output reg  [15:0]   io_lut_outAddr,
  output reg  [7:0]    io_lut_count,
  output reg           io_lut_inputFp32,
  output reg           io_lut_outputFp32,
  output wire [15:0]   io_lut_loadAddr,
  output wire [7:0]    io_lut_loadCount,
  input  wire          io_lut_done,
  output reg           io_reduce_start,
  output reg  [2:0]    io_reduce_op,
  output reg  [3:0]    io_reduce_length,
  output reg           io_reduce_fp32Accum,
  output reg           io_reduce_inputFp32,
  output reg           io_reduce_outputFp32ToL1,
  output reg  [15:0]   io_reduce_srcAddr,
  output reg  [3:0]    io_reduce_dstReg,
  input  wire [31:0]   io_reduce_result,
  input  wire          io_reduce_done,
  input  wire          io_reduce_skipRegWrite,
  output reg           io_pq_push,
  output reg           io_pq_pop,
  output reg           io_pq_reset,
  output reg  [15:0]   io_pq_pushAddr,
  output reg  [15:0]   io_pq_pushIndex,
  output reg  [2:0]    io_pq_resetK,
  input  wire [15:0]   io_pq_popValue,
  input  wire [15:0]   io_pq_popIndex,
  input  wire          io_pq_done,
  output reg           io_dma_req,
  output reg           io_dma_req2d,
  output wire          io_dma_waitDma,
  output reg           io_dma_swap,
  output reg  [19:0]   io_dma_srcOffset,
  output reg  [19:0]   io_dma_dstAddr,
  output reg  [9:0]    io_dma_length,
  output reg  [1:0]    io_dma_baseSel,
  output reg  [1:0]    io_dma_direction,
  output reg  [15:0]   io_dma_dst2dVal,
  output reg  [13:0]   io_dma_imm2d,
  input  wire          io_dma_done,
  output reg           io_l1_readWord,
  output reg           io_l1_writeWord,
  output reg           io_l1_readVec,
  output reg           io_l1_writeVec,
  output reg  [15:0]   io_l1_addr,
  output reg  [15:0]   io_l1_wdata,
  input  wire [15:0]   io_l1_rdata,
  input  wire [15:0]   io_l1_vecData,
  input  wire [127:0]  io_l1_vecRd128,
  output reg  [127:0]  io_l1_vecWr128,
  input  wire          io_l1_seqGrant,
  output wire          io_sync_waitDone,
  output reg  [3:0]    io_sync_waitDoneMask,
  output wire          io_sync_waitMsg,
  output reg  [2:0]    io_sync_waitMsgType,
  output wire          io_sync_barrier,
  output reg  [13:0]   io_sync_barrierImm,
  input  wire          io_sync_msgArrived,
  input  wire          io_sync_barrierReleased,
  input  wire [3:0]    io_sync_computeDone,
  output reg           io_msgSend_send,
  output reg  [15:0]   io_msgSend_srcAddr,
  output reg  [15:0]   io_msgSend_length,
  output reg  [5:0]    io_msgSend_target,
  output reg  [2:0]    io_msgSend_msgType,
  input  wire          io_msgSend_success,
  input  wire          io_msgSend_done,
  output reg           io_config_setRoute,
  output reg           io_config_setLut,
  output reg           io_config_setPrec,
  output reg           io_config_configMsg,
  output reg           io_config_macSetScale,
  output reg  [7:0]    io_config_routeVal,
  output reg  [15:0]   io_config_lutAddr,
  output reg  [13:0]   io_config_lutCount,
  output reg  [1:0]    io_config_precVal,
  output reg  [15:0]   io_config_msgConfig,
  output reg  [2:0]    io_config_msgEntry,
  output reg  [15:0]   io_config_scaleAddr,
  output reg           io_l2_req,
  output reg           io_l2_wr,
  output reg  [22:0]   io_l2_addr,
  output reg  [127:0]  io_l2_wrData,
  input  wire [127:0]  io_l2_rdData,
  input  wire          io_l2_done,
  input  wire          clk,
  input  wire          reset
);

  reg        [3:0]    regFile_io_raddr2;
  reg                 regFile_io_wen;
  reg        [3:0]    regFile_io_waddr;
  reg        [15:0]   regFile_io_wdata;
  reg                 loopStack_io_push;
  reg                 loopStack_io_pop;
  reg                 loopStack_io_decr;
  reg        [11:0]   loopStack_io_pushPc;
  reg        [13:0]   loopStack_io_pushCount;
  reg        [31:0]   iram_spinal_port1;
  wire       [15:0]   regFile_io_rdata1;
  wire       [15:0]   regFile_io_rdata2;
  wire       [15:0]   regFile_io_rdata3;
  wire       [15:0]   regFile_io_debugRegs_0;
  wire       [15:0]   regFile_io_debugRegs_1;
  wire       [15:0]   regFile_io_debugRegs_2;
  wire       [15:0]   regFile_io_debugRegs_3;
  wire       [15:0]   regFile_io_debugRegs_4;
  wire       [15:0]   regFile_io_debugRegs_5;
  wire       [15:0]   regFile_io_debugRegs_6;
  wire       [15:0]   regFile_io_debugRegs_7;
  wire       [15:0]   regFile_io_debugRegs_8;
  wire       [15:0]   regFile_io_debugRegs_9;
  wire       [15:0]   regFile_io_debugRegs_10;
  wire       [15:0]   regFile_io_debugRegs_11;
  wire       [15:0]   regFile_io_debugRegs_12;
  wire       [15:0]   regFile_io_debugRegs_13;
  wire       [15:0]   regFile_io_debugRegs_14;
  wire       [15:0]   regFile_io_debugRegs_15;
  wire       [11:0]   loopStack_io_topPc;
  wire       [3:0]    loopStack_io_topReg;
  wire       [1:0]    loopStack_io_depth;
  wire                loopStack_io_empty;
  wire                loopStack_io_overflow;
  wire                loopStack_io_regWen;
  wire       [3:0]    loopStack_io_regAddr;
  wire       [15:0]   loopStack_io_regData;
  wire       [5:0]    decoder_io_decoded_opcode;
  wire       [3:0]    decoder_io_decoded_dst;
  wire       [3:0]    decoder_io_decoded_src1;
  wire       [3:0]    decoder_io_decoded_src2;
  wire       [13:0]   decoder_io_decoded_imm;
  wire       [15:0]   decoder_io_decoded_imm16;
  wire                decoder_io_decoded_isNop;
  wire                decoder_io_decoded_isHalt;
  wire                decoder_io_decoded_isReserved;
  wire                decoder_io_decoded_regWriteEn;
  wire       [2:0]    decoder_io_decoded_regWriteSrc;
  wire                decoder_io_decoded_isLoadImm;
  wire                decoder_io_decoded_isLoadL1;
  wire                decoder_io_decoded_isStoreL1;
  wire                decoder_io_decoded_isLoadL1R;
  wire                decoder_io_decoded_isStoreL1R;
  wire                decoder_io_decoded_isLoadImm16;
  wire                decoder_io_decoded_isLoadL1V;
  wire                decoder_io_decoded_isMove;
  wire                decoder_io_decoded_isMacStart;
  wire                decoder_io_decoded_isMacConfig;
  wire                decoder_io_decoded_isVecOp;
  wire                decoder_io_decoded_isLutExec;
  wire                decoder_io_decoded_isReduceOp;
  wire                decoder_io_decoded_isPqPush;
  wire                decoder_io_decoded_isPqPop;
  wire                decoder_io_decoded_isPqReset;
  wire                decoder_io_decoded_isSetRoute;
  wire                decoder_io_decoded_isSetLut;
  wire                decoder_io_decoded_isSetPrec;
  wire                decoder_io_decoded_isConfigMsg;
  wire                decoder_io_decoded_isMacSetScale;
  wire                decoder_io_decoded_isDmaReq;
  wire                decoder_io_decoded_isDmaReq2d;
  wire                decoder_io_decoded_isSwapBuffer;
  wire                decoder_io_decoded_isDmaWait;
  wire                decoder_io_decoded_isWaitDone;
  wire                decoder_io_decoded_isWaitMsg;
  wire                decoder_io_decoded_isBarrier;
  wire                decoder_io_decoded_isSendMsg;
  wire                decoder_io_decoded_isLoopStart;
  wire                decoder_io_decoded_isLoopEnd;
  wire                decoder_io_decoded_isBranchIf;
  wire                decoder_io_decoded_isBranch;
  wire                decoder_io_decoded_isAddR;
  wire                decoder_io_decoded_isSubR;
  wire                decoder_io_decoded_isMulR;
  wire                decoder_io_decoded_isShlR;
  wire                decoder_io_decoded_isShrR;
  wire                decoder_io_decoded_isAndR;
  wire                decoder_io_decoded_isOrR;
  wire                decoder_io_decoded_isCmpR;
  wire                decoder_io_decoded_isCall;
  wire                decoder_io_decoded_isRet;
  wire                decoder_io_decoded_isPush;
  wire                decoder_io_decoded_isPop;
  wire                decoder_io_decoded_isL2LoadV;
  wire                decoder_io_decoded_isL2StoreV;
  wire                decoder_io_decoded_isStall;
  wire                decoder_io_decoded_isBranchInst;
  wire                decoder_io_decoded_isAlu;
  wire       [13:0]   _zz_immSext;
  wire       [31:0]   _zz_aluResult;
  wire       [15:0]   _zz_aluResult_1;
  wire       [15:0]   _zz_regWriteData;
  wire       [15:0]   _zz_regWriteData_1;
  wire       [15:0]   _zz_io_wdata;
  wire       [15:0]   _zz_io_wdata_1;
  wire       [1:0]    _zz__zz_4;
  wire       [15:0]   _zz_when_Sequencer_l668;
  wire       [15:0]   _zz__zz_io_l1_addr;
  wire       [15:0]   _zz__zz_io_l1_addr_1;
  wire       [15:0]   _zz__zz_io_l1_addr_1_1;
  wire       [15:0]   _zz__zz_io_l1_addr_2;
  wire       [15:0]   _zz__zz_io_l1_addr_2_1;
  wire       [15:0]   _zz__zz_io_l1_addr_3;
  wire       [15:0]   _zz_io_config_routeVal;
  wire       [15:0]   _zz_lastDmaWriteWordHi;
  wire       [15:0]   _zz_lastDmaWriteWordHi_1;
  wire       [9:0]    _zz_lastDmaWriteWordHi_2;
  wire       [22:0]   _zz__zz_io_l2_addr;
  wire       [22:0]   _zz__zz_io_l2_addr_1;
  wire       [15:0]   _zz__zz_io_l2_addr_2;
  wire       [22:0]   _zz__zz_io_l2_addr_3;
  wire       [15:0]   _zz__zz_io_l2_addr_4;
  wire       [22:0]   _zz_l2AddrReg;
  wire       [22:0]   _zz_l2AddrReg_1;
  wire       [15:0]   _zz_l2AddrReg_2;
  wire       [22:0]   _zz_l2AddrReg_3;
  wire       [15:0]   _zz_l2AddrReg_4;
  reg        [11:0]   _zz_pc;
  wire       [1:0]    _zz_pc_1;
  wire       [2:0]    _zz_pc_2;
  wire       [12:0]   _zz_pc_3;
  wire       [12:0]   _zz_pc_4;
  wire       [12:0]   _zz_pc_5;
  wire       [11:0]   _zz_pc_6;
  reg        [11:0]   _zz_nextPc;
  wire       [1:0]    _zz_nextPc_1;
  wire       [2:0]    _zz_nextPc_2;
  wire       [12:0]   _zz_nextPc_3;
  wire       [12:0]   _zz_nextPc_4;
  wire       [12:0]   _zz_nextPc_5;
  wire       [11:0]   _zz_nextPc_6;
  reg                 _zz_1;
  reg        [11:0]   ras_0;
  reg        [11:0]   ras_1;
  reg        [11:0]   ras_2;
  reg        [11:0]   ras_3;
  reg        [2:0]    rasPtr;
  wire                rasEmpty;
  wire                rasFull;
  reg                 running;
  reg                 haltedReg;
  reg                 errorReg;
  reg        [11:0]   pc;
  reg                 deValid;
  wire       [31:0]   fetchedInst;
  reg                 flushNext;
  reg        [2:0]    stallWait;
  reg        [3:0]    stallWaitMask;
  reg                 l1LoadPending;
  reg                 l1StorePending;
  reg                 stallRawHazardReg;
  wire                rawHazardWire;
  wire                isStalled;
  reg                 waitDmaLatched;
  reg                 waitDoneLatched;
  reg                 waitMsgLatched;
  reg                 barrierLatched;
  reg        [3:0]    dmaOutstanding;
  reg                 lastDmaWriteValid;
  reg        [15:0]   lastDmaWriteWordLo;
  reg        [15:0]   lastDmaWriteWordHi;
  reg                 l2ReqReg;
  reg                 l2WrReg;
  reg        [22:0]   l2AddrReg;
  reg        [15:0]   l2L1AddrReg;
  reg                 l2PendingL1Write;
  reg        [127:0]  l2LoadDataReg;
  reg        [127:0]  l2WrDataReg;
  reg                 l2WrDataLatched;
  reg        [15:0]   l2WrSrcAddrReg;
  reg                 l2WrReadPending;
  reg        [3:0]    l1LoadDstReg;
  reg                 l1LoadVecReg;
  reg        [15:0]   l1LoadAddrReg;
  reg                 l1LoadGrantPend;
  reg        [15:0]   l1StoreAddrReg;
  reg        [15:0]   l1StoreDataReg;
  reg                 argWritePending;
  reg        [3:0]    argWriteAddr;
  reg        [15:0]   argWriteData;
  reg        [3:0]    reduceDstReg;
  reg                 reduceIsArgOp;
  reg        [15:0]   sp;
  reg        [1:0]    macModeReg;
  reg                 macAccumReg;
  reg                 macOutputModeReg;
  reg                 wbPrevEn;
  reg        [3:0]    wbPrevAddr;
  reg        [15:0]   wbPrevData;
  wire                when_Sequencer_l281;
  reg        [11:0]   nextPc;
  wire                when_Sequencer_l293;
  wire                _zz_fetchedInst;
  wire                when_Sequencer_l303;
  wire                dmaReqExec;
  wire                when_Sequencer_l341;
  wire                when_Sequencer_l345;
  reg        [15:0]   immSext;
  wire                when_Sequencer_l351;
  wire       [15:0]   src1Val;
  wire       [15:0]   src2Val;
  wire       [15:0]   dstVal;
  wire                readsL1Direct;
  wire       [15:0]   rawReadWord1;
  wire       [15:0]   rawReadWord2;
  wire                rawInRange1;
  wire                rawInRange2;
  wire                noOtherStall;
  reg        [15:0]   aluResult;
  wire       [1:0]    switch_Sequencer_l429;
  reg        [15:0]   regWriteData;
  wire       [12:0]   branchOffset;
  reg                 branchTaken;
  reg                 loopJumpBack;
  wire                when_Sequencer_l502;
  wire                when_Sequencer_l511;
  wire                when_Sequencer_l533;
  wire                when_Sequencer_l534;
  wire                when_Sequencer_l545;
  wire                when_Sequencer_l556;
  wire                when_Sequencer_l586;
  wire                when_Sequencer_l606;
  wire       [3:0]    _zz_4;
  wire       [11:0]   _zz_ras_0;
  wire                when_Sequencer_l647;
  wire                when_Sequencer_l666;
  wire                when_Sequencer_l668;
  wire                when_Sequencer_l688;
  wire                when_Sequencer_l695;
  wire       [15:0]   _zz_io_l1_addr;
  wire       [15:0]   _zz_io_l1_addr_1;
  wire       [15:0]   _zz_io_l1_addr_2;
  wire       [15:0]   _zz_io_l1_addr_3;
  wire       [15:0]   _zz_io_l1_addr_4;
  wire       [15:0]   _zz_io_l1_addr_5;
  wire       [15:0]   _zz_sp;
  wire       [15:0]   _zz_io_l1_addr_6;
  wire                when_Sequencer_l795;
  wire                when_Sequencer_l918;
  wire       [15:0]   _zz_lastDmaWriteWordLo;
  wire       [22:0]   _zz_io_l2_addr;
  wire                when_Sequencer_l1028;
  wire                when_Sequencer_l1036;
  wire                when_Sequencer_l1041;
  wire                when_Sequencer_l1042;
  wire                when_Sequencer_l1079;
  wire                when_Sequencer_l1088;
  reg [31:0] iram [0:4095];

  assign _zz_immSext = decoder_io_decoded_imm;
  assign _zz_aluResult = ($signed(src1Val) * $signed(src2Val));
  assign _zz_aluResult_1 = (src1Val >>> decoder_io_decoded_imm[3 : 0]);
  assign _zz_regWriteData = io_reduce_result[31 : 16];
  assign _zz_regWriteData_1 = io_reduce_result[15 : 0];
  assign _zz_io_wdata = io_reduce_result[31 : 16];
  assign _zz_io_wdata_1 = io_reduce_result[15 : 0];
  assign _zz__zz_4 = rasPtr[1:0];
  assign _zz_when_Sequencer_l668 = ($signed(regFile_io_rdata2) - $signed(16'h0001));
  assign _zz__zz_io_l1_addr = (src1Val + _zz__zz_io_l1_addr_1);
  assign _zz__zz_io_l1_addr_1 = {2'd0, decoder_io_decoded_imm};
  assign _zz__zz_io_l1_addr_1_1 = ($signed(src1Val) + $signed(src2Val));
  assign _zz__zz_io_l1_addr_2 = (src1Val + _zz__zz_io_l1_addr_2_1);
  assign _zz__zz_io_l1_addr_2_1 = {2'd0, decoder_io_decoded_imm};
  assign _zz__zz_io_l1_addr_3 = ($signed(src1Val) + $signed(src2Val));
  assign _zz_io_config_routeVal = src1Val;
  assign _zz_lastDmaWriteWordHi = (_zz_lastDmaWriteWordLo + _zz_lastDmaWriteWordHi_1);
  assign _zz_lastDmaWriteWordHi_2 = decoder_io_decoded_imm[9 : 0];
  assign _zz_lastDmaWriteWordHi_1 = {6'd0, _zz_lastDmaWriteWordHi_2};
  assign _zz__zz_io_l2_addr = (_zz__zz_io_l2_addr_1 + _zz__zz_io_l2_addr_3);
  assign _zz__zz_io_l2_addr_2 = src1Val;
  assign _zz__zz_io_l2_addr_1 = {7'd0, _zz__zz_io_l2_addr_2};
  assign _zz__zz_io_l2_addr_4 = immSext;
  assign _zz__zz_io_l2_addr_3 = {7'd0, _zz__zz_io_l2_addr_4};
  assign _zz_l2AddrReg = (_zz_l2AddrReg_1 + _zz_l2AddrReg_3);
  assign _zz_l2AddrReg_2 = src1Val;
  assign _zz_l2AddrReg_1 = {7'd0, _zz_l2AddrReg_2};
  assign _zz_l2AddrReg_4 = immSext;
  assign _zz_l2AddrReg_3 = {7'd0, _zz_l2AddrReg_4};
  assign _zz_pc_2 = (rasPtr - 3'b001);
  assign _zz_pc_1 = _zz_pc_2[1:0];
  assign _zz_pc_3 = _zz_pc_4;
  assign _zz_pc_4 = ($signed(_zz_pc_5) + $signed(branchOffset));
  assign _zz_pc_6 = pc;
  assign _zz_pc_5 = {{1{_zz_pc_6[11]}}, _zz_pc_6};
  assign _zz_nextPc_2 = (rasPtr - 3'b001);
  assign _zz_nextPc_1 = _zz_nextPc_2[1:0];
  assign _zz_nextPc_3 = _zz_nextPc_4;
  assign _zz_nextPc_4 = ($signed(_zz_nextPc_5) + $signed(branchOffset));
  assign _zz_nextPc_6 = pc;
  assign _zz_nextPc_5 = {{1{_zz_nextPc_6[11]}}, _zz_nextPc_6};
  always @(posedge clk) begin
    if(_zz_1) begin
      iram[io_iramWrAddr] <= io_iramWrData;
    end
  end

  always @(posedge clk) begin
    if(_zz_fetchedInst) begin
      iram_spinal_port1 <= iram[nextPc];
    end
  end

  SeqRegFile regFile (
    .io_raddr1       (decoder_io_decoded_src1[3:0] ), //i
    .io_rdata1       (regFile_io_rdata1[15:0]      ), //o
    .io_raddr2       (regFile_io_raddr2[3:0]       ), //i
    .io_rdata2       (regFile_io_rdata2[15:0]      ), //o
    .io_raddr3       (decoder_io_decoded_dst[3:0]  ), //i
    .io_rdata3       (regFile_io_rdata3[15:0]      ), //o
    .io_wen          (regFile_io_wen               ), //i
    .io_waddr        (regFile_io_waddr[3:0]        ), //i
    .io_wdata        (regFile_io_wdata[15:0]       ), //i
    .io_debugRegs_0  (regFile_io_debugRegs_0[15:0] ), //o
    .io_debugRegs_1  (regFile_io_debugRegs_1[15:0] ), //o
    .io_debugRegs_2  (regFile_io_debugRegs_2[15:0] ), //o
    .io_debugRegs_3  (regFile_io_debugRegs_3[15:0] ), //o
    .io_debugRegs_4  (regFile_io_debugRegs_4[15:0] ), //o
    .io_debugRegs_5  (regFile_io_debugRegs_5[15:0] ), //o
    .io_debugRegs_6  (regFile_io_debugRegs_6[15:0] ), //o
    .io_debugRegs_7  (regFile_io_debugRegs_7[15:0] ), //o
    .io_debugRegs_8  (regFile_io_debugRegs_8[15:0] ), //o
    .io_debugRegs_9  (regFile_io_debugRegs_9[15:0] ), //o
    .io_debugRegs_10 (regFile_io_debugRegs_10[15:0]), //o
    .io_debugRegs_11 (regFile_io_debugRegs_11[15:0]), //o
    .io_debugRegs_12 (regFile_io_debugRegs_12[15:0]), //o
    .io_debugRegs_13 (regFile_io_debugRegs_13[15:0]), //o
    .io_debugRegs_14 (regFile_io_debugRegs_14[15:0]), //o
    .io_debugRegs_15 (regFile_io_debugRegs_15[15:0]), //o
    .clk             (clk                          ), //i
    .reset           (reset                        )  //i
  );
  SeqLoopStack loopStack (
    .io_push      (loopStack_io_push           ), //i
    .io_pop       (loopStack_io_pop            ), //i
    .io_decr      (loopStack_io_decr           ), //i
    .io_pushPc    (loopStack_io_pushPc[11:0]   ), //i
    .io_pushCount (loopStack_io_pushCount[13:0]), //i
    .io_topPc     (loopStack_io_topPc[11:0]    ), //o
    .io_topReg    (loopStack_io_topReg[3:0]    ), //o
    .io_depth     (loopStack_io_depth[1:0]     ), //o
    .io_empty     (loopStack_io_empty          ), //o
    .io_overflow  (loopStack_io_overflow       ), //o
    .io_regWen    (loopStack_io_regWen         ), //o
    .io_regAddr   (loopStack_io_regAddr[3:0]   ), //o
    .io_regData   (loopStack_io_regData[15:0]  ), //o
    .clk          (clk                         ), //i
    .reset        (reset                       )  //i
  );
  SeqDecode decoder (
    .io_inst                  (fetchedInst[31:0]                  ), //i
    .io_decoded_opcode        (decoder_io_decoded_opcode[5:0]     ), //o
    .io_decoded_dst           (decoder_io_decoded_dst[3:0]        ), //o
    .io_decoded_src1          (decoder_io_decoded_src1[3:0]       ), //o
    .io_decoded_src2          (decoder_io_decoded_src2[3:0]       ), //o
    .io_decoded_imm           (decoder_io_decoded_imm[13:0]       ), //o
    .io_decoded_imm16         (decoder_io_decoded_imm16[15:0]     ), //o
    .io_decoded_isNop         (decoder_io_decoded_isNop           ), //o
    .io_decoded_isHalt        (decoder_io_decoded_isHalt          ), //o
    .io_decoded_isReserved    (decoder_io_decoded_isReserved      ), //o
    .io_decoded_regWriteEn    (decoder_io_decoded_regWriteEn      ), //o
    .io_decoded_regWriteSrc   (decoder_io_decoded_regWriteSrc[2:0]), //o
    .io_decoded_isLoadImm     (decoder_io_decoded_isLoadImm       ), //o
    .io_decoded_isLoadL1      (decoder_io_decoded_isLoadL1        ), //o
    .io_decoded_isStoreL1     (decoder_io_decoded_isStoreL1       ), //o
    .io_decoded_isLoadL1R     (decoder_io_decoded_isLoadL1R       ), //o
    .io_decoded_isStoreL1R    (decoder_io_decoded_isStoreL1R      ), //o
    .io_decoded_isLoadImm16   (decoder_io_decoded_isLoadImm16     ), //o
    .io_decoded_isLoadL1V     (decoder_io_decoded_isLoadL1V       ), //o
    .io_decoded_isMove        (decoder_io_decoded_isMove          ), //o
    .io_decoded_isMacStart    (decoder_io_decoded_isMacStart      ), //o
    .io_decoded_isMacConfig   (decoder_io_decoded_isMacConfig     ), //o
    .io_decoded_isVecOp       (decoder_io_decoded_isVecOp         ), //o
    .io_decoded_isLutExec     (decoder_io_decoded_isLutExec       ), //o
    .io_decoded_isReduceOp    (decoder_io_decoded_isReduceOp      ), //o
    .io_decoded_isPqPush      (decoder_io_decoded_isPqPush        ), //o
    .io_decoded_isPqPop       (decoder_io_decoded_isPqPop         ), //o
    .io_decoded_isPqReset     (decoder_io_decoded_isPqReset       ), //o
    .io_decoded_isSetRoute    (decoder_io_decoded_isSetRoute      ), //o
    .io_decoded_isSetLut      (decoder_io_decoded_isSetLut        ), //o
    .io_decoded_isSetPrec     (decoder_io_decoded_isSetPrec       ), //o
    .io_decoded_isConfigMsg   (decoder_io_decoded_isConfigMsg     ), //o
    .io_decoded_isMacSetScale (decoder_io_decoded_isMacSetScale   ), //o
    .io_decoded_isDmaReq      (decoder_io_decoded_isDmaReq        ), //o
    .io_decoded_isDmaReq2d    (decoder_io_decoded_isDmaReq2d      ), //o
    .io_decoded_isSwapBuffer  (decoder_io_decoded_isSwapBuffer    ), //o
    .io_decoded_isDmaWait     (decoder_io_decoded_isDmaWait       ), //o
    .io_decoded_isWaitDone    (decoder_io_decoded_isWaitDone      ), //o
    .io_decoded_isWaitMsg     (decoder_io_decoded_isWaitMsg       ), //o
    .io_decoded_isBarrier     (decoder_io_decoded_isBarrier       ), //o
    .io_decoded_isSendMsg     (decoder_io_decoded_isSendMsg       ), //o
    .io_decoded_isLoopStart   (decoder_io_decoded_isLoopStart     ), //o
    .io_decoded_isLoopEnd     (decoder_io_decoded_isLoopEnd       ), //o
    .io_decoded_isBranchIf    (decoder_io_decoded_isBranchIf      ), //o
    .io_decoded_isBranch      (decoder_io_decoded_isBranch        ), //o
    .io_decoded_isAddR        (decoder_io_decoded_isAddR          ), //o
    .io_decoded_isSubR        (decoder_io_decoded_isSubR          ), //o
    .io_decoded_isMulR        (decoder_io_decoded_isMulR          ), //o
    .io_decoded_isShlR        (decoder_io_decoded_isShlR          ), //o
    .io_decoded_isShrR        (decoder_io_decoded_isShrR          ), //o
    .io_decoded_isAndR        (decoder_io_decoded_isAndR          ), //o
    .io_decoded_isOrR         (decoder_io_decoded_isOrR           ), //o
    .io_decoded_isCmpR        (decoder_io_decoded_isCmpR          ), //o
    .io_decoded_isCall        (decoder_io_decoded_isCall          ), //o
    .io_decoded_isRet         (decoder_io_decoded_isRet           ), //o
    .io_decoded_isPush        (decoder_io_decoded_isPush          ), //o
    .io_decoded_isPop         (decoder_io_decoded_isPop           ), //o
    .io_decoded_isL2LoadV     (decoder_io_decoded_isL2LoadV       ), //o
    .io_decoded_isL2StoreV    (decoder_io_decoded_isL2StoreV      ), //o
    .io_decoded_isStall       (decoder_io_decoded_isStall         ), //o
    .io_decoded_isBranchInst  (decoder_io_decoded_isBranchInst    ), //o
    .io_decoded_isAlu         (decoder_io_decoded_isAlu           )  //o
  );
  always @(*) begin
    case(_zz_pc_1)
      2'b00 : _zz_pc = ras_0;
      2'b01 : _zz_pc = ras_1;
      2'b10 : _zz_pc = ras_2;
      default : _zz_pc = ras_3;
    endcase
  end

  always @(*) begin
    case(_zz_nextPc_1)
      2'b00 : _zz_nextPc = ras_0;
      2'b01 : _zz_nextPc = ras_1;
      2'b10 : _zz_nextPc = ras_2;
      default : _zz_nextPc = ras_3;
    endcase
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(when_Sequencer_l281) begin
      _zz_1 = 1'b1;
    end
  end

  assign rasEmpty = (rasPtr == 3'b000);
  assign rasFull = (rasPtr == 3'b100);
  assign isStalled = (((((stallWait != 3'b000) || l1LoadPending) || l1StorePending) || stallRawHazardReg) || rawHazardWire);
  always @(*) begin
    io_mac_start = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isMacStart) begin
        io_mac_start = 1'b1;
      end
    end
  end

  assign io_mac_mode = macModeReg;
  assign io_mac_accum = macAccumReg;
  assign io_mac_outputMode = macOutputModeReg;
  always @(*) begin
    io_mac_weightAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isMacStart) begin
        io_mac_weightAddr = (src1Val <<< 4);
      end
    end
  end

  always @(*) begin
    io_mac_inputAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isMacStart) begin
        io_mac_inputAddr = (src2Val <<< 4);
      end
    end
  end

  always @(*) begin
    io_mac_kCount = 14'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isMacStart) begin
        io_mac_kCount = decoder_io_decoded_imm;
      end
    end
  end

  assign io_mac_scaleLoad = 1'b0;
  assign io_mac_scaleAddr = 16'h0;
  always @(*) begin
    io_vec_start = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isVecOp) begin
        io_vec_start = 1'b1;
      end
    end
  end

  always @(*) begin
    io_vec_opcode = 4'b0000;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isVecOp) begin
        io_vec_opcode = decoder_io_decoded_imm[3 : 0];
      end
    end
  end

  always @(*) begin
    io_vec_laneMask = 8'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isVecOp) begin
        io_vec_laneMask = decoder_io_decoded_imm[11 : 4];
      end
    end
  end

  always @(*) begin
    io_vec_inputFp32 = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isVecOp) begin
        io_vec_inputFp32 = decoder_io_decoded_imm[12];
      end
    end
  end

  always @(*) begin
    io_vec_outputFp32 = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isVecOp) begin
        io_vec_outputFp32 = decoder_io_decoded_imm[13];
      end
    end
  end

  always @(*) begin
    io_vec_outAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isVecOp) begin
        io_vec_outAddr = (dstVal <<< 4);
      end
    end
  end

  always @(*) begin
    io_vec_aAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isVecOp) begin
        io_vec_aAddr = (src1Val <<< 4);
      end
    end
  end

  always @(*) begin
    io_vec_bAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isVecOp) begin
        io_vec_bAddr = (src2Val <<< 4);
      end
    end
  end

  always @(*) begin
    io_lut_exec = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLutExec) begin
        io_lut_exec = 1'b1;
      end
    end
  end

  assign io_lut_load = 1'b0;
  always @(*) begin
    io_lut_inAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLutExec) begin
        io_lut_inAddr = (src1Val <<< 4);
      end
    end
  end

  always @(*) begin
    io_lut_outAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLutExec) begin
        io_lut_outAddr = (dstVal <<< 4);
      end
    end
  end

  always @(*) begin
    io_lut_count = 8'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLutExec) begin
        io_lut_count = decoder_io_decoded_imm[7 : 0];
      end
    end
  end

  always @(*) begin
    io_lut_inputFp32 = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLutExec) begin
        io_lut_inputFp32 = decoder_io_decoded_imm[8];
      end
    end
  end

  always @(*) begin
    io_lut_outputFp32 = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLutExec) begin
        io_lut_outputFp32 = decoder_io_decoded_imm[9];
      end
    end
  end

  assign io_lut_loadAddr = 16'h0;
  assign io_lut_loadCount = 8'h0;
  always @(*) begin
    io_reduce_start = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isReduceOp) begin
        io_reduce_start = 1'b1;
      end
    end
  end

  always @(*) begin
    io_reduce_op = 3'b000;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isReduceOp) begin
        io_reduce_op = decoder_io_decoded_imm[2 : 0];
      end
    end
  end

  always @(*) begin
    io_reduce_length = 4'b0000;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isReduceOp) begin
        io_reduce_length = decoder_io_decoded_imm[6 : 3];
      end
    end
  end

  always @(*) begin
    io_reduce_fp32Accum = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isReduceOp) begin
        io_reduce_fp32Accum = decoder_io_decoded_imm[7];
      end
    end
  end

  always @(*) begin
    io_reduce_inputFp32 = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isReduceOp) begin
        io_reduce_inputFp32 = decoder_io_decoded_imm[8];
      end
    end
  end

  always @(*) begin
    io_reduce_outputFp32ToL1 = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isReduceOp) begin
        io_reduce_outputFp32ToL1 = decoder_io_decoded_imm[9];
      end
    end
  end

  always @(*) begin
    io_reduce_srcAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isReduceOp) begin
        io_reduce_srcAddr = (src1Val <<< 4);
      end
    end
  end

  always @(*) begin
    io_reduce_dstReg = 4'b0000;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isReduceOp) begin
        io_reduce_dstReg = decoder_io_decoded_dst;
      end
    end
  end

  always @(*) begin
    io_pq_push = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isPqPush) begin
        io_pq_push = 1'b1;
      end
    end
  end

  always @(*) begin
    io_pq_pop = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isPqPop) begin
        io_pq_pop = 1'b1;
      end
    end
  end

  always @(*) begin
    io_pq_reset = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isPqReset) begin
        io_pq_reset = 1'b1;
      end
    end
  end

  always @(*) begin
    io_pq_pushAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isPqPush) begin
        io_pq_pushAddr = (src1Val <<< 4);
      end
    end
  end

  always @(*) begin
    io_pq_pushIndex = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isPqPush) begin
        io_pq_pushIndex = src1Val;
      end
    end
  end

  always @(*) begin
    io_pq_resetK = 3'b000;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isPqReset) begin
        io_pq_resetK = decoder_io_decoded_imm[2 : 0];
      end
    end
  end

  always @(*) begin
    io_dma_req = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isDmaReq) begin
        io_dma_req = 1'b1;
      end
    end
  end

  always @(*) begin
    io_dma_req2d = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isDmaReq2d) begin
        io_dma_req2d = 1'b1;
      end
    end
  end

  assign io_dma_waitDma = waitDmaLatched;
  always @(*) begin
    io_dma_swap = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSwapBuffer) begin
        io_dma_swap = 1'b1;
      end
    end
  end

  always @(*) begin
    io_dma_srcOffset = 20'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isDmaReq) begin
        io_dma_srcOffset = ({4'd0,src1Val} <<< 3'd4);
      end
      if(decoder_io_decoded_isDmaReq2d) begin
        io_dma_srcOffset = ({4'd0,src1Val} <<< 3'd4);
      end
    end
  end

  always @(*) begin
    io_dma_dstAddr = 20'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isDmaReq) begin
        io_dma_dstAddr = ({4'd0,src2Val} <<< 3'd4);
      end
      if(decoder_io_decoded_isDmaReq2d) begin
        io_dma_dstAddr = ({4'd0,src2Val} <<< 3'd4);
      end
    end
  end

  always @(*) begin
    io_dma_length = 10'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isDmaReq) begin
        io_dma_length = decoder_io_decoded_imm[9 : 0];
      end
    end
  end

  always @(*) begin
    io_dma_baseSel = 2'b00;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isDmaReq) begin
        io_dma_baseSel = decoder_io_decoded_imm[11 : 10];
      end
    end
  end

  always @(*) begin
    io_dma_direction = 2'b00;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isDmaReq) begin
        io_dma_direction = decoder_io_decoded_imm[13 : 12];
      end
    end
  end

  always @(*) begin
    io_dma_dst2dVal = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isDmaReq2d) begin
        io_dma_dst2dVal = dstVal;
      end
    end
  end

  always @(*) begin
    io_dma_imm2d = 14'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isDmaReq2d) begin
        io_dma_imm2d = decoder_io_decoded_imm;
      end
    end
  end

  always @(*) begin
    io_l1_readWord = 1'b0;
    if(when_Sequencer_l502) begin
      if(when_Sequencer_l511) begin
        if(!l1LoadVecReg) begin
          io_l1_readWord = 1'b1;
        end
      end
    end
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLoadL1) begin
        io_l1_readWord = 1'b1;
      end
      if(decoder_io_decoded_isLoadL1R) begin
        io_l1_readWord = 1'b1;
      end
      if(decoder_io_decoded_isPop) begin
        io_l1_readWord = 1'b1;
      end
    end
  end

  always @(*) begin
    io_l1_writeWord = 1'b0;
    if(when_Sequencer_l502) begin
      if(l1StorePending) begin
        io_l1_writeWord = 1'b1;
      end
    end
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isStoreL1) begin
        io_l1_writeWord = 1'b1;
      end
      if(decoder_io_decoded_isStoreL1R) begin
        io_l1_writeWord = 1'b1;
      end
      if(decoder_io_decoded_isPush) begin
        io_l1_writeWord = 1'b1;
      end
    end
  end

  always @(*) begin
    io_l1_readVec = 1'b0;
    if(when_Sequencer_l502) begin
      if(when_Sequencer_l511) begin
        if(l1LoadVecReg) begin
          io_l1_readVec = 1'b1;
        end
      end
      case(stallWait)
        3'b101 : begin
          if(when_Sequencer_l556) begin
            io_l1_readVec = 1'b1;
          end
        end
        default : begin
        end
      endcase
    end
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLoadL1V) begin
        io_l1_readVec = 1'b1;
      end
    end
  end

  always @(*) begin
    io_l1_writeVec = 1'b0;
    if(when_Sequencer_l502) begin
      case(stallWait)
        3'b101 : begin
          if(when_Sequencer_l545) begin
            io_l1_writeVec = 1'b1;
          end
        end
        default : begin
        end
      endcase
    end
  end

  always @(*) begin
    io_l1_addr = 16'h0;
    if(when_Sequencer_l502) begin
      if(l1StorePending) begin
        io_l1_addr = l1StoreAddrReg;
      end
      if(when_Sequencer_l511) begin
        io_l1_addr = l1LoadAddrReg;
      end
      case(stallWait)
        3'b101 : begin
          if(when_Sequencer_l545) begin
            io_l1_addr = l2L1AddrReg;
          end
          if(when_Sequencer_l556) begin
            io_l1_addr = l2WrSrcAddrReg;
          end
        end
        default : begin
        end
      endcase
    end
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLoadL1) begin
        io_l1_addr = _zz_io_l1_addr;
      end
      if(decoder_io_decoded_isLoadL1R) begin
        io_l1_addr = _zz_io_l1_addr_1;
      end
      if(decoder_io_decoded_isStoreL1) begin
        io_l1_addr = _zz_io_l1_addr_2;
      end
      if(decoder_io_decoded_isStoreL1R) begin
        io_l1_addr = _zz_io_l1_addr_3;
      end
      if(decoder_io_decoded_isLoadL1V) begin
        io_l1_addr = _zz_io_l1_addr_4;
      end
      if(decoder_io_decoded_isPush) begin
        io_l1_addr = _zz_io_l1_addr_5;
      end
      if(decoder_io_decoded_isPop) begin
        io_l1_addr = _zz_io_l1_addr_6;
      end
    end
  end

  always @(*) begin
    io_l1_wdata = 16'h0;
    if(when_Sequencer_l502) begin
      if(l1StorePending) begin
        io_l1_wdata = l1StoreDataReg;
      end
    end
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isStoreL1) begin
        io_l1_wdata = src2Val;
      end
      if(decoder_io_decoded_isStoreL1R) begin
        io_l1_wdata = dstVal;
      end
      if(decoder_io_decoded_isPush) begin
        io_l1_wdata = dstVal;
      end
    end
  end

  always @(*) begin
    io_l1_vecWr128 = 128'h0;
    if(when_Sequencer_l502) begin
      case(stallWait)
        3'b101 : begin
          if(when_Sequencer_l545) begin
            io_l1_vecWr128 = l2LoadDataReg;
          end
        end
        default : begin
        end
      endcase
    end
  end

  assign io_sync_waitDone = waitDoneLatched;
  always @(*) begin
    io_sync_waitDoneMask = 4'b0000;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isWaitDone) begin
        io_sync_waitDoneMask = decoder_io_decoded_imm[3 : 0];
      end
    end
  end

  assign io_sync_waitMsg = waitMsgLatched;
  always @(*) begin
    io_sync_waitMsgType = 3'b000;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isWaitMsg) begin
        io_sync_waitMsgType = decoder_io_decoded_imm[2 : 0];
      end
    end
  end

  assign io_sync_barrier = barrierLatched;
  always @(*) begin
    io_sync_barrierImm = 14'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isBarrier) begin
        io_sync_barrierImm = decoder_io_decoded_imm;
      end
    end
  end

  always @(*) begin
    io_msgSend_send = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSendMsg) begin
        io_msgSend_send = 1'b1;
      end
    end
  end

  always @(*) begin
    io_msgSend_srcAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSendMsg) begin
        io_msgSend_srcAddr = (src1Val <<< 4);
      end
    end
  end

  always @(*) begin
    io_msgSend_length = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSendMsg) begin
        io_msgSend_length = (src2Val <<< 4);
      end
    end
  end

  always @(*) begin
    io_msgSend_target = 6'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSendMsg) begin
        io_msgSend_target = decoder_io_decoded_imm[5 : 0];
      end
    end
  end

  always @(*) begin
    io_msgSend_msgType = 3'b000;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSendMsg) begin
        io_msgSend_msgType = decoder_io_decoded_imm[8 : 6];
      end
    end
  end

  always @(*) begin
    io_l2_req = 1'b0;
    if(when_Sequencer_l502) begin
      case(stallWait)
        3'b101 : begin
          io_l2_req = (l2ReqReg && ((! l2WrReg) || l2WrDataLatched));
        end
        default : begin
        end
      endcase
    end
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isL2LoadV) begin
        io_l2_req = 1'b1;
      end
    end
  end

  always @(*) begin
    io_l2_wr = 1'b0;
    if(when_Sequencer_l502) begin
      case(stallWait)
        3'b101 : begin
          io_l2_wr = l2WrReg;
        end
        default : begin
        end
      endcase
    end
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isL2LoadV) begin
        io_l2_wr = 1'b0;
      end
    end
  end

  always @(*) begin
    io_l2_addr = 23'h0;
    if(when_Sequencer_l502) begin
      case(stallWait)
        3'b101 : begin
          io_l2_addr = l2AddrReg;
        end
        default : begin
        end
      endcase
    end
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isL2LoadV) begin
        io_l2_addr = _zz_io_l2_addr;
      end
    end
  end

  always @(*) begin
    io_l2_wrData = 128'h0;
    if(when_Sequencer_l502) begin
      case(stallWait)
        3'b101 : begin
          io_l2_wrData = l2WrDataReg;
        end
        default : begin
        end
      endcase
    end
  end

  always @(*) begin
    io_config_setRoute = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSetRoute) begin
        io_config_setRoute = 1'b1;
      end
    end
  end

  always @(*) begin
    io_config_setLut = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSetLut) begin
        io_config_setLut = 1'b1;
      end
    end
  end

  always @(*) begin
    io_config_setPrec = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSetPrec) begin
        io_config_setPrec = 1'b1;
      end
    end
  end

  always @(*) begin
    io_config_configMsg = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isConfigMsg) begin
        io_config_configMsg = 1'b1;
      end
    end
  end

  always @(*) begin
    io_config_macSetScale = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isMacSetScale) begin
        io_config_macSetScale = 1'b1;
      end
    end
  end

  always @(*) begin
    io_config_routeVal = 8'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSetRoute) begin
        io_config_routeVal = _zz_io_config_routeVal[7:0];
      end
    end
  end

  always @(*) begin
    io_config_lutAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSetLut) begin
        io_config_lutAddr = (src1Val <<< 4);
      end
    end
  end

  always @(*) begin
    io_config_lutCount = 14'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSetLut) begin
        io_config_lutCount = decoder_io_decoded_imm;
      end
    end
  end

  always @(*) begin
    io_config_precVal = 2'b00;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isSetPrec) begin
        io_config_precVal = decoder_io_decoded_imm[1 : 0];
      end
    end
  end

  always @(*) begin
    io_config_msgConfig = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isConfigMsg) begin
        io_config_msgConfig = src1Val;
      end
    end
  end

  always @(*) begin
    io_config_msgEntry = 3'b000;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isConfigMsg) begin
        io_config_msgEntry = decoder_io_decoded_imm[2 : 0];
      end
    end
  end

  always @(*) begin
    io_config_scaleAddr = 16'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isMacSetScale) begin
        io_config_scaleAddr = (src1Val <<< 4);
      end
    end
  end

  always @(*) begin
    loopStack_io_push = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLoopStart) begin
        loopStack_io_push = 1'b1;
      end
    end
  end

  always @(*) begin
    loopStack_io_pop = 1'b0;
    if(when_Sequencer_l606) begin
      if(when_Sequencer_l666) begin
        if(!when_Sequencer_l668) begin
          loopStack_io_pop = 1'b1;
        end
      end
    end
  end

  always @(*) begin
    loopStack_io_decr = 1'b0;
    if(when_Sequencer_l606) begin
      if(when_Sequencer_l666) begin
        if(when_Sequencer_l668) begin
          loopStack_io_decr = 1'b1;
        end
      end
    end
  end

  always @(*) begin
    loopStack_io_pushPc = 12'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLoopStart) begin
        loopStack_io_pushPc = (pc + 12'h001);
      end
    end
  end

  always @(*) begin
    loopStack_io_pushCount = 14'h0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isLoopStart) begin
        loopStack_io_pushCount = decoder_io_decoded_imm;
      end
    end
  end

  always @(*) begin
    regFile_io_wen = 1'b0;
    if(when_Sequencer_l502) begin
      if(!when_Sequencer_l511) begin
        if(l1LoadGrantPend) begin
          regFile_io_wen = 1'b1;
        end
      end
      case(stallWait)
        3'b111 : begin
          if(io_reduce_done) begin
            if(when_Sequencer_l586) begin
              regFile_io_wen = 1'b1;
            end
          end
        end
        default : begin
        end
      endcase
    end
    if(when_Sequencer_l606) begin
      if(when_Sequencer_l666) begin
        if(when_Sequencer_l668) begin
          regFile_io_wen = 1'b1;
        end else begin
          regFile_io_wen = 1'b1;
        end
      end
      if(when_Sequencer_l688) begin
        regFile_io_wen = 1'b1;
      end
      if(when_Sequencer_l695) begin
        regFile_io_wen = 1'b1;
      end
    end
    if(argWritePending) begin
      regFile_io_wen = 1'b1;
    end
    if(when_Sequencer_l1028) begin
      regFile_io_wen = 1'b1;
    end
  end

  always @(*) begin
    regFile_io_waddr = 4'b0000;
    if(when_Sequencer_l502) begin
      if(!when_Sequencer_l511) begin
        if(l1LoadGrantPend) begin
          regFile_io_waddr = l1LoadDstReg;
        end
      end
      case(stallWait)
        3'b111 : begin
          if(io_reduce_done) begin
            if(when_Sequencer_l586) begin
              regFile_io_waddr = reduceDstReg;
            end
          end
        end
        default : begin
        end
      endcase
    end
    if(when_Sequencer_l606) begin
      if(when_Sequencer_l666) begin
        if(when_Sequencer_l668) begin
          regFile_io_waddr = loopStack_io_topReg;
        end else begin
          regFile_io_waddr = loopStack_io_topReg;
        end
      end
      if(when_Sequencer_l688) begin
        regFile_io_waddr = decoder_io_decoded_dst;
      end
      if(when_Sequencer_l695) begin
        regFile_io_waddr = loopStack_io_regAddr;
      end
    end
    if(argWritePending) begin
      regFile_io_waddr = argWriteAddr;
    end
    if(when_Sequencer_l1028) begin
      regFile_io_waddr = io_debugRegAddr;
    end
  end

  always @(*) begin
    regFile_io_wdata = 16'h0;
    if(when_Sequencer_l502) begin
      if(!when_Sequencer_l511) begin
        if(l1LoadGrantPend) begin
          regFile_io_wdata = (l1LoadVecReg ? io_l1_vecData : io_l1_rdata);
        end
      end
      case(stallWait)
        3'b111 : begin
          if(io_reduce_done) begin
            if(when_Sequencer_l586) begin
              regFile_io_wdata = (reduceIsArgOp ? _zz_io_wdata : _zz_io_wdata_1);
            end
          end
        end
        default : begin
        end
      endcase
    end
    if(when_Sequencer_l606) begin
      if(when_Sequencer_l666) begin
        if(when_Sequencer_l668) begin
          regFile_io_wdata = ($signed(regFile_io_rdata2) - $signed(16'h0001));
        end else begin
          regFile_io_wdata = 16'h0;
        end
      end
      if(when_Sequencer_l688) begin
        regFile_io_wdata = regWriteData;
      end
      if(when_Sequencer_l695) begin
        regFile_io_wdata = loopStack_io_regData;
      end
    end
    if(argWritePending) begin
      regFile_io_wdata = argWriteData;
    end
    if(when_Sequencer_l1028) begin
      regFile_io_wdata = io_debugRegData;
    end
  end

  assign io_debugRegs_0 = regFile_io_debugRegs_0;
  assign io_debugRegs_1 = regFile_io_debugRegs_1;
  assign io_debugRegs_2 = regFile_io_debugRegs_2;
  assign io_debugRegs_3 = regFile_io_debugRegs_3;
  assign io_debugRegs_4 = regFile_io_debugRegs_4;
  assign io_debugRegs_5 = regFile_io_debugRegs_5;
  assign io_debugRegs_6 = regFile_io_debugRegs_6;
  assign io_debugRegs_7 = regFile_io_debugRegs_7;
  assign io_debugRegs_8 = regFile_io_debugRegs_8;
  assign io_debugRegs_9 = regFile_io_debugRegs_9;
  assign io_debugRegs_10 = regFile_io_debugRegs_10;
  assign io_debugRegs_11 = regFile_io_debugRegs_11;
  assign io_debugRegs_12 = regFile_io_debugRegs_12;
  assign io_debugRegs_13 = regFile_io_debugRegs_13;
  assign io_debugRegs_14 = regFile_io_debugRegs_14;
  assign io_debugRegs_15 = regFile_io_debugRegs_15;
  assign io_halted = haltedReg;
  assign io_stalled = isStalled;
  assign io_stallType = stallWait;
  assign io_errorIllegalInst = errorReg;
  assign io_debugPc = pc;
  assign when_Sequencer_l281 = (io_iramWr && (! running));
  always @(*) begin
    nextPc = pc;
    if(when_Sequencer_l293) begin
      nextPc = (pc + 12'h001);
    end
    if(when_Sequencer_l1079) begin
      if(decoder_io_decoded_isCall) begin
        nextPc = decoder_io_decoded_imm[11:0];
      end else begin
        if(decoder_io_decoded_isRet) begin
          nextPc = _zz_nextPc;
        end else begin
          nextPc = _zz_nextPc_3[11:0];
        end
      end
    end else begin
      if(when_Sequencer_l1088) begin
        nextPc = loopStack_io_topPc;
      end
    end
  end

  assign when_Sequencer_l293 = (deValid && (! flushNext));
  assign _zz_fetchedInst = ((running && (! haltedReg)) && (! isStalled));
  assign fetchedInst = iram_spinal_port1;
  assign when_Sequencer_l303 = (io_start && (! running));
  assign dmaReqExec = (((((running && (! haltedReg)) && deValid) && (! flushNext)) && (! isStalled)) && (decoder_io_decoded_isDmaReq || decoder_io_decoded_isDmaReq2d));
  assign when_Sequencer_l341 = (dmaReqExec && io_dma_done);
  assign when_Sequencer_l345 = (io_dma_done && (dmaOutstanding != 4'b0000));
  assign when_Sequencer_l351 = decoder_io_decoded_imm[13];
  always @(*) begin
    if(when_Sequencer_l351) begin
      immSext = {2'b11,decoder_io_decoded_imm};
    end else begin
      immSext = {{2{_zz_immSext[13]}}, _zz_immSext};
    end
  end

  always @(*) begin
    regFile_io_raddr2 = decoder_io_decoded_src2;
    if(decoder_io_decoded_isLoopEnd) begin
      regFile_io_raddr2 = loopStack_io_topReg;
    end
  end

  assign src1Val = ((wbPrevEn && (decoder_io_decoded_src1 == wbPrevAddr)) ? wbPrevData : regFile_io_rdata1);
  assign src2Val = ((wbPrevEn && (decoder_io_decoded_src2 == wbPrevAddr)) ? wbPrevData : regFile_io_rdata2);
  assign dstVal = ((wbPrevEn && (decoder_io_decoded_dst == wbPrevAddr)) ? wbPrevData : regFile_io_rdata3);
  assign readsL1Direct = (((((((decoder_io_decoded_isVecOp || decoder_io_decoded_isMacStart) || decoder_io_decoded_isLutExec) || decoder_io_decoded_isReduceOp) || decoder_io_decoded_isLoadL1) || decoder_io_decoded_isLoadL1R) || decoder_io_decoded_isLoadL1V) || decoder_io_decoded_isPop);
  assign rawReadWord1 = src1Val;
  assign rawReadWord2 = src2Val;
  assign rawInRange1 = ((lastDmaWriteValid && (lastDmaWriteWordLo <= rawReadWord1)) && (rawReadWord1 <= lastDmaWriteWordHi));
  assign rawInRange2 = ((lastDmaWriteValid && (lastDmaWriteWordLo <= rawReadWord2)) && (rawReadWord2 <= lastDmaWriteWordHi));
  assign noOtherStall = ((((stallWait == 3'b000) && (! l1LoadPending)) && (! l1StorePending)) && (! stallRawHazardReg));
  assign rawHazardWire = ((((((running && (! haltedReg)) && deValid) && (! flushNext)) && noOtherStall) && readsL1Direct) && (rawInRange1 || rawInRange2));
  always @(*) begin
    aluResult = 16'h0;
    if(decoder_io_decoded_isAddR) begin
      aluResult = ($signed(src1Val) + $signed(src2Val));
    end else begin
      if(decoder_io_decoded_isSubR) begin
        aluResult = ($signed(src1Val) - $signed(src2Val));
      end else begin
        if(decoder_io_decoded_isMulR) begin
          aluResult = _zz_aluResult[15:0];
        end else begin
          if(decoder_io_decoded_isShlR) begin
            aluResult = ($signed(src1Val) <<< decoder_io_decoded_imm[3 : 0]);
          end else begin
            if(decoder_io_decoded_isShrR) begin
              aluResult = _zz_aluResult_1;
            end else begin
              if(decoder_io_decoded_isAndR) begin
                aluResult = (src1Val & src2Val);
              end else begin
                if(decoder_io_decoded_isOrR) begin
                  aluResult = (src1Val | src2Val);
                end else begin
                  if(decoder_io_decoded_isCmpR) begin
                    case(switch_Sequencer_l429)
                      2'b00 : begin
                        aluResult = (($signed(src1Val) < $signed(src2Val)) ? 16'h0001 : 16'h0);
                      end
                      2'b01 : begin
                        aluResult = (($signed(src1Val) == $signed(src2Val)) ? 16'h0001 : 16'h0);
                      end
                      2'b10 : begin
                        aluResult = (($signed(src2Val) < $signed(src1Val)) ? src1Val : src2Val);
                      end
                      default : begin
                        aluResult = (($signed(src1Val) < $signed(src2Val)) ? src1Val : src2Val);
                      end
                    endcase
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  assign switch_Sequencer_l429 = decoder_io_decoded_imm[1 : 0];
  always @(*) begin
    regWriteData = 16'h0;
    case(decoder_io_decoded_regWriteSrc)
      3'b000 : begin
        regWriteData = immSext;
      end
      3'b001 : begin
        regWriteData = io_l1_rdata;
      end
      3'b010 : begin
        regWriteData = io_l1_vecData;
      end
      3'b011 : begin
        regWriteData = src1Val;
      end
      3'b100 : begin
        regWriteData = (((decoder_io_decoded_imm[2 : 0] == 3'b011) || (decoder_io_decoded_imm[2 : 0] == 3'b100)) ? _zz_regWriteData : _zz_regWriteData_1);
      end
      3'b101 : begin
        regWriteData = io_pq_popValue;
      end
      3'b110 : begin
        regWriteData = aluResult;
      end
      default : begin
      end
    endcase
    if(decoder_io_decoded_isLoadImm16) begin
      regWriteData = decoder_io_decoded_imm16;
    end
  end

  assign branchOffset = immSext[12:0];
  always @(*) begin
    branchTaken = 1'b0;
    if(when_Sequencer_l606) begin
      if(decoder_io_decoded_isCall) begin
        if(!rasFull) begin
          branchTaken = 1'b1;
        end
      end
      if(decoder_io_decoded_isRet) begin
        if(!rasEmpty) begin
          branchTaken = 1'b1;
        end
      end
      if(decoder_io_decoded_isBranch) begin
        branchTaken = 1'b1;
      end
      if(decoder_io_decoded_isBranchIf) begin
        if(when_Sequencer_l647) begin
          branchTaken = 1'b1;
        end
      end
    end
  end

  always @(*) begin
    loopJumpBack = 1'b0;
    if(when_Sequencer_l606) begin
      if(when_Sequencer_l666) begin
        if(when_Sequencer_l668) begin
          loopJumpBack = 1'b1;
        end
      end
    end
  end

  assign when_Sequencer_l502 = ((running && (! haltedReg)) && isStalled);
  assign when_Sequencer_l511 = (l1LoadPending && (! l1LoadGrantPend));
  assign when_Sequencer_l533 = ((dmaOutstanding == 4'b0000) || ((dmaOutstanding == 4'b0001) && io_dma_done));
  assign when_Sequencer_l534 = ((io_sync_computeDone & stallWaitMask) == stallWaitMask);
  assign when_Sequencer_l545 = ((! l2ReqReg) && l2PendingL1Write);
  assign when_Sequencer_l556 = ((l2WrReg && (! l2WrDataLatched)) && (! l2WrReadPending));
  assign when_Sequencer_l586 = (! io_reduce_skipRegWrite);
  assign when_Sequencer_l606 = ((((running && (! haltedReg)) && deValid) && (! flushNext)) && (! isStalled));
  assign _zz_4 = ({3'd0,1'b1} <<< _zz__zz_4);
  assign _zz_ras_0 = (pc + 12'h001);
  assign when_Sequencer_l647 = ($signed(src1Val) != $signed(16'h0));
  assign when_Sequencer_l666 = (decoder_io_decoded_isLoopEnd && (! loopStack_io_empty));
  assign when_Sequencer_l668 = ($signed(16'h0) < $signed(_zz_when_Sequencer_l668));
  assign when_Sequencer_l688 = (((((((decoder_io_decoded_regWriteEn && (! decoder_io_decoded_isLoopEnd)) && (! argWritePending)) && (! decoder_io_decoded_isLoadL1)) && (! decoder_io_decoded_isLoadL1R)) && (! decoder_io_decoded_isLoadL1V)) && (! decoder_io_decoded_isPop)) && (! decoder_io_decoded_isReduceOp));
  assign when_Sequencer_l695 = (loopStack_io_regWen && decoder_io_decoded_isLoopStart);
  assign _zz_io_l1_addr = (_zz__zz_io_l1_addr <<< 1);
  assign _zz_io_l1_addr_1 = (_zz__zz_io_l1_addr_1_1 <<< 1);
  assign _zz_io_l1_addr_2 = (_zz__zz_io_l1_addr_2 <<< 1);
  assign _zz_io_l1_addr_3 = (_zz__zz_io_l1_addr_3 <<< 1);
  assign _zz_io_l1_addr_4 = (src1Val <<< 4);
  assign _zz_io_l1_addr_5 = (sp <<< 1);
  assign _zz_sp = (sp - 16'h0001);
  assign _zz_io_l1_addr_6 = (_zz_sp <<< 1);
  assign when_Sequencer_l795 = (macModeReg == 2'b10);
  assign when_Sequencer_l918 = ((decoder_io_decoded_imm[13 : 12] == 2'b00) || (decoder_io_decoded_imm[13 : 12] == 2'b10));
  assign _zz_lastDmaWriteWordLo = src2Val;
  assign _zz_io_l2_addr = (_zz__zz_io_l2_addr <<< 4);
  assign when_Sequencer_l1028 = (io_debugRegWr && ((! running) || haltedReg));
  assign when_Sequencer_l1036 = ((io_stop && running) && (! isStalled));
  assign when_Sequencer_l1041 = ((running && (! haltedReg)) && (! isStalled));
  assign when_Sequencer_l1042 = (deValid && (! flushNext));
  assign when_Sequencer_l1079 = (((((running && (! haltedReg)) && deValid) && (! flushNext)) && (! isStalled)) && branchTaken);
  assign when_Sequencer_l1088 = ((((running && (! haltedReg)) && deValid) && (! flushNext)) && loopJumpBack);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      ras_0 <= 12'h0;
      ras_1 <= 12'h0;
      ras_2 <= 12'h0;
      ras_3 <= 12'h0;
      rasPtr <= 3'b000;
      running <= 1'b0;
      haltedReg <= 1'b0;
      errorReg <= 1'b0;
      pc <= 12'h0;
      deValid <= 1'b0;
      flushNext <= 1'b0;
      stallWait <= 3'b000;
      stallWaitMask <= 4'b0000;
      l1LoadPending <= 1'b0;
      l1StorePending <= 1'b0;
      stallRawHazardReg <= 1'b0;
      waitDmaLatched <= 1'b0;
      waitDoneLatched <= 1'b0;
      waitMsgLatched <= 1'b0;
      barrierLatched <= 1'b0;
      dmaOutstanding <= 4'b0000;
      lastDmaWriteValid <= 1'b0;
      lastDmaWriteWordLo <= 16'h0;
      lastDmaWriteWordHi <= 16'h0;
      l2ReqReg <= 1'b0;
      l2WrReg <= 1'b0;
      l2AddrReg <= 23'h0;
      l2L1AddrReg <= 16'h0;
      l2PendingL1Write <= 1'b0;
      l2LoadDataReg <= 128'h0;
      l2WrDataReg <= 128'h0;
      l2WrDataLatched <= 1'b0;
      l2WrSrcAddrReg <= 16'h0;
      l2WrReadPending <= 1'b0;
      l1LoadDstReg <= 4'b0000;
      l1LoadVecReg <= 1'b0;
      l1LoadAddrReg <= 16'h0;
      l1LoadGrantPend <= 1'b0;
      l1StoreAddrReg <= 16'h0;
      l1StoreDataReg <= 16'h0;
      argWritePending <= 1'b0;
      argWriteAddr <= 4'b0000;
      argWriteData <= 16'h0;
      reduceDstReg <= 4'b0000;
      reduceIsArgOp <= 1'b0;
      sp <= 16'h3e80;
      macModeReg <= 2'b00;
      macAccumReg <= 1'b0;
      macOutputModeReg <= 1'b0;
      wbPrevEn <= 1'b0;
      wbPrevAddr <= 4'b0000;
      wbPrevData <= 16'h0;
    end else begin
      wbPrevEn <= (regFile_io_wen && (regFile_io_waddr != 4'b0000));
      wbPrevAddr <= regFile_io_waddr;
      wbPrevData <= regFile_io_wdata;
      if(when_Sequencer_l303) begin
        running <= 1'b1;
        haltedReg <= 1'b0;
        errorReg <= 1'b0;
        pc <= 12'h0;
        deValid <= 1'b0;
        flushNext <= 1'b0;
        stallWait <= 3'b000;
        stallWaitMask <= 4'b0000;
        l2ReqReg <= 1'b0;
        l2PendingL1Write <= 1'b0;
        l2LoadDataReg <= 128'h0;
        l2WrDataLatched <= 1'b0;
        l2WrReadPending <= 1'b0;
        l1LoadPending <= 1'b0;
        l1LoadGrantPend <= 1'b0;
        l1StorePending <= 1'b0;
        rasPtr <= 3'b000;
        sp <= 16'h3e80;
        macModeReg <= 2'b00;
        macAccumReg <= 1'b0;
        macOutputModeReg <= 1'b0;
        dmaOutstanding <= 4'b0000;
        lastDmaWriteValid <= 1'b0;
        stallRawHazardReg <= 1'b0;
      end
      if(when_Sequencer_l341) begin
        dmaOutstanding <= dmaOutstanding;
      end else begin
        if(dmaReqExec) begin
          dmaOutstanding <= (dmaOutstanding + 4'b0001);
        end else begin
          if(when_Sequencer_l345) begin
            dmaOutstanding <= (dmaOutstanding - 4'b0001);
          end
        end
      end
      if(rawHazardWire) begin
        stallRawHazardReg <= 1'b1;
        lastDmaWriteValid <= 1'b0;
      end else begin
        if(stallRawHazardReg) begin
          stallRawHazardReg <= 1'b0;
        end
      end
      if(when_Sequencer_l502) begin
        if(l1StorePending) begin
          if(io_l1_seqGrant) begin
            l1StorePending <= 1'b0;
          end
        end
        if(when_Sequencer_l511) begin
          if(io_l1_seqGrant) begin
            l1LoadGrantPend <= 1'b1;
          end
        end else begin
          if(l1LoadGrantPend) begin
            l1LoadPending <= 1'b0;
            l1LoadGrantPend <= 1'b0;
          end
        end
        case(stallWait)
          3'b001 : begin
            if(when_Sequencer_l533) begin
              stallWait <= 3'b000;
              waitDmaLatched <= 1'b0;
            end
          end
          3'b010 : begin
            if(when_Sequencer_l534) begin
              stallWait <= 3'b000;
              waitDoneLatched <= 1'b0;
            end
          end
          3'b011 : begin
            if(io_sync_msgArrived) begin
              stallWait <= 3'b000;
              waitMsgLatched <= 1'b0;
            end
          end
          3'b100 : begin
            if(io_sync_barrierReleased) begin
              stallWait <= 3'b000;
              barrierLatched <= 1'b0;
            end
          end
          3'b101 : begin
            if(when_Sequencer_l545) begin
              if(io_l1_seqGrant) begin
                l2PendingL1Write <= 1'b0;
                stallWait <= 3'b000;
              end
            end
            if(when_Sequencer_l556) begin
              if(io_l1_seqGrant) begin
                l2WrReadPending <= 1'b1;
              end
            end
            if(l2WrReadPending) begin
              l2WrDataReg <= io_l1_vecRd128;
              l2WrDataLatched <= 1'b1;
              l2WrReadPending <= 1'b0;
            end
            if(io_l2_done) begin
              l2ReqReg <= 1'b0;
              l2WrDataLatched <= 1'b0;
              l2WrReadPending <= 1'b0;
              if(l2PendingL1Write) begin
                l2LoadDataReg <= io_l2_rdData;
              end else begin
                stallWait <= 3'b000;
              end
            end
          end
          3'b110 : begin
            if(io_vec_done) begin
              stallWait <= 3'b000;
            end
          end
          3'b111 : begin
            if(io_lut_done) begin
              stallWait <= 3'b000;
            end
            if(io_reduce_done) begin
              if(when_Sequencer_l586) begin
                if(reduceIsArgOp) begin
                  argWritePending <= 1'b1;
                  argWriteAddr <= (reduceDstReg + 4'b0001);
                  argWriteData <= io_reduce_result[15 : 0];
                  flushNext <= 1'b1;
                end
              end
              stallWait <= 3'b000;
            end
          end
          default : begin
          end
        endcase
      end
      if(when_Sequencer_l606) begin
        if(decoder_io_decoded_isHalt) begin
          haltedReg <= 1'b1;
          if(decoder_io_decoded_isReserved) begin
            errorReg <= 1'b1;
          end
        end
        if(decoder_io_decoded_isCall) begin
          if(rasFull) begin
            errorReg <= 1'b1;
            haltedReg <= 1'b1;
          end else begin
            if(_zz_4[0]) begin
              ras_0 <= _zz_ras_0;
            end
            if(_zz_4[1]) begin
              ras_1 <= _zz_ras_0;
            end
            if(_zz_4[2]) begin
              ras_2 <= _zz_ras_0;
            end
            if(_zz_4[3]) begin
              ras_3 <= _zz_ras_0;
            end
            rasPtr <= (rasPtr + 3'b001);
          end
        end
        if(decoder_io_decoded_isRet) begin
          if(rasEmpty) begin
            errorReg <= 1'b1;
            haltedReg <= 1'b1;
          end else begin
            rasPtr <= (rasPtr - 3'b001);
          end
        end
        if(decoder_io_decoded_isLoopStart) begin
          if(loopStack_io_overflow) begin
            haltedReg <= 1'b1;
            errorReg <= 1'b1;
          end
        end
        if(decoder_io_decoded_isLoadL1) begin
          l1LoadPending <= 1'b1;
          l1LoadDstReg <= decoder_io_decoded_dst;
          l1LoadVecReg <= 1'b0;
          l1LoadAddrReg <= _zz_io_l1_addr;
          l1LoadGrantPend <= io_l1_seqGrant;
        end
        if(decoder_io_decoded_isLoadL1R) begin
          l1LoadPending <= 1'b1;
          l1LoadDstReg <= decoder_io_decoded_dst;
          l1LoadVecReg <= 1'b0;
          l1LoadAddrReg <= _zz_io_l1_addr_1;
          l1LoadGrantPend <= io_l1_seqGrant;
        end
        if(decoder_io_decoded_isStoreL1) begin
          l1StorePending <= (! io_l1_seqGrant);
          l1StoreAddrReg <= _zz_io_l1_addr_2;
          l1StoreDataReg <= src2Val;
        end
        if(decoder_io_decoded_isStoreL1R) begin
          l1StorePending <= (! io_l1_seqGrant);
          l1StoreAddrReg <= _zz_io_l1_addr_3;
          l1StoreDataReg <= dstVal;
        end
        if(decoder_io_decoded_isLoadL1V) begin
          l1LoadPending <= 1'b1;
          l1LoadDstReg <= decoder_io_decoded_dst;
          l1LoadVecReg <= 1'b1;
          l1LoadAddrReg <= _zz_io_l1_addr_4;
          l1LoadGrantPend <= io_l1_seqGrant;
        end
        if(decoder_io_decoded_isPush) begin
          l1StorePending <= (! io_l1_seqGrant);
          l1StoreAddrReg <= _zz_io_l1_addr_5;
          l1StoreDataReg <= dstVal;
          sp <= (sp + 16'h0001);
        end
        if(decoder_io_decoded_isPop) begin
          sp <= _zz_sp;
          l1LoadPending <= 1'b1;
          l1LoadDstReg <= decoder_io_decoded_dst;
          l1LoadVecReg <= 1'b0;
          l1LoadAddrReg <= _zz_io_l1_addr_6;
          l1LoadGrantPend <= io_l1_seqGrant;
        end
        if(decoder_io_decoded_isMacStart) begin
          if(when_Sequencer_l795) begin
            stallWait <= 3'b010;
            stallWaitMask <= 4'b0001;
          end
        end
        if(decoder_io_decoded_isMacConfig) begin
          macModeReg <= decoder_io_decoded_imm[1 : 0];
          macAccumReg <= (|decoder_io_decoded_imm[3 : 2]);
          macOutputModeReg <= decoder_io_decoded_imm[4];
        end
        if(decoder_io_decoded_isVecOp) begin
          stallWait <= 3'b110;
        end
        if(decoder_io_decoded_isLutExec) begin
          stallWait <= 3'b111;
        end
        if(decoder_io_decoded_isReduceOp) begin
          reduceDstReg <= decoder_io_decoded_dst;
          reduceIsArgOp <= ((decoder_io_decoded_imm[2 : 0] == 3'b011) || (decoder_io_decoded_imm[2 : 0] == 3'b100));
          stallWait <= 3'b111;
        end
        if(decoder_io_decoded_isSetLut) begin
          stallWait <= 3'b111;
        end
        if(decoder_io_decoded_isDmaReq) begin
          if(when_Sequencer_l918) begin
            lastDmaWriteValid <= 1'b1;
            lastDmaWriteWordLo <= _zz_lastDmaWriteWordLo;
            lastDmaWriteWordHi <= (_zz_lastDmaWriteWordHi - 16'h0001);
          end
        end
        if(decoder_io_decoded_isSwapBuffer) begin
          lastDmaWriteValid <= 1'b0;
        end
        if(decoder_io_decoded_isDmaWait) begin
          waitDmaLatched <= 1'b1;
          stallWait <= 3'b001;
        end
        if(decoder_io_decoded_isWaitDone) begin
          waitDoneLatched <= 1'b1;
          stallWait <= 3'b010;
          stallWaitMask <= decoder_io_decoded_imm[3 : 0];
        end
        if(decoder_io_decoded_isWaitMsg) begin
          waitMsgLatched <= 1'b1;
          stallWait <= 3'b011;
        end
        if(decoder_io_decoded_isBarrier) begin
          barrierLatched <= 1'b1;
          stallWait <= 3'b100;
        end
        if(decoder_io_decoded_isL2LoadV) begin
          l2ReqReg <= 1'b1;
          l2WrReg <= 1'b0;
          l2AddrReg <= _zz_io_l2_addr;
          l2PendingL1Write <= 1'b1;
          l2L1AddrReg <= (dstVal <<< 4);
          l2WrDataLatched <= 1'b0;
          l2WrReadPending <= 1'b0;
          stallWait <= 3'b101;
        end
        if(decoder_io_decoded_isL2StoreV) begin
          l2ReqReg <= 1'b1;
          l2WrReg <= 1'b1;
          l2AddrReg <= (_zz_l2AddrReg <<< 4);
          l2WrSrcAddrReg <= (src2Val <<< 4);
          l2PendingL1Write <= 1'b0;
          l2WrDataLatched <= 1'b0;
          l2WrReadPending <= 1'b0;
          stallWait <= 3'b101;
        end
      end
      if(argWritePending) begin
        argWritePending <= 1'b0;
      end
      if(when_Sequencer_l1036) begin
        haltedReg <= 1'b1;
      end
      if(when_Sequencer_l1041) begin
        if(when_Sequencer_l1042) begin
          pc <= (pc + 12'h001);
          if(branchTaken) begin
            if(decoder_io_decoded_isCall) begin
              pc <= decoder_io_decoded_imm[11:0];
            end else begin
              if(decoder_io_decoded_isRet) begin
                pc <= _zz_pc;
              end else begin
                pc <= _zz_pc_3[11:0];
              end
            end
            flushNext <= 1'b1;
          end
          if(loopJumpBack) begin
            pc <= loopStack_io_topPc;
            flushNext <= 1'b1;
          end
          if(decoder_io_decoded_isHalt) begin
            pc <= pc;
          end
        end else begin
          if(flushNext) begin
            flushNext <= 1'b0;
            deValid <= 1'b1;
          end else begin
            deValid <= 1'b1;
          end
        end
      end
    end
  end


endmodule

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

module SeqLoopStack (
  input  wire          io_push,
  input  wire          io_pop,
  input  wire          io_decr,
  input  wire [11:0]   io_pushPc,
  input  wire [13:0]   io_pushCount,
  output reg  [11:0]   io_topPc,
  output reg  [3:0]    io_topReg,
  output wire [1:0]    io_depth,
  output wire          io_empty,
  output reg           io_overflow,
  output reg           io_regWen,
  output reg  [3:0]    io_regAddr,
  output reg  [15:0]   io_regData,
  input  wire          clk,
  input  wire          reset
);

  wire       [3:0]    _zz__zz_io_regAddr;
  reg        [11:0]   stackPc_0;
  reg        [11:0]   stackPc_1;
  reg        [11:0]   stackPc_2;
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

  assign _zz__zz_io_regAddr = {2'd0, depthReg};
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
      io_topPc = 12'h0;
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
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      stackPc_0 <= 12'h0;
      stackPc_1 <= 12'h0;
      stackPc_2 <= 12'h0;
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
    end
  end


endmodule

module SeqRegFile (
  input  wire [3:0]    io_raddr1,
  output wire [15:0]   io_rdata1,
  input  wire [3:0]    io_raddr2,
  output wire [15:0]   io_rdata2,
  input  wire [3:0]    io_raddr3,
  output wire [15:0]   io_rdata3,
  input  wire          io_wen,
  input  wire [3:0]    io_waddr,
  input  wire [15:0]   io_wdata,
  output wire [15:0]   io_debugRegs_0,
  output wire [15:0]   io_debugRegs_1,
  output wire [15:0]   io_debugRegs_2,
  output wire [15:0]   io_debugRegs_3,
  output wire [15:0]   io_debugRegs_4,
  output wire [15:0]   io_debugRegs_5,
  output wire [15:0]   io_debugRegs_6,
  output wire [15:0]   io_debugRegs_7,
  output wire [15:0]   io_debugRegs_8,
  output wire [15:0]   io_debugRegs_9,
  output wire [15:0]   io_debugRegs_10,
  output wire [15:0]   io_debugRegs_11,
  output wire [15:0]   io_debugRegs_12,
  output wire [15:0]   io_debugRegs_13,
  output wire [15:0]   io_debugRegs_14,
  output wire [15:0]   io_debugRegs_15,
  input  wire          clk,
  input  wire          reset
);

  reg        [15:0]   _zz_io_rdata1;
  reg        [15:0]   _zz_io_rdata2;
  reg        [15:0]   _zz_io_rdata3;
  reg        [15:0]   regs_0;
  reg        [15:0]   regs_1;
  reg        [15:0]   regs_2;
  reg        [15:0]   regs_3;
  reg        [15:0]   regs_4;
  reg        [15:0]   regs_5;
  reg        [15:0]   regs_6;
  reg        [15:0]   regs_7;
  reg        [15:0]   regs_8;
  reg        [15:0]   regs_9;
  reg        [15:0]   regs_10;
  reg        [15:0]   regs_11;
  reg        [15:0]   regs_12;
  reg        [15:0]   regs_13;
  reg        [15:0]   regs_14;
  reg        [15:0]   regs_15;
  wire                when_SeqRegFile_l27;
  wire       [15:0]   _zz_1;

  always @(*) begin
    case(io_raddr1)
      4'b0000 : _zz_io_rdata1 = regs_0;
      4'b0001 : _zz_io_rdata1 = regs_1;
      4'b0010 : _zz_io_rdata1 = regs_2;
      4'b0011 : _zz_io_rdata1 = regs_3;
      4'b0100 : _zz_io_rdata1 = regs_4;
      4'b0101 : _zz_io_rdata1 = regs_5;
      4'b0110 : _zz_io_rdata1 = regs_6;
      4'b0111 : _zz_io_rdata1 = regs_7;
      4'b1000 : _zz_io_rdata1 = regs_8;
      4'b1001 : _zz_io_rdata1 = regs_9;
      4'b1010 : _zz_io_rdata1 = regs_10;
      4'b1011 : _zz_io_rdata1 = regs_11;
      4'b1100 : _zz_io_rdata1 = regs_12;
      4'b1101 : _zz_io_rdata1 = regs_13;
      4'b1110 : _zz_io_rdata1 = regs_14;
      default : _zz_io_rdata1 = regs_15;
    endcase
  end

  always @(*) begin
    case(io_raddr2)
      4'b0000 : _zz_io_rdata2 = regs_0;
      4'b0001 : _zz_io_rdata2 = regs_1;
      4'b0010 : _zz_io_rdata2 = regs_2;
      4'b0011 : _zz_io_rdata2 = regs_3;
      4'b0100 : _zz_io_rdata2 = regs_4;
      4'b0101 : _zz_io_rdata2 = regs_5;
      4'b0110 : _zz_io_rdata2 = regs_6;
      4'b0111 : _zz_io_rdata2 = regs_7;
      4'b1000 : _zz_io_rdata2 = regs_8;
      4'b1001 : _zz_io_rdata2 = regs_9;
      4'b1010 : _zz_io_rdata2 = regs_10;
      4'b1011 : _zz_io_rdata2 = regs_11;
      4'b1100 : _zz_io_rdata2 = regs_12;
      4'b1101 : _zz_io_rdata2 = regs_13;
      4'b1110 : _zz_io_rdata2 = regs_14;
      default : _zz_io_rdata2 = regs_15;
    endcase
  end

  always @(*) begin
    case(io_raddr3)
      4'b0000 : _zz_io_rdata3 = regs_0;
      4'b0001 : _zz_io_rdata3 = regs_1;
      4'b0010 : _zz_io_rdata3 = regs_2;
      4'b0011 : _zz_io_rdata3 = regs_3;
      4'b0100 : _zz_io_rdata3 = regs_4;
      4'b0101 : _zz_io_rdata3 = regs_5;
      4'b0110 : _zz_io_rdata3 = regs_6;
      4'b0111 : _zz_io_rdata3 = regs_7;
      4'b1000 : _zz_io_rdata3 = regs_8;
      4'b1001 : _zz_io_rdata3 = regs_9;
      4'b1010 : _zz_io_rdata3 = regs_10;
      4'b1011 : _zz_io_rdata3 = regs_11;
      4'b1100 : _zz_io_rdata3 = regs_12;
      4'b1101 : _zz_io_rdata3 = regs_13;
      4'b1110 : _zz_io_rdata3 = regs_14;
      default : _zz_io_rdata3 = regs_15;
    endcase
  end

  assign io_rdata1 = ((io_raddr1 == 4'b0000) ? 16'h0 : _zz_io_rdata1);
  assign io_rdata2 = ((io_raddr2 == 4'b0000) ? 16'h0 : _zz_io_rdata2);
  assign io_rdata3 = ((io_raddr3 == 4'b0000) ? 16'h0 : _zz_io_rdata3);
  assign when_SeqRegFile_l27 = (io_wen && (io_waddr != 4'b0000));
  assign _zz_1 = ({15'd0,1'b1} <<< io_waddr);
  assign io_debugRegs_0 = regs_0;
  assign io_debugRegs_1 = regs_1;
  assign io_debugRegs_2 = regs_2;
  assign io_debugRegs_3 = regs_3;
  assign io_debugRegs_4 = regs_4;
  assign io_debugRegs_5 = regs_5;
  assign io_debugRegs_6 = regs_6;
  assign io_debugRegs_7 = regs_7;
  assign io_debugRegs_8 = regs_8;
  assign io_debugRegs_9 = regs_9;
  assign io_debugRegs_10 = regs_10;
  assign io_debugRegs_11 = regs_11;
  assign io_debugRegs_12 = regs_12;
  assign io_debugRegs_13 = regs_13;
  assign io_debugRegs_14 = regs_14;
  assign io_debugRegs_15 = regs_15;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      regs_0 <= 16'h0;
      regs_1 <= 16'h0;
      regs_2 <= 16'h0;
      regs_3 <= 16'h0;
      regs_4 <= 16'h0;
      regs_5 <= 16'h0;
      regs_6 <= 16'h0;
      regs_7 <= 16'h0;
      regs_8 <= 16'h0;
      regs_9 <= 16'h0;
      regs_10 <= 16'h0;
      regs_11 <= 16'h0;
      regs_12 <= 16'h0;
      regs_13 <= 16'h0;
      regs_14 <= 16'h0;
      regs_15 <= 16'h0;
    end else begin
      if(when_SeqRegFile_l27) begin
        if(_zz_1[0]) begin
          regs_0 <= io_wdata;
        end
        if(_zz_1[1]) begin
          regs_1 <= io_wdata;
        end
        if(_zz_1[2]) begin
          regs_2 <= io_wdata;
        end
        if(_zz_1[3]) begin
          regs_3 <= io_wdata;
        end
        if(_zz_1[4]) begin
          regs_4 <= io_wdata;
        end
        if(_zz_1[5]) begin
          regs_5 <= io_wdata;
        end
        if(_zz_1[6]) begin
          regs_6 <= io_wdata;
        end
        if(_zz_1[7]) begin
          regs_7 <= io_wdata;
        end
        if(_zz_1[8]) begin
          regs_8 <= io_wdata;
        end
        if(_zz_1[9]) begin
          regs_9 <= io_wdata;
        end
        if(_zz_1[10]) begin
          regs_10 <= io_wdata;
        end
        if(_zz_1[11]) begin
          regs_11 <= io_wdata;
        end
        if(_zz_1[12]) begin
          regs_12 <= io_wdata;
        end
        if(_zz_1[13]) begin
          regs_13 <= io_wdata;
        end
        if(_zz_1[14]) begin
          regs_14 <= io_wdata;
        end
        if(_zz_1[15]) begin
          regs_15 <= io_wdata;
        end
      end
    end
  end


endmodule
