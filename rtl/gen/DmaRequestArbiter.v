// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : DmaRequestArbiter
// Git hash  : 379b308fce8054166c1c9d70a8a238cf180e5c5f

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
  input  wire [15:0]   io_plluSrcOfs_0,
  input  wire [15:0]   io_plluSrcOfs_1,
  input  wire [15:0]   io_plluSrcOfs_2,
  input  wire [15:0]   io_plluSrcOfs_3,
  input  wire [15:0]   io_plluDstAddr_0,
  input  wire [15:0]   io_plluDstAddr_1,
  input  wire [15:0]   io_plluDstAddr_2,
  input  wire [15:0]   io_plluDstAddr_3,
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
  output wire          io_outReq,
  output wire          io_outReq2d,
  output wire [15:0]   io_outSrcOfs,
  output wire [15:0]   io_outDstAddr,
  output wire [9:0]    io_outLen,
  output wire [1:0]    io_outBaseSel,
  output wire [1:0]    io_outDir,
  output wire [15:0]   io_outDst2d,
  output wire [13:0]   io_outImm2d,
  output wire [1:0]    io_outPlluId,
  input  wire          io_outDone,
  output wire          io_plluDone_0,
  output wire          io_plluDone_1,
  output wire          io_plluDone_2,
  output wire          io_plluDone_3,
  input  wire          clk,
  input  wire          reset
);

  wire       [2:0]    _zz__zz_selId;
  wire       [2:0]    _zz__zz_selId_1;
  wire       [3:0]    _zz__zz_selId_2;
  wire       [3:0]    _zz__zz_selId_3;
  wire       [2:0]    _zz__zz_selId_4;
  reg                 _zz_when_DmaRequestArbiter_l61;
  wire       [2:0]    _zz__zz_selId_1_1;
  wire       [2:0]    _zz__zz_selId_1_2;
  wire       [3:0]    _zz__zz_selId_1_3;
  wire       [3:0]    _zz__zz_selId_1_4;
  wire       [2:0]    _zz__zz_selId_1_5;
  reg                 _zz_when_DmaRequestArbiter_l61_1;
  wire       [2:0]    _zz__zz_selId_2_1;
  wire       [2:0]    _zz__zz_selId_2_2;
  wire       [3:0]    _zz__zz_selId_2_3;
  wire       [3:0]    _zz__zz_selId_2_4;
  wire       [2:0]    _zz__zz_selId_2_5;
  reg                 _zz_when_DmaRequestArbiter_l61_2;
  wire       [2:0]    _zz__zz_selId_3_1;
  wire       [2:0]    _zz__zz_selId_3_2;
  wire       [3:0]    _zz__zz_selId_3_3;
  wire       [3:0]    _zz__zz_selId_3_4;
  wire       [2:0]    _zz__zz_selId_3_5;
  reg                 _zz_when_DmaRequestArbiter_l61_3;
  reg                 _zz_io_outReq2d;
  reg        [15:0]   _zz_io_outSrcOfs;
  reg        [15:0]   _zz_io_outDstAddr;
  reg        [9:0]    _zz_io_outLen;
  reg        [1:0]    _zz_io_outBaseSel;
  reg        [1:0]    _zz_io_outDir;
  reg        [15:0]   _zz_io_outDst2d;
  reg        [13:0]   _zz_io_outImm2d;
  wire       [2:0]    _zz__zz_rrPtr;
  reg        [1:0]    rrPtr;
  reg        [1:0]    selId;
  wire       [1:0]    _zz_selId;
  wire                when_DmaRequestArbiter_l61;
  wire       [1:0]    _zz_selId_1;
  wire                when_DmaRequestArbiter_l61_1;
  wire       [1:0]    _zz_selId_2;
  wire                when_DmaRequestArbiter_l61_2;
  wire       [1:0]    _zz_selId_3;
  wire                when_DmaRequestArbiter_l61_3;
  wire                anyReq;
  reg        [1:0]    winId;
  reg                 outDonePrev;
  wire                outDoneRise;
  wire                when_DmaRequestArbiter_l94;
  wire       [2:0]    _zz_rrPtr;
  wire                when_DmaRequestArbiter_l110;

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
      2'b00 : _zz_when_DmaRequestArbiter_l61 = io_plluReq_0;
      2'b01 : _zz_when_DmaRequestArbiter_l61 = io_plluReq_1;
      2'b10 : _zz_when_DmaRequestArbiter_l61 = io_plluReq_2;
      default : _zz_when_DmaRequestArbiter_l61 = io_plluReq_3;
    endcase
  end

  always @(*) begin
    case(_zz_selId_1)
      2'b00 : _zz_when_DmaRequestArbiter_l61_1 = io_plluReq_0;
      2'b01 : _zz_when_DmaRequestArbiter_l61_1 = io_plluReq_1;
      2'b10 : _zz_when_DmaRequestArbiter_l61_1 = io_plluReq_2;
      default : _zz_when_DmaRequestArbiter_l61_1 = io_plluReq_3;
    endcase
  end

  always @(*) begin
    case(_zz_selId_2)
      2'b00 : _zz_when_DmaRequestArbiter_l61_2 = io_plluReq_0;
      2'b01 : _zz_when_DmaRequestArbiter_l61_2 = io_plluReq_1;
      2'b10 : _zz_when_DmaRequestArbiter_l61_2 = io_plluReq_2;
      default : _zz_when_DmaRequestArbiter_l61_2 = io_plluReq_3;
    endcase
  end

  always @(*) begin
    case(_zz_selId_3)
      2'b00 : _zz_when_DmaRequestArbiter_l61_3 = io_plluReq_0;
      2'b01 : _zz_when_DmaRequestArbiter_l61_3 = io_plluReq_1;
      2'b10 : _zz_when_DmaRequestArbiter_l61_3 = io_plluReq_2;
      default : _zz_when_DmaRequestArbiter_l61_3 = io_plluReq_3;
    endcase
  end

  always @(*) begin
    case(selId)
      2'b00 : begin
        _zz_io_outReq2d = io_plluReq2d_0;
        _zz_io_outSrcOfs = io_plluSrcOfs_0;
        _zz_io_outDstAddr = io_plluDstAddr_0;
        _zz_io_outLen = io_plluLen_0;
        _zz_io_outBaseSel = io_plluBaseSel_0;
        _zz_io_outDir = io_plluDir_0;
        _zz_io_outDst2d = io_plluDst2d_0;
        _zz_io_outImm2d = io_plluImm2d_0;
      end
      2'b01 : begin
        _zz_io_outReq2d = io_plluReq2d_1;
        _zz_io_outSrcOfs = io_plluSrcOfs_1;
        _zz_io_outDstAddr = io_plluDstAddr_1;
        _zz_io_outLen = io_plluLen_1;
        _zz_io_outBaseSel = io_plluBaseSel_1;
        _zz_io_outDir = io_plluDir_1;
        _zz_io_outDst2d = io_plluDst2d_1;
        _zz_io_outImm2d = io_plluImm2d_1;
      end
      2'b10 : begin
        _zz_io_outReq2d = io_plluReq2d_2;
        _zz_io_outSrcOfs = io_plluSrcOfs_2;
        _zz_io_outDstAddr = io_plluDstAddr_2;
        _zz_io_outLen = io_plluLen_2;
        _zz_io_outBaseSel = io_plluBaseSel_2;
        _zz_io_outDir = io_plluDir_2;
        _zz_io_outDst2d = io_plluDst2d_2;
        _zz_io_outImm2d = io_plluImm2d_2;
      end
      default : begin
        _zz_io_outReq2d = io_plluReq2d_3;
        _zz_io_outSrcOfs = io_plluSrcOfs_3;
        _zz_io_outDstAddr = io_plluDstAddr_3;
        _zz_io_outLen = io_plluLen_3;
        _zz_io_outBaseSel = io_plluBaseSel_3;
        _zz_io_outDir = io_plluDir_3;
        _zz_io_outDst2d = io_plluDst2d_3;
        _zz_io_outImm2d = io_plluImm2d_3;
      end
    endcase
  end

  always @(*) begin
    selId = 2'b00;
    if(when_DmaRequestArbiter_l61) begin
      selId = _zz_selId;
    end
    if(when_DmaRequestArbiter_l61_1) begin
      selId = _zz_selId_1;
    end
    if(when_DmaRequestArbiter_l61_2) begin
      selId = _zz_selId_2;
    end
    if(when_DmaRequestArbiter_l61_3) begin
      selId = _zz_selId_3;
    end
  end

  assign _zz_selId = _zz__zz_selId[1:0];
  assign when_DmaRequestArbiter_l61 = _zz_when_DmaRequestArbiter_l61;
  assign _zz_selId_1 = _zz__zz_selId_1_1[1:0];
  assign when_DmaRequestArbiter_l61_1 = _zz_when_DmaRequestArbiter_l61_1;
  assign _zz_selId_2 = _zz__zz_selId_2_1[1:0];
  assign when_DmaRequestArbiter_l61_2 = _zz_when_DmaRequestArbiter_l61_2;
  assign _zz_selId_3 = _zz__zz_selId_3_1[1:0];
  assign when_DmaRequestArbiter_l61_3 = _zz_when_DmaRequestArbiter_l61_3;
  assign anyReq = (((io_plluReq_0 || io_plluReq_1) || io_plluReq_2) || io_plluReq_3);
  assign io_outReq = anyReq;
  assign io_outReq2d = _zz_io_outReq2d;
  assign io_outSrcOfs = _zz_io_outSrcOfs;
  assign io_outDstAddr = _zz_io_outDstAddr;
  assign io_outLen = _zz_io_outLen;
  assign io_outBaseSel = _zz_io_outBaseSel;
  assign io_outDir = _zz_io_outDir;
  assign io_outDst2d = _zz_io_outDst2d;
  assign io_outImm2d = _zz_io_outImm2d;
  assign io_outPlluId = selId;
  assign outDoneRise = (io_outDone && (! outDonePrev));
  assign when_DmaRequestArbiter_l94 = (anyReq && (! io_outDone));
  assign io_plluDone_0 = (io_outDone && (winId == 2'b00));
  assign io_plluDone_1 = (io_outDone && (winId == 2'b01));
  assign io_plluDone_2 = (io_outDone && (winId == 2'b10));
  assign io_plluDone_3 = (io_outDone && (winId == 2'b11));
  assign _zz_rrPtr = (_zz__zz_rrPtr + 3'b001);
  assign when_DmaRequestArbiter_l110 = (3'b100 <= _zz_rrPtr);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      rrPtr <= 2'b00;
      winId <= 2'b00;
      outDonePrev <= 1'b0;
    end else begin
      outDonePrev <= io_outDone;
      if(when_DmaRequestArbiter_l94) begin
        winId <= selId;
      end
      if(outDoneRise) begin
        if(when_DmaRequestArbiter_l110) begin
          rrPtr <= 2'b00;
        end else begin
          rrPtr <= _zz_rrPtr[1:0];
        end
      end
    end
  end


endmodule
