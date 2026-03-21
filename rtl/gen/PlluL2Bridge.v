// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : PlluL2Bridge
// Git hash  : 53f3b02d0f103632b2b3296619308d791186d1d4

`timescale 1ns/1ps

module PlluL2Bridge (
  input  wire          io_plluReq_0,
  input  wire          io_plluReq_1,
  input  wire          io_plluReq_2,
  input  wire          io_plluReq_3,
  input  wire          io_plluWr_0,
  input  wire          io_plluWr_1,
  input  wire          io_plluWr_2,
  input  wire          io_plluWr_3,
  input  wire [22:0]   io_plluAddr_0,
  input  wire [22:0]   io_plluAddr_1,
  input  wire [22:0]   io_plluAddr_2,
  input  wire [22:0]   io_plluAddr_3,
  input  wire [127:0]  io_plluWrData_0,
  input  wire [127:0]  io_plluWrData_1,
  input  wire [127:0]  io_plluWrData_2,
  input  wire [127:0]  io_plluWrData_3,
  output wire [127:0]  io_plluRdData_0,
  output wire [127:0]  io_plluRdData_1,
  output wire [127:0]  io_plluRdData_2,
  output wire [127:0]  io_plluRdData_3,
  output wire          io_plluGrant_0,
  output wire          io_plluGrant_1,
  output wire          io_plluGrant_2,
  output wire          io_plluGrant_3,
  output wire          io_l2Req,
  output wire          io_l2Wr,
  output wire [22:0]   io_l2Addr,
  output wire [127:0]  io_l2WrData,
  input  wire [127:0]  io_l2RdData,
  input  wire          io_l2Grant,
  input  wire          clk,
  input  wire          reset
);

  wire                arb_io_done;
  wire       [1:0]    arb_io_selId;
  wire       [1:0]    arb_io_winId;
  wire                arb_io_anyReq;
  reg                 _zz_isWriteReq;
  reg        [22:0]   _zz_io_l2Addr;
  reg        [127:0]  _zz_io_l2WrData;
  wire                isWriteReq;
  reg                 readGrantPending;
  reg        [1:0]    readWinIdReg;
  wire                when_PlluL2Bridge_l50;
  wire                isWriteGrant;

  RoundRobinArbiter arb (
    .io_req_0  (io_plluReq_0     ), //i
    .io_req_1  (io_plluReq_1     ), //i
    .io_req_2  (io_plluReq_2     ), //i
    .io_req_3  (io_plluReq_3     ), //i
    .io_done   (arb_io_done      ), //i
    .io_selId  (arb_io_selId[1:0]), //o
    .io_winId  (arb_io_winId[1:0]), //o
    .io_anyReq (arb_io_anyReq    ), //o
    .clk       (clk              ), //i
    .reset     (reset            )  //i
  );
  always @(*) begin
    case(arb_io_selId)
      2'b00 : begin
        _zz_isWriteReq = io_plluWr_0;
        _zz_io_l2Addr = io_plluAddr_0;
        _zz_io_l2WrData = io_plluWrData_0;
      end
      2'b01 : begin
        _zz_isWriteReq = io_plluWr_1;
        _zz_io_l2Addr = io_plluAddr_1;
        _zz_io_l2WrData = io_plluWrData_1;
      end
      2'b10 : begin
        _zz_isWriteReq = io_plluWr_2;
        _zz_io_l2Addr = io_plluAddr_2;
        _zz_io_l2WrData = io_plluWrData_2;
      end
      default : begin
        _zz_isWriteReq = io_plluWr_3;
        _zz_io_l2Addr = io_plluAddr_3;
        _zz_io_l2WrData = io_plluWrData_3;
      end
    endcase
  end

  assign io_l2Req = arb_io_anyReq;
  assign isWriteReq = _zz_isWriteReq;
  assign io_l2Wr = isWriteReq;
  assign io_l2Addr = _zz_io_l2Addr;
  assign io_l2WrData = _zz_io_l2WrData;
  assign when_PlluL2Bridge_l50 = (io_l2Grant && (! isWriteReq));
  assign isWriteGrant = (io_l2Grant && isWriteReq);
  assign arb_io_done = (isWriteGrant || readGrantPending);
  assign io_plluGrant_0 = ((readGrantPending && (readWinIdReg == 2'b00)) || (isWriteGrant && (arb_io_winId == 2'b00)));
  assign io_plluGrant_1 = ((readGrantPending && (readWinIdReg == 2'b01)) || (isWriteGrant && (arb_io_winId == 2'b01)));
  assign io_plluGrant_2 = ((readGrantPending && (readWinIdReg == 2'b10)) || (isWriteGrant && (arb_io_winId == 2'b10)));
  assign io_plluGrant_3 = ((readGrantPending && (readWinIdReg == 2'b11)) || (isWriteGrant && (arb_io_winId == 2'b11)));
  assign io_plluRdData_0 = io_l2RdData;
  assign io_plluRdData_1 = io_l2RdData;
  assign io_plluRdData_2 = io_l2RdData;
  assign io_plluRdData_3 = io_l2RdData;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      readGrantPending <= 1'b0;
    end else begin
      if(when_PlluL2Bridge_l50) begin
        readGrantPending <= 1'b1;
      end
      if(readGrantPending) begin
        readGrantPending <= 1'b0;
      end
    end
  end

  always @(posedge clk) begin
    if(when_PlluL2Bridge_l50) begin
      readWinIdReg <= arb_io_winId;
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
  wire                when_RoundRobinArbiter_l45;
  reg                 donePrev;
  wire                doneRise;
  wire       [2:0]    _zz_rrPtr;
  wire                when_RoundRobinArbiter_l54;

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
  assign when_RoundRobinArbiter_l45 = (anyReq && (! io_done));
  assign doneRise = (io_done && (! donePrev));
  assign _zz_rrPtr = (_zz__zz_rrPtr + 3'b001);
  assign when_RoundRobinArbiter_l54 = (3'b100 <= _zz_rrPtr);
  assign io_selId = selId;
  assign io_winId = winId;
  assign io_anyReq = anyReq;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      rrPtr <= 2'b00;
      winId <= 2'b00;
      donePrev <= 1'b0;
    end else begin
      if(when_RoundRobinArbiter_l45) begin
        winId <= selId;
      end
      donePrev <= io_done;
      if(doneRise) begin
        if(when_RoundRobinArbiter_l54) begin
          rrPtr <= 2'b00;
        end else begin
          rrPtr <= _zz_rrPtr[1:0];
        end
      end
    end
  end


endmodule
