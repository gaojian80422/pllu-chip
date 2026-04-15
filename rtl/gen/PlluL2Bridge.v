// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : PlluL2Bridge
// Git hash  : a1a83a060744b57b1c43bbcfbaa9b90ea0c2e956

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

  wire       [2:0]    _zz__zz_selId;
  wire       [2:0]    _zz__zz_selId_1;
  wire       [3:0]    _zz__zz_selId_2;
  wire       [3:0]    _zz__zz_selId_3;
  wire       [2:0]    _zz__zz_selId_4;
  reg                 _zz_when_PlluL2Bridge_l50;
  wire       [2:0]    _zz__zz_selId_1_1;
  wire       [2:0]    _zz__zz_selId_1_2;
  wire       [3:0]    _zz__zz_selId_1_3;
  wire       [3:0]    _zz__zz_selId_1_4;
  wire       [2:0]    _zz__zz_selId_1_5;
  reg                 _zz_when_PlluL2Bridge_l50_1;
  wire       [2:0]    _zz__zz_selId_2_1;
  wire       [2:0]    _zz__zz_selId_2_2;
  wire       [3:0]    _zz__zz_selId_2_3;
  wire       [3:0]    _zz__zz_selId_2_4;
  wire       [2:0]    _zz__zz_selId_2_5;
  reg                 _zz_when_PlluL2Bridge_l50_2;
  wire       [2:0]    _zz__zz_selId_3_1;
  wire       [2:0]    _zz__zz_selId_3_2;
  wire       [3:0]    _zz__zz_selId_3_3;
  wire       [3:0]    _zz__zz_selId_3_4;
  wire       [2:0]    _zz__zz_selId_3_5;
  reg                 _zz_when_PlluL2Bridge_l50_3;
  reg                 _zz_isWriteReq;
  reg        [22:0]   _zz_io_l2Addr;
  reg        [127:0]  _zz_io_l2WrData;
  wire       [2:0]    _zz__zz_rrPtr;
  reg        [1:0]    rrPtr;
  reg        [1:0]    selId;
  wire       [1:0]    _zz_selId;
  wire                when_PlluL2Bridge_l50;
  wire       [1:0]    _zz_selId_1;
  wire                when_PlluL2Bridge_l50_1;
  wire       [1:0]    _zz_selId_2;
  wire                when_PlluL2Bridge_l50_2;
  wire       [1:0]    _zz_selId_3;
  wire                when_PlluL2Bridge_l50_3;
  wire                anyReq;
  wire                isWriteReq;
  wire                isWriteGrant;
  reg                 readGrantPending;
  reg        [1:0]    readWinIdReg;
  wire                when_PlluL2Bridge_l76;
  wire       [2:0]    _zz_rrPtr;
  wire                when_PlluL2Bridge_l99;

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
  assign _zz__zz_rrPtr = {1'd0, selId};
  always @(*) begin
    case(_zz_selId)
      2'b00 : _zz_when_PlluL2Bridge_l50 = io_plluReq_0;
      2'b01 : _zz_when_PlluL2Bridge_l50 = io_plluReq_1;
      2'b10 : _zz_when_PlluL2Bridge_l50 = io_plluReq_2;
      default : _zz_when_PlluL2Bridge_l50 = io_plluReq_3;
    endcase
  end

  always @(*) begin
    case(_zz_selId_1)
      2'b00 : _zz_when_PlluL2Bridge_l50_1 = io_plluReq_0;
      2'b01 : _zz_when_PlluL2Bridge_l50_1 = io_plluReq_1;
      2'b10 : _zz_when_PlluL2Bridge_l50_1 = io_plluReq_2;
      default : _zz_when_PlluL2Bridge_l50_1 = io_plluReq_3;
    endcase
  end

  always @(*) begin
    case(_zz_selId_2)
      2'b00 : _zz_when_PlluL2Bridge_l50_2 = io_plluReq_0;
      2'b01 : _zz_when_PlluL2Bridge_l50_2 = io_plluReq_1;
      2'b10 : _zz_when_PlluL2Bridge_l50_2 = io_plluReq_2;
      default : _zz_when_PlluL2Bridge_l50_2 = io_plluReq_3;
    endcase
  end

  always @(*) begin
    case(_zz_selId_3)
      2'b00 : _zz_when_PlluL2Bridge_l50_3 = io_plluReq_0;
      2'b01 : _zz_when_PlluL2Bridge_l50_3 = io_plluReq_1;
      2'b10 : _zz_when_PlluL2Bridge_l50_3 = io_plluReq_2;
      default : _zz_when_PlluL2Bridge_l50_3 = io_plluReq_3;
    endcase
  end

  always @(*) begin
    case(selId)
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

  always @(*) begin
    selId = 2'b00;
    if(when_PlluL2Bridge_l50) begin
      selId = _zz_selId;
    end
    if(when_PlluL2Bridge_l50_1) begin
      selId = _zz_selId_1;
    end
    if(when_PlluL2Bridge_l50_2) begin
      selId = _zz_selId_2;
    end
    if(when_PlluL2Bridge_l50_3) begin
      selId = _zz_selId_3;
    end
  end

  assign _zz_selId = _zz__zz_selId[1:0];
  assign when_PlluL2Bridge_l50 = _zz_when_PlluL2Bridge_l50;
  assign _zz_selId_1 = _zz__zz_selId_1_1[1:0];
  assign when_PlluL2Bridge_l50_1 = _zz_when_PlluL2Bridge_l50_1;
  assign _zz_selId_2 = _zz__zz_selId_2_1[1:0];
  assign when_PlluL2Bridge_l50_2 = _zz_when_PlluL2Bridge_l50_2;
  assign _zz_selId_3 = _zz__zz_selId_3_1[1:0];
  assign when_PlluL2Bridge_l50_3 = _zz_when_PlluL2Bridge_l50_3;
  assign anyReq = (((io_plluReq_0 || io_plluReq_1) || io_plluReq_2) || io_plluReq_3);
  assign io_l2Req = anyReq;
  assign isWriteReq = _zz_isWriteReq;
  assign io_l2Wr = isWriteReq;
  assign io_l2Addr = _zz_io_l2Addr;
  assign io_l2WrData = _zz_io_l2WrData;
  assign isWriteGrant = (io_l2Grant && isWriteReq);
  assign when_PlluL2Bridge_l76 = (io_l2Grant && (! isWriteReq));
  assign io_plluGrant_0 = ((isWriteGrant && (selId == 2'b00)) || (readGrantPending && (readWinIdReg == 2'b00)));
  assign io_plluGrant_1 = ((isWriteGrant && (selId == 2'b01)) || (readGrantPending && (readWinIdReg == 2'b01)));
  assign io_plluGrant_2 = ((isWriteGrant && (selId == 2'b10)) || (readGrantPending && (readWinIdReg == 2'b10)));
  assign io_plluGrant_3 = ((isWriteGrant && (selId == 2'b11)) || (readGrantPending && (readWinIdReg == 2'b11)));
  assign io_plluRdData_0 = io_l2RdData;
  assign io_plluRdData_1 = io_l2RdData;
  assign io_plluRdData_2 = io_l2RdData;
  assign io_plluRdData_3 = io_l2RdData;
  assign _zz_rrPtr = (_zz__zz_rrPtr + 3'b001);
  assign when_PlluL2Bridge_l99 = (3'b100 <= _zz_rrPtr);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      rrPtr <= 2'b00;
      readGrantPending <= 1'b0;
      readWinIdReg <= 2'b00;
    end else begin
      if(when_PlluL2Bridge_l76) begin
        readGrantPending <= 1'b1;
        readWinIdReg <= selId;
      end else begin
        readGrantPending <= 1'b0;
      end
      if(io_l2Grant) begin
        if(when_PlluL2Bridge_l99) begin
          rrPtr <= 2'b00;
        end else begin
          rrPtr <= _zz_rrPtr[1:0];
        end
      end
    end
  end


endmodule
