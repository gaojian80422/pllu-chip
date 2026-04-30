// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : DmaRequestArbiter
// Git hash  : 612014e9b3650ba2a7b7b6f371745732c8bfdfb4

`timescale 1ns/1ps

module DmaRequestArbiter (
  input  wire          io_plluReq_0,
  input  wire          io_plluReq_1,
  input  wire          io_plluReq_2,
  input  wire          io_plluReq_3,
  input  wire          io_plluReq2d_0,
  input  wire          io_plluReq2d_1,
  input  wire          io_plluReq2d_2,
  input  wire          io_plluReq2d_3,
  input  wire [19:0]   io_plluSrcOfs_0,
  input  wire [19:0]   io_plluSrcOfs_1,
  input  wire [19:0]   io_plluSrcOfs_2,
  input  wire [19:0]   io_plluSrcOfs_3,
  input  wire [19:0]   io_plluDstAddr_0,
  input  wire [19:0]   io_plluDstAddr_1,
  input  wire [19:0]   io_plluDstAddr_2,
  input  wire [19:0]   io_plluDstAddr_3,
  input  wire [9:0]    io_plluLen_0,
  input  wire [9:0]    io_plluLen_1,
  input  wire [9:0]    io_plluLen_2,
  input  wire [9:0]    io_plluLen_3,
  input  wire [1:0]    io_plluBaseSel_0,
  input  wire [1:0]    io_plluBaseSel_1,
  input  wire [1:0]    io_plluBaseSel_2,
  input  wire [1:0]    io_plluBaseSel_3,
  input  wire [1:0]    io_plluDir_0,
  input  wire [1:0]    io_plluDir_1,
  input  wire [1:0]    io_plluDir_2,
  input  wire [1:0]    io_plluDir_3,
  input  wire [15:0]   io_plluDst2d_0,
  input  wire [15:0]   io_plluDst2d_1,
  input  wire [15:0]   io_plluDst2d_2,
  input  wire [15:0]   io_plluDst2d_3,
  input  wire [13:0]   io_plluImm2d_0,
  input  wire [13:0]   io_plluImm2d_1,
  input  wire [13:0]   io_plluImm2d_2,
  input  wire [13:0]   io_plluImm2d_3,
  input  wire [31:0]   io_plluBaseAddr_0,
  input  wire [31:0]   io_plluBaseAddr_1,
  input  wire [31:0]   io_plluBaseAddr_2,
  input  wire [31:0]   io_plluBaseAddr_3,
  output wire          io_outReq,
  output wire          io_outReq2d,
  output wire [19:0]   io_outSrcOfs,
  output wire [19:0]   io_outDstAddr,
  output wire [9:0]    io_outLen,
  output wire [1:0]    io_outBaseSel,
  output wire [1:0]    io_outDir,
  output wire [15:0]   io_outDst2d,
  output wire [13:0]   io_outImm2d,
  output wire [1:0]    io_outPlluId,
  output wire [31:0]   io_outBaseAddr,
  input  wire          io_outDone,
  output wire          io_plluDone_0,
  output wire          io_plluDone_1,
  output wire          io_plluDone_2,
  output wire          io_plluDone_3,
  input  wire          clk,
  input  wire          reset
);

  wire       [1:0]    arb_io_selId;
  wire       [1:0]    arb_io_winId;
  wire                arb_io_anyReq;
  reg                 _zz_io_outReq2d;
  reg        [19:0]   _zz_io_outSrcOfs;
  reg        [19:0]   _zz_io_outDstAddr;
  reg        [9:0]    _zz_io_outLen;
  reg        [1:0]    _zz_io_outBaseSel;
  reg        [1:0]    _zz_io_outDir;
  reg        [15:0]   _zz_io_outDst2d;
  reg        [13:0]   _zz_io_outImm2d;
  reg        [31:0]   _zz_io_outBaseAddr;
  reg                 pendingReq_0;
  reg                 pendingReq_1;
  reg                 pendingReq_2;
  reg                 pendingReq_3;
  reg                 pendingReq2d_0;
  reg                 pendingReq2d_1;
  reg                 pendingReq2d_2;
  reg                 pendingReq2d_3;
  reg        [19:0]   pendingSrcOfs_0;
  reg        [19:0]   pendingSrcOfs_1;
  reg        [19:0]   pendingSrcOfs_2;
  reg        [19:0]   pendingSrcOfs_3;
  reg        [19:0]   pendingDstAddr_0;
  reg        [19:0]   pendingDstAddr_1;
  reg        [19:0]   pendingDstAddr_2;
  reg        [19:0]   pendingDstAddr_3;
  reg        [9:0]    pendingLen_0;
  reg        [9:0]    pendingLen_1;
  reg        [9:0]    pendingLen_2;
  reg        [9:0]    pendingLen_3;
  reg        [1:0]    pendingBaseSel_0;
  reg        [1:0]    pendingBaseSel_1;
  reg        [1:0]    pendingBaseSel_2;
  reg        [1:0]    pendingBaseSel_3;
  reg        [1:0]    pendingDir_0;
  reg        [1:0]    pendingDir_1;
  reg        [1:0]    pendingDir_2;
  reg        [1:0]    pendingDir_3;
  reg        [15:0]   pendingDst2d_0;
  reg        [15:0]   pendingDst2d_1;
  reg        [15:0]   pendingDst2d_2;
  reg        [15:0]   pendingDst2d_3;
  reg        [13:0]   pendingImm2d_0;
  reg        [13:0]   pendingImm2d_1;
  reg        [13:0]   pendingImm2d_2;
  reg        [13:0]   pendingImm2d_3;
  reg        [31:0]   pendingBaseAddr_0;
  reg        [31:0]   pendingBaseAddr_1;
  reg        [31:0]   pendingBaseAddr_2;
  reg        [31:0]   pendingBaseAddr_3;
  wire                when_DmaRequestArbiter_l69;
  wire                when_DmaRequestArbiter_l69_1;
  wire                when_DmaRequestArbiter_l69_2;
  wire                when_DmaRequestArbiter_l69_3;
  reg                 lastSelValid;
  wire                reqPulse;
  wire                when_DmaRequestArbiter_l115;
  wire                when_DmaRequestArbiter_l115_1;
  wire                when_DmaRequestArbiter_l115_2;
  wire                when_DmaRequestArbiter_l115_3;

  RoundRobinArbiter arb (
    .io_req_0  (pendingReq_0     ), //i
    .io_req_1  (pendingReq_1     ), //i
    .io_req_2  (pendingReq_2     ), //i
    .io_req_3  (pendingReq_3     ), //i
    .io_done   (io_outDone       ), //i
    .io_selId  (arb_io_selId[1:0]), //o
    .io_winId  (arb_io_winId[1:0]), //o
    .io_anyReq (arb_io_anyReq    ), //o
    .clk       (clk              ), //i
    .reset     (reset            )  //i
  );
  always @(*) begin
    case(arb_io_selId)
      2'b00 : begin
        _zz_io_outReq2d = pendingReq2d_0;
        _zz_io_outSrcOfs = pendingSrcOfs_0;
        _zz_io_outDstAddr = pendingDstAddr_0;
        _zz_io_outLen = pendingLen_0;
        _zz_io_outBaseSel = pendingBaseSel_0;
        _zz_io_outDir = pendingDir_0;
        _zz_io_outDst2d = pendingDst2d_0;
        _zz_io_outImm2d = pendingImm2d_0;
        _zz_io_outBaseAddr = pendingBaseAddr_0;
      end
      2'b01 : begin
        _zz_io_outReq2d = pendingReq2d_1;
        _zz_io_outSrcOfs = pendingSrcOfs_1;
        _zz_io_outDstAddr = pendingDstAddr_1;
        _zz_io_outLen = pendingLen_1;
        _zz_io_outBaseSel = pendingBaseSel_1;
        _zz_io_outDir = pendingDir_1;
        _zz_io_outDst2d = pendingDst2d_1;
        _zz_io_outImm2d = pendingImm2d_1;
        _zz_io_outBaseAddr = pendingBaseAddr_1;
      end
      2'b10 : begin
        _zz_io_outReq2d = pendingReq2d_2;
        _zz_io_outSrcOfs = pendingSrcOfs_2;
        _zz_io_outDstAddr = pendingDstAddr_2;
        _zz_io_outLen = pendingLen_2;
        _zz_io_outBaseSel = pendingBaseSel_2;
        _zz_io_outDir = pendingDir_2;
        _zz_io_outDst2d = pendingDst2d_2;
        _zz_io_outImm2d = pendingImm2d_2;
        _zz_io_outBaseAddr = pendingBaseAddr_2;
      end
      default : begin
        _zz_io_outReq2d = pendingReq2d_3;
        _zz_io_outSrcOfs = pendingSrcOfs_3;
        _zz_io_outDstAddr = pendingDstAddr_3;
        _zz_io_outLen = pendingLen_3;
        _zz_io_outBaseSel = pendingBaseSel_3;
        _zz_io_outDir = pendingDir_3;
        _zz_io_outDst2d = pendingDst2d_3;
        _zz_io_outImm2d = pendingImm2d_3;
        _zz_io_outBaseAddr = pendingBaseAddr_3;
      end
    endcase
  end

  assign when_DmaRequestArbiter_l69 = (io_plluReq_0 || io_plluReq2d_0);
  assign when_DmaRequestArbiter_l69_1 = (io_plluReq_1 || io_plluReq2d_1);
  assign when_DmaRequestArbiter_l69_2 = (io_plluReq_2 || io_plluReq2d_2);
  assign when_DmaRequestArbiter_l69_3 = (io_plluReq_3 || io_plluReq2d_3);
  assign reqPulse = (arb_io_anyReq && (! lastSelValid));
  assign io_outReq = reqPulse;
  assign io_outReq2d = _zz_io_outReq2d;
  assign io_outSrcOfs = _zz_io_outSrcOfs;
  assign io_outDstAddr = _zz_io_outDstAddr;
  assign io_outLen = _zz_io_outLen;
  assign io_outBaseSel = _zz_io_outBaseSel;
  assign io_outDir = _zz_io_outDir;
  assign io_outDst2d = _zz_io_outDst2d;
  assign io_outImm2d = _zz_io_outImm2d;
  assign io_outPlluId = arb_io_selId;
  assign io_outBaseAddr = _zz_io_outBaseAddr;
  assign when_DmaRequestArbiter_l115 = (io_outDone && (arb_io_winId == 2'b00));
  assign when_DmaRequestArbiter_l115_1 = (io_outDone && (arb_io_winId == 2'b01));
  assign when_DmaRequestArbiter_l115_2 = (io_outDone && (arb_io_winId == 2'b10));
  assign when_DmaRequestArbiter_l115_3 = (io_outDone && (arb_io_winId == 2'b11));
  assign io_plluDone_0 = (io_outDone && (arb_io_winId == 2'b00));
  assign io_plluDone_1 = (io_outDone && (arb_io_winId == 2'b01));
  assign io_plluDone_2 = (io_outDone && (arb_io_winId == 2'b10));
  assign io_plluDone_3 = (io_outDone && (arb_io_winId == 2'b11));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      pendingReq_0 <= 1'b0;
      pendingReq_1 <= 1'b0;
      pendingReq_2 <= 1'b0;
      pendingReq_3 <= 1'b0;
      pendingReq2d_0 <= 1'b0;
      pendingReq2d_1 <= 1'b0;
      pendingReq2d_2 <= 1'b0;
      pendingReq2d_3 <= 1'b0;
      pendingSrcOfs_0 <= 20'h0;
      pendingSrcOfs_1 <= 20'h0;
      pendingSrcOfs_2 <= 20'h0;
      pendingSrcOfs_3 <= 20'h0;
      pendingDstAddr_0 <= 20'h0;
      pendingDstAddr_1 <= 20'h0;
      pendingDstAddr_2 <= 20'h0;
      pendingDstAddr_3 <= 20'h0;
      pendingLen_0 <= 10'h0;
      pendingLen_1 <= 10'h0;
      pendingLen_2 <= 10'h0;
      pendingLen_3 <= 10'h0;
      pendingBaseSel_0 <= 2'b00;
      pendingBaseSel_1 <= 2'b00;
      pendingBaseSel_2 <= 2'b00;
      pendingBaseSel_3 <= 2'b00;
      pendingDir_0 <= 2'b00;
      pendingDir_1 <= 2'b00;
      pendingDir_2 <= 2'b00;
      pendingDir_3 <= 2'b00;
      pendingDst2d_0 <= 16'h0;
      pendingDst2d_1 <= 16'h0;
      pendingDst2d_2 <= 16'h0;
      pendingDst2d_3 <= 16'h0;
      pendingImm2d_0 <= 14'h0;
      pendingImm2d_1 <= 14'h0;
      pendingImm2d_2 <= 14'h0;
      pendingImm2d_3 <= 14'h0;
      pendingBaseAddr_0 <= 32'h0;
      pendingBaseAddr_1 <= 32'h0;
      pendingBaseAddr_2 <= 32'h0;
      pendingBaseAddr_3 <= 32'h0;
      lastSelValid <= 1'b0;
    end else begin
      if(when_DmaRequestArbiter_l69) begin
        pendingReq_0 <= 1'b1;
        pendingReq2d_0 <= io_plluReq2d_0;
        pendingSrcOfs_0 <= io_plluSrcOfs_0;
        pendingDstAddr_0 <= io_plluDstAddr_0;
        pendingLen_0 <= io_plluLen_0;
        pendingBaseSel_0 <= io_plluBaseSel_0;
        pendingDir_0 <= io_plluDir_0;
        pendingDst2d_0 <= io_plluDst2d_0;
        pendingImm2d_0 <= io_plluImm2d_0;
        pendingBaseAddr_0 <= io_plluBaseAddr_0;
      end
      if(when_DmaRequestArbiter_l69_1) begin
        pendingReq_1 <= 1'b1;
        pendingReq2d_1 <= io_plluReq2d_1;
        pendingSrcOfs_1 <= io_plluSrcOfs_1;
        pendingDstAddr_1 <= io_plluDstAddr_1;
        pendingLen_1 <= io_plluLen_1;
        pendingBaseSel_1 <= io_plluBaseSel_1;
        pendingDir_1 <= io_plluDir_1;
        pendingDst2d_1 <= io_plluDst2d_1;
        pendingImm2d_1 <= io_plluImm2d_1;
        pendingBaseAddr_1 <= io_plluBaseAddr_1;
      end
      if(when_DmaRequestArbiter_l69_2) begin
        pendingReq_2 <= 1'b1;
        pendingReq2d_2 <= io_plluReq2d_2;
        pendingSrcOfs_2 <= io_plluSrcOfs_2;
        pendingDstAddr_2 <= io_plluDstAddr_2;
        pendingLen_2 <= io_plluLen_2;
        pendingBaseSel_2 <= io_plluBaseSel_2;
        pendingDir_2 <= io_plluDir_2;
        pendingDst2d_2 <= io_plluDst2d_2;
        pendingImm2d_2 <= io_plluImm2d_2;
        pendingBaseAddr_2 <= io_plluBaseAddr_2;
      end
      if(when_DmaRequestArbiter_l69_3) begin
        pendingReq_3 <= 1'b1;
        pendingReq2d_3 <= io_plluReq2d_3;
        pendingSrcOfs_3 <= io_plluSrcOfs_3;
        pendingDstAddr_3 <= io_plluDstAddr_3;
        pendingLen_3 <= io_plluLen_3;
        pendingBaseSel_3 <= io_plluBaseSel_3;
        pendingDir_3 <= io_plluDir_3;
        pendingDst2d_3 <= io_plluDst2d_3;
        pendingImm2d_3 <= io_plluImm2d_3;
        pendingBaseAddr_3 <= io_plluBaseAddr_3;
      end
      if(arb_io_anyReq) begin
        lastSelValid <= 1'b1;
      end
      if(io_outDone) begin
        lastSelValid <= 1'b0;
      end
      if(when_DmaRequestArbiter_l115) begin
        pendingReq_0 <= 1'b0;
      end
      if(when_DmaRequestArbiter_l115_1) begin
        pendingReq_1 <= 1'b0;
      end
      if(when_DmaRequestArbiter_l115_2) begin
        pendingReq_2 <= 1'b0;
      end
      if(when_DmaRequestArbiter_l115_3) begin
        pendingReq_3 <= 1'b0;
      end
    end
  end


endmodule

module RoundRobinArbiter (
  input  wire          io_req_0,
  input  wire          io_req_1,
  input  wire          io_req_2,
  input  wire          io_req_3,
  input  wire          io_done,
  output wire [1:0]    io_selId,
  output wire [1:0]    io_winId,
  output wire          io_anyReq,
  input  wire          clk,
  input  wire          reset
);

  wire       [2:0]    _zz__zz_selId;
  wire       [2:0]    _zz__zz_selId_1;
  wire       [3:0]    _zz__zz_selId_2;
  wire       [3:0]    _zz__zz_selId_3;
  wire       [2:0]    _zz__zz_selId_4;
  reg                 _zz_when_RoundRobinArbiter_l36;
  wire       [2:0]    _zz__zz_selId_1_1;
  wire       [2:0]    _zz__zz_selId_1_2;
  wire       [3:0]    _zz__zz_selId_1_3;
  wire       [3:0]    _zz__zz_selId_1_4;
  wire       [2:0]    _zz__zz_selId_1_5;
  reg                 _zz_when_RoundRobinArbiter_l36_1;
  wire       [2:0]    _zz__zz_selId_2_1;
  wire       [2:0]    _zz__zz_selId_2_2;
  wire       [3:0]    _zz__zz_selId_2_3;
  wire       [3:0]    _zz__zz_selId_2_4;
  wire       [2:0]    _zz__zz_selId_2_5;
  reg                 _zz_when_RoundRobinArbiter_l36_2;
  wire       [2:0]    _zz__zz_selId_3_1;
  wire       [2:0]    _zz__zz_selId_3_2;
  wire       [3:0]    _zz__zz_selId_3_3;
  wire       [3:0]    _zz__zz_selId_3_4;
  wire       [2:0]    _zz__zz_selId_3_5;
  reg                 _zz_when_RoundRobinArbiter_l36_3;
  wire       [2:0]    _zz__zz_rrPtr;
  reg        [1:0]    rrPtr;
  reg        [1:0]    selId;
  wire       [1:0]    _zz_selId;
  wire                when_RoundRobinArbiter_l36;
  wire       [1:0]    _zz_selId_1;
  wire                when_RoundRobinArbiter_l36_1;
  wire       [1:0]    _zz_selId_2;
  wire                when_RoundRobinArbiter_l36_2;
  wire       [1:0]    _zz_selId_3;
  wire                when_RoundRobinArbiter_l36_3;
  wire                anyReq;
  reg        [1:0]    winId;
  reg                 granted;
  wire                when_RoundRobinArbiter_l52;
  reg                 donePrev;
  wire                doneRise;
  wire       [2:0]    _zz_rrPtr;
  wire                when_RoundRobinArbiter_l65;

  assign _zz__zz_selId = (_zz__zz_selId_1 % 3'b100);
  assign _zz__zz_selId_2 = (_zz__zz_selId_3 + {1'b0,3'b011});
  assign _zz__zz_selId_1 = _zz__zz_selId_2[2:0];
  assign _zz__zz_selId_4 = {1'b0,rrPtr};
  assign _zz__zz_selId_3 = {1'd0, _zz__zz_selId_4};
  assign _zz__zz_selId_1_1 = (_zz__zz_selId_1_2 % 3'b100);
  assign _zz__zz_selId_1_3 = (_zz__zz_selId_1_4 + {1'b0,3'b010});
  assign _zz__zz_selId_1_2 = _zz__zz_selId_1_3[2:0];
  assign _zz__zz_selId_1_5 = {1'b0,rrPtr};
  assign _zz__zz_selId_1_4 = {1'd0, _zz__zz_selId_1_5};
  assign _zz__zz_selId_2_1 = (_zz__zz_selId_2_2 % 3'b100);
  assign _zz__zz_selId_2_3 = (_zz__zz_selId_2_4 + {1'b0,3'b001});
  assign _zz__zz_selId_2_2 = _zz__zz_selId_2_3[2:0];
  assign _zz__zz_selId_2_5 = {1'b0,rrPtr};
  assign _zz__zz_selId_2_4 = {1'd0, _zz__zz_selId_2_5};
  assign _zz__zz_selId_3_1 = (_zz__zz_selId_3_2 % 3'b100);
  assign _zz__zz_selId_3_3 = (_zz__zz_selId_3_4 + {1'b0,3'b000});
  assign _zz__zz_selId_3_2 = _zz__zz_selId_3_3[2:0];
  assign _zz__zz_selId_3_5 = {1'b0,rrPtr};
  assign _zz__zz_selId_3_4 = {1'd0, _zz__zz_selId_3_5};
  assign _zz__zz_rrPtr = {1'd0, winId};
  always @(*) begin
    case(_zz_selId)
      2'b00 : _zz_when_RoundRobinArbiter_l36 = io_req_0;
      2'b01 : _zz_when_RoundRobinArbiter_l36 = io_req_1;
      2'b10 : _zz_when_RoundRobinArbiter_l36 = io_req_2;
      default : _zz_when_RoundRobinArbiter_l36 = io_req_3;
    endcase
  end

  always @(*) begin
    case(_zz_selId_1)
      2'b00 : _zz_when_RoundRobinArbiter_l36_1 = io_req_0;
      2'b01 : _zz_when_RoundRobinArbiter_l36_1 = io_req_1;
      2'b10 : _zz_when_RoundRobinArbiter_l36_1 = io_req_2;
      default : _zz_when_RoundRobinArbiter_l36_1 = io_req_3;
    endcase
  end

  always @(*) begin
    case(_zz_selId_2)
      2'b00 : _zz_when_RoundRobinArbiter_l36_2 = io_req_0;
      2'b01 : _zz_when_RoundRobinArbiter_l36_2 = io_req_1;
      2'b10 : _zz_when_RoundRobinArbiter_l36_2 = io_req_2;
      default : _zz_when_RoundRobinArbiter_l36_2 = io_req_3;
    endcase
  end

  always @(*) begin
    case(_zz_selId_3)
      2'b00 : _zz_when_RoundRobinArbiter_l36_3 = io_req_0;
      2'b01 : _zz_when_RoundRobinArbiter_l36_3 = io_req_1;
      2'b10 : _zz_when_RoundRobinArbiter_l36_3 = io_req_2;
      default : _zz_when_RoundRobinArbiter_l36_3 = io_req_3;
    endcase
  end

  always @(*) begin
    selId = 2'b00;
    if(when_RoundRobinArbiter_l36) begin
      selId = _zz_selId;
    end
    if(when_RoundRobinArbiter_l36_1) begin
      selId = _zz_selId_1;
    end
    if(when_RoundRobinArbiter_l36_2) begin
      selId = _zz_selId_2;
    end
    if(when_RoundRobinArbiter_l36_3) begin
      selId = _zz_selId_3;
    end
  end

  assign _zz_selId = _zz__zz_selId[1:0];
  assign when_RoundRobinArbiter_l36 = _zz_when_RoundRobinArbiter_l36;
  assign _zz_selId_1 = _zz__zz_selId_1_1[1:0];
  assign when_RoundRobinArbiter_l36_1 = _zz_when_RoundRobinArbiter_l36_1;
  assign _zz_selId_2 = _zz__zz_selId_2_1[1:0];
  assign when_RoundRobinArbiter_l36_2 = _zz_when_RoundRobinArbiter_l36_2;
  assign _zz_selId_3 = _zz__zz_selId_3_1[1:0];
  assign when_RoundRobinArbiter_l36_3 = _zz_when_RoundRobinArbiter_l36_3;
  assign anyReq = (((io_req_0 || io_req_1) || io_req_2) || io_req_3);
  assign when_RoundRobinArbiter_l52 = (anyReq && (! granted));
  assign doneRise = (io_done && (! donePrev));
  assign _zz_rrPtr = (_zz__zz_rrPtr + 3'b001);
  assign when_RoundRobinArbiter_l65 = (3'b100 <= _zz_rrPtr);
  assign io_selId = selId;
  assign io_winId = winId;
  assign io_anyReq = anyReq;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      rrPtr <= 2'b00;
      winId <= 2'b00;
      granted <= 1'b0;
      donePrev <= 1'b0;
    end else begin
      if(when_RoundRobinArbiter_l52) begin
        winId <= selId;
        granted <= 1'b1;
      end
      if(io_done) begin
        granted <= 1'b0;
      end
      donePrev <= io_done;
      if(doneRise) begin
        if(when_RoundRobinArbiter_l65) begin
          rrPtr <= 2'b00;
        end else begin
          rrPtr <= _zz_rrPtr[1:0];
        end
      end
    end
  end


endmodule
