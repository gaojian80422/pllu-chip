// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : DmaControllerSim
// Git hash  : e88e72b2ff2202ab6f336e79d6f0e71a761b8d12

`timescale 1ns/1ps

module DmaControllerSim (
  input  wire          io_req,
  input  wire          io_req2d,
  input  wire          io_waitDma,
  input  wire [19:0]   io_srcOffset,
  input  wire [19:0]   io_dstAddr,
  input  wire [9:0]    io_length,
  input  wire [1:0]    io_baseSel,
  input  wire [1:0]    io_direction,
  input  wire [31:0]   io_baseAddr,
  output reg           io_done,
  input  wire [6:0]    io_numRows,
  input  wire [15:0]   io_srcStride,
  input  wire [15:0]   io_dstStride,
  input  wire [15:0]   io_rowLength,
  input  wire          io_baseRegWr,
  input  wire [1:0]    io_baseRegSel,
  input  wire [31:0]   io_baseRegData,
  output reg           io_dramReq,
  output reg           io_dramWr,
  output reg  [31:0]   io_dramAddr,
  output reg  [127:0]  io_dramWrData,
  input  wire [127:0]  io_dramRdData,
  input  wire          io_dramGrant,
  output reg           io_l2Req,
  output reg           io_l2Wr,
  output reg  [22:0]   io_l2Addr,
  output reg  [127:0]  io_l2WrData,
  input  wire [127:0]  io_l2RdData,
  input  wire          io_l2Grant,
  output reg           io_l1Req,
  output reg           io_l1Wr,
  output reg  [15:0]   io_l1Addr,
  output reg  [127:0]  io_l1WrData,
  input  wire [127:0]  io_l1RdData,
  input  wire          io_l1Grant,
  input  wire [19:0]   io_timeoutCfg,
  output wire          io_timeoutError,
  input  wire          io_clearTimeoutError,
  output wire          io_addrOverflowError,
  input  wire          io_clearOverflowError,
  output wire          io_busy,
  output wire [3:0]    io_queueCnt,
  input  wire [5:0]    io_plluId,
  output wire [5:0]    io_curPlluId,
  input  wire          clk,
  input  wire          reset
);
  localparam DmaState_IDLE = 4'd0;
  localparam DmaState_DISPATCH_READ = 4'd1;
  localparam DmaState_DISPATCH_SETUP = 4'd2;
  localparam DmaState_TRANSFER = 4'd3;
  localparam DmaState_WAIT_DATA = 4'd4;
  localparam DmaState_DONE = 4'd5;
  localparam DmaState_DONE_WAIT_COMMIT = 4'd6;
  localparam DmaState_SETUP_2D = 4'd7;
  localparam DmaState_ROW_TRANSFER = 4'd8;
  localparam DmaState_ROW_WAIT_DATA = 4'd9;
  localparam DmaState_ROW_CHECK = 4'd10;

  reg        [91:0]   queue_spinal_port1;
  wire       [2:0]    _zz_wrPtr;
  wire       [91:0]   _zz_queue_port;
  wire                _zz_queue_port_1;
  wire                _zz__zz_readData_srcOffset;
  wire       [2:0]    _zz_rdPtr;
  wire       [15:0]   _zz_when_DmaController_l589;
  wire       [15:0]   _zz_when_DmaController_l589_1;
  wire       [15:0]   _zz_when_DmaController_l589_2;
  wire       [15:0]   _zz_when_DmaController_l589_3;
  wire       [15:0]   _zz_when_DmaController_l589_4;
  wire       [15:0]   _zz_when_DmaController_l589_5;
  wire       [15:0]   _zz_when_DmaController_l589_6;
  wire       [15:0]   _zz_when_DmaController_l589_7;
  wire       [31:0]   _zz_srcRowBase;
  wire       [31:0]   _zz_dramAddrReg_2;
  wire       [31:0]   _zz_srcRowBase_1;
  wire       [15:0]   _zz_l1AddrReg;
  wire       [15:0]   _zz_dramAddrReg_3;
  wire       [31:0]   _zz_srcRowBase_2;
  wire       [31:0]   _zz_l2AddrReg;
  wire       [31:0]   _zz_l2AddrReg_1;
  wire       [31:0]   _zz_srcRowBase_3;
  wire       [15:0]   _zz_l1AddrReg_1;
  wire       [15:0]   _zz_l2AddrReg_2;
  reg                 _zz_1;
  reg        [31:0]   baseRegs_0;
  reg        [31:0]   baseRegs_1;
  reg        [31:0]   baseRegs_2;
  wire                when_DmaController_l108;
  wire       [3:0]    _zz_2;
  reg        [2:0]    wrPtr;
  reg        [2:0]    rdPtr;
  reg        [3:0]    count;
  wire                queueFull;
  wire                queueEmpty;
  wire                enqueue;
  reg        [3:0]    state;
  reg        [19:0]   timeoutCounter;
  reg                 timeoutErrorReg;
  reg                 addrOverflowReg;
  reg        [19:0]   curDesc_srcOffset;
  reg        [19:0]   curDesc_dstAddr;
  reg        [9:0]    curDesc_length;
  reg        [1:0]    curDesc_baseSel;
  reg        [1:0]    curDesc_direction;
  reg        [31:0]   curDesc_baseAddr;
  reg        [5:0]    curDesc_plluId;
  wire       [19:0]   readData_srcOffset;
  wire       [19:0]   readData_dstAddr;
  wire       [9:0]    readData_length;
  wire       [1:0]    readData_baseSel;
  wire       [1:0]    readData_direction;
  wire       [31:0]   readData_baseAddr;
  wire       [5:0]    readData_plluId;
  wire       [91:0]   _zz_readData_srcOffset;
  reg        [31:0]   dramAddrReg;
  reg        [22:0]   l2AddrReg;
  reg        [15:0]   l1AddrReg;
  reg        [13:0]   bytesRemaining;
  reg        [127:0]  readDataBuf;
  reg                 readPhase;
  reg        [6:0]    rowsRemaining;
  reg        [15:0]   rowBytesLeft;
  reg        [15:0]   rowLengthReg;
  reg        [15:0]   srcStrideReg;
  reg        [15:0]   dstStrideReg;
  reg        [31:0]   srcRowBase;
  reg        [15:0]   dstRowBase;
  reg        [1:0]    latchedDir;
  reg        [1:0]    latchedBaseSel;
  reg        [31:0]   latchedDramAddr;
  reg        [22:0]   latchedL2Addr;
  reg        [15:0]   latchedL1Addr;
  reg        [15:0]   req2dRowLength;
  reg        [15:0]   req2dSrcStride;
  reg        [15:0]   req2dDstStride;
  reg        [6:0]    req2dNumRows;
  reg        [19:0]   req2dSrcOffset;
  reg        [19:0]   req2dDstAddr;
  wire                when_DmaController_l394;
  wire       [31:0]   _zz_dramAddrReg;
  wire       [31:0]   _zz_dramAddrReg_1;
  wire                when_DmaController_l254;
  wire                when_DmaController_l361;
  wire                when_DmaController_l363;
  wire                when_DmaController_l256;
  wire                when_DmaController_l481;
  wire                when_DmaController_l483;
  wire                when_DmaController_l254_1;
  wire                when_DmaController_l361_1;
  wire                when_DmaController_l363_1;
  wire                when_DmaController_l256_1;
  wire                when_DmaController_l551;
  wire                when_DmaController_l553;
  wire                when_DmaController_l564;
  reg                 when_DmaController_l589;
  wire                when_DmaController_l646;
  wire                dequeueNow;
  wire                when_DmaController_l665;
  `ifndef SYNTHESIS
  reg [127:0] state_string;
  `endif

  reg [91:0] queue [0:7];

  assign _zz_wrPtr = (wrPtr + 3'b001);
  assign _zz_rdPtr = (rdPtr + 3'b001);
  assign _zz_when_DmaController_l589 = (dstRowBase + dstStrideReg);
  assign _zz_when_DmaController_l589_1 = (_zz_when_DmaController_l589_2 + srcStrideReg);
  assign _zz_when_DmaController_l589_2 = srcRowBase[15:0];
  assign _zz_when_DmaController_l589_3 = srcRowBase[15:0];
  assign _zz_when_DmaController_l589_4 = (dstRowBase + dstStrideReg);
  assign _zz_when_DmaController_l589_5 = (_zz_when_DmaController_l589_6 + srcStrideReg);
  assign _zz_when_DmaController_l589_6 = srcRowBase[15:0];
  assign _zz_when_DmaController_l589_7 = srcRowBase[15:0];
  assign _zz_srcRowBase = {16'd0, srcStrideReg};
  assign _zz_dramAddrReg_2 = {16'd0, srcStrideReg};
  assign _zz_srcRowBase_1 = {16'd0, srcStrideReg};
  assign _zz_l1AddrReg = srcRowBase[15:0];
  assign _zz_dramAddrReg_3 = (dstRowBase + dstStrideReg);
  assign _zz_srcRowBase_2 = {16'd0, srcStrideReg};
  assign _zz_l2AddrReg = (srcRowBase + _zz_l2AddrReg_1);
  assign _zz_l2AddrReg_1 = {16'd0, srcStrideReg};
  assign _zz_srcRowBase_3 = {16'd0, srcStrideReg};
  assign _zz_l1AddrReg_1 = srcRowBase[15:0];
  assign _zz_l2AddrReg_2 = (dstRowBase + dstStrideReg);
  assign _zz_queue_port = {io_plluId,{io_baseAddr,{io_direction,{io_baseSel,{io_length,{io_dstAddr,io_srcOffset}}}}}};
  assign _zz__zz_readData_srcOffset = 1'b1;
  always @(posedge clk) begin
    if(_zz_1) begin
      queue[wrPtr] <= _zz_queue_port;
    end
  end

  always @(posedge clk) begin
    if(_zz__zz_readData_srcOffset) begin
      queue_spinal_port1 <= queue[rdPtr];
    end
  end

  `ifndef SYNTHESIS
  always @(*) begin
    case(state)
      DmaState_IDLE : state_string = "IDLE            ";
      DmaState_DISPATCH_READ : state_string = "DISPATCH_READ   ";
      DmaState_DISPATCH_SETUP : state_string = "DISPATCH_SETUP  ";
      DmaState_TRANSFER : state_string = "TRANSFER        ";
      DmaState_WAIT_DATA : state_string = "WAIT_DATA       ";
      DmaState_DONE : state_string = "DONE            ";
      DmaState_DONE_WAIT_COMMIT : state_string = "DONE_WAIT_COMMIT";
      DmaState_SETUP_2D : state_string = "SETUP_2D        ";
      DmaState_ROW_TRANSFER : state_string = "ROW_TRANSFER    ";
      DmaState_ROW_WAIT_DATA : state_string = "ROW_WAIT_DATA   ";
      DmaState_ROW_CHECK : state_string = "ROW_CHECK       ";
      default : state_string = "????????????????";
    endcase
  end
  `endif

  always @(*) begin
    _zz_1 = 1'b0;
    if(enqueue) begin
      _zz_1 = 1'b1;
    end
  end

  assign when_DmaController_l108 = (io_baseRegWr && (io_baseRegSel < 2'b11));
  assign _zz_2 = ({3'd0,1'b1} <<< io_baseRegSel);
  assign queueFull = (count == 4'b1000);
  assign queueEmpty = (count == 4'b0000);
  assign io_queueCnt = count;
  assign enqueue = (io_req && (! queueFull));
  assign io_timeoutError = timeoutErrorReg;
  assign io_addrOverflowError = addrOverflowReg;
  assign _zz_readData_srcOffset = queue_spinal_port1;
  assign readData_srcOffset = _zz_readData_srcOffset[19 : 0];
  assign readData_dstAddr = _zz_readData_srcOffset[39 : 20];
  assign readData_length = _zz_readData_srcOffset[49 : 40];
  assign readData_baseSel = _zz_readData_srcOffset[51 : 50];
  assign readData_direction = _zz_readData_srcOffset[53 : 52];
  assign readData_baseAddr = _zz_readData_srcOffset[85 : 54];
  assign readData_plluId = _zz_readData_srcOffset[91 : 86];
  assign io_curPlluId = ((state == DmaState_IDLE) ? io_plluId : curDesc_plluId);
  always @(*) begin
    io_dramReq = 1'b0;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
                if(readPhase) begin
                  io_dramReq = 1'b1;
                end
              end
              2'b01 : begin
                if(!readPhase) begin
                  io_dramReq = 1'b1;
                end
              end
              2'b10 : begin
              end
              default : begin
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
                if(readPhase) begin
                  io_dramReq = 1'b1;
                end
              end
              2'b01 : begin
                if(!readPhase) begin
                  io_dramReq = 1'b1;
                end
              end
              2'b10 : begin
              end
              default : begin
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_dramWr = 1'b0;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
                if(readPhase) begin
                  io_dramWr = 1'b0;
                end
              end
              2'b01 : begin
                if(!readPhase) begin
                  io_dramWr = 1'b1;
                end
              end
              2'b10 : begin
              end
              default : begin
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
                if(readPhase) begin
                  io_dramWr = 1'b0;
                end
              end
              2'b01 : begin
                if(!readPhase) begin
                  io_dramWr = 1'b1;
                end
              end
              2'b10 : begin
              end
              default : begin
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_dramAddr = dramAddrReg;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
                if(readPhase) begin
                  io_dramAddr = dramAddrReg;
                end
              end
              2'b01 : begin
                if(!readPhase) begin
                  io_dramAddr = dramAddrReg;
                end
              end
              2'b10 : begin
              end
              default : begin
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
                if(readPhase) begin
                  io_dramAddr = dramAddrReg;
                end
              end
              2'b01 : begin
                if(!readPhase) begin
                  io_dramAddr = dramAddrReg;
                end
              end
              2'b10 : begin
              end
              default : begin
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_dramWrData = 128'h0;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
              end
              2'b01 : begin
                if(!readPhase) begin
                  io_dramWrData = readDataBuf;
                end
              end
              2'b10 : begin
              end
              default : begin
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
              end
              2'b01 : begin
                if(!readPhase) begin
                  io_dramWrData = readDataBuf;
                end
              end
              2'b10 : begin
              end
              default : begin
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_l2Req = 1'b0;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
              end
              2'b01 : begin
              end
              2'b10 : begin
                if(readPhase) begin
                  io_l2Req = 1'b1;
                end
              end
              default : begin
                if(!readPhase) begin
                  io_l2Req = 1'b1;
                end
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
              end
              2'b01 : begin
              end
              2'b10 : begin
                if(readPhase) begin
                  io_l2Req = 1'b1;
                end
              end
              default : begin
                if(!readPhase) begin
                  io_l2Req = 1'b1;
                end
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_l2Wr = 1'b0;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
              end
              2'b01 : begin
              end
              2'b10 : begin
                if(readPhase) begin
                  io_l2Wr = 1'b0;
                end
              end
              default : begin
                if(!readPhase) begin
                  io_l2Wr = 1'b1;
                end
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
              end
              2'b01 : begin
              end
              2'b10 : begin
                if(readPhase) begin
                  io_l2Wr = 1'b0;
                end
              end
              default : begin
                if(!readPhase) begin
                  io_l2Wr = 1'b1;
                end
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_l2Addr = l2AddrReg;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
              end
              2'b01 : begin
              end
              2'b10 : begin
                if(readPhase) begin
                  io_l2Addr = l2AddrReg;
                end
              end
              default : begin
                if(!readPhase) begin
                  io_l2Addr = l2AddrReg;
                end
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
              end
              2'b01 : begin
              end
              2'b10 : begin
                if(readPhase) begin
                  io_l2Addr = l2AddrReg;
                end
              end
              default : begin
                if(!readPhase) begin
                  io_l2Addr = l2AddrReg;
                end
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_l2WrData = 128'h0;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
              end
              2'b01 : begin
              end
              2'b10 : begin
              end
              default : begin
                if(!readPhase) begin
                  io_l2WrData = readDataBuf;
                end
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
              end
              2'b01 : begin
              end
              2'b10 : begin
              end
              default : begin
                if(!readPhase) begin
                  io_l2WrData = readDataBuf;
                end
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_l1Req = 1'b0;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
                if(!readPhase) begin
                  io_l1Req = 1'b1;
                end
              end
              2'b01 : begin
                if(readPhase) begin
                  io_l1Req = 1'b1;
                end
              end
              2'b10 : begin
                if(!readPhase) begin
                  io_l1Req = 1'b1;
                end
              end
              default : begin
                if(readPhase) begin
                  io_l1Req = 1'b1;
                end
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
                if(!readPhase) begin
                  io_l1Req = 1'b1;
                end
              end
              2'b01 : begin
                if(readPhase) begin
                  io_l1Req = 1'b1;
                end
              end
              2'b10 : begin
                if(!readPhase) begin
                  io_l1Req = 1'b1;
                end
              end
              default : begin
                if(readPhase) begin
                  io_l1Req = 1'b1;
                end
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_l1Wr = 1'b0;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
                if(!readPhase) begin
                  io_l1Wr = 1'b1;
                end
              end
              2'b01 : begin
                if(readPhase) begin
                  io_l1Wr = 1'b0;
                end
              end
              2'b10 : begin
                if(!readPhase) begin
                  io_l1Wr = 1'b1;
                end
              end
              default : begin
                if(readPhase) begin
                  io_l1Wr = 1'b0;
                end
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
                if(!readPhase) begin
                  io_l1Wr = 1'b1;
                end
              end
              2'b01 : begin
                if(readPhase) begin
                  io_l1Wr = 1'b0;
                end
              end
              2'b10 : begin
                if(!readPhase) begin
                  io_l1Wr = 1'b1;
                end
              end
              default : begin
                if(readPhase) begin
                  io_l1Wr = 1'b0;
                end
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_l1Addr = l1AddrReg;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
                if(!readPhase) begin
                  io_l1Addr = l1AddrReg;
                end
              end
              2'b01 : begin
                if(readPhase) begin
                  io_l1Addr = l1AddrReg;
                end
              end
              2'b10 : begin
                if(!readPhase) begin
                  io_l1Addr = l1AddrReg;
                end
              end
              default : begin
                if(readPhase) begin
                  io_l1Addr = l1AddrReg;
                end
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
                if(!readPhase) begin
                  io_l1Addr = l1AddrReg;
                end
              end
              2'b01 : begin
                if(readPhase) begin
                  io_l1Addr = l1AddrReg;
                end
              end
              2'b10 : begin
                if(!readPhase) begin
                  io_l1Addr = l1AddrReg;
                end
              end
              default : begin
                if(readPhase) begin
                  io_l1Addr = l1AddrReg;
                end
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_l1WrData = 128'h0;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
        if(!when_DmaController_l254) begin
          if(!when_DmaController_l256) begin
            case(curDesc_direction)
              2'b00 : begin
                if(!readPhase) begin
                  io_l1WrData = readDataBuf;
                end
              end
              2'b01 : begin
              end
              2'b10 : begin
                if(!readPhase) begin
                  io_l1WrData = readDataBuf;
                end
              end
              default : begin
              end
            endcase
          end
        end
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
        if(!when_DmaController_l254_1) begin
          if(!when_DmaController_l256_1) begin
            case(curDesc_direction)
              2'b00 : begin
                if(!readPhase) begin
                  io_l1WrData = readDataBuf;
                end
              end
              2'b01 : begin
              end
              2'b10 : begin
                if(!readPhase) begin
                  io_l1WrData = readDataBuf;
                end
              end
              default : begin
              end
            endcase
          end
        end
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end

  assign io_busy = ((state != DmaState_IDLE) || (! queueEmpty));
  always @(*) begin
    io_done = 1'b0;
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
      end
      DmaState_ROW_TRANSFER : begin
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
        if(!when_DmaController_l646) begin
          io_done = 1'b1;
        end
      end
      default : begin
        io_done = 1'b1;
      end
    endcase
  end

  assign when_DmaController_l394 = (! queueEmpty);
  assign _zz_dramAddrReg = {12'd0, readData_srcOffset};
  assign _zz_dramAddrReg_1 = {12'd0, readData_dstAddr};
  assign when_DmaController_l254 = (bytesRemaining == 14'h0);
  assign when_DmaController_l361 = ((io_dramGrant || io_l2Grant) || io_l1Grant);
  assign when_DmaController_l363 = ((io_timeoutCfg != 20'h0) && (timeoutCounter != 20'h0));
  assign when_DmaController_l256 = ((io_timeoutCfg != 20'h0) && (timeoutCounter == 20'h0));
  assign when_DmaController_l481 = (curDesc_direction == 2'b00);
  assign when_DmaController_l483 = (curDesc_direction == 2'b10);
  assign when_DmaController_l254_1 = (rowBytesLeft == 16'h0);
  assign when_DmaController_l361_1 = ((io_dramGrant || io_l2Grant) || io_l1Grant);
  assign when_DmaController_l363_1 = ((io_timeoutCfg != 20'h0) && (timeoutCounter != 20'h0));
  assign when_DmaController_l256_1 = ((io_timeoutCfg != 20'h0) && (timeoutCounter == 20'h0));
  assign when_DmaController_l551 = (curDesc_direction == 2'b00);
  assign when_DmaController_l553 = (curDesc_direction == 2'b10);
  assign when_DmaController_l564 = (rowsRemaining <= 7'h01);
  always @(*) begin
    case(curDesc_direction)
      2'b00 : begin
        when_DmaController_l589 = (_zz_when_DmaController_l589 < dstRowBase);
      end
      2'b01 : begin
        when_DmaController_l589 = (_zz_when_DmaController_l589_1 < _zz_when_DmaController_l589_3);
      end
      2'b10 : begin
        when_DmaController_l589 = (_zz_when_DmaController_l589_4 < dstRowBase);
      end
      default : begin
        when_DmaController_l589 = (_zz_when_DmaController_l589_5 < _zz_when_DmaController_l589_7);
      end
    endcase
  end

  assign when_DmaController_l646 = ((curDesc_direction == 2'b00) || (curDesc_direction == 2'b10));
  assign dequeueNow = (state == DmaState_DISPATCH_SETUP);
  assign when_DmaController_l665 = (enqueue && dequeueNow);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      baseRegs_0 <= 32'h0;
      baseRegs_1 <= 32'h0;
      baseRegs_2 <= 32'h0;
      wrPtr <= 3'b000;
      rdPtr <= 3'b000;
      count <= 4'b0000;
      state <= DmaState_IDLE;
      timeoutCounter <= 20'h0;
      timeoutErrorReg <= 1'b0;
      addrOverflowReg <= 1'b0;
      dramAddrReg <= 32'h0;
      l2AddrReg <= 23'h0;
      l1AddrReg <= 16'h0;
      bytesRemaining <= 14'h0;
      readDataBuf <= 128'h0;
      readPhase <= 1'b0;
      rowsRemaining <= 7'h0;
      rowBytesLeft <= 16'h0;
      rowLengthReg <= 16'h0;
      srcStrideReg <= 16'h0;
      dstStrideReg <= 16'h0;
      srcRowBase <= 32'h0;
      dstRowBase <= 16'h0;
      latchedDir <= 2'b00;
      latchedBaseSel <= 2'b00;
      latchedDramAddr <= 32'h0;
      latchedL2Addr <= 23'h0;
      latchedL1Addr <= 16'h0;
      req2dRowLength <= 16'h0;
      req2dSrcStride <= 16'h0;
      req2dDstStride <= 16'h0;
      req2dNumRows <= 7'h0;
      req2dSrcOffset <= 20'h0;
      req2dDstAddr <= 20'h0;
    end else begin
      if(when_DmaController_l108) begin
        if(_zz_2[0]) begin
          baseRegs_0 <= io_baseRegData;
        end
        if(_zz_2[1]) begin
          baseRegs_1 <= io_baseRegData;
        end
        if(_zz_2[2]) begin
          baseRegs_2 <= io_baseRegData;
        end
      end
      if(enqueue) begin
        wrPtr <= ((wrPtr == 3'b111) ? 3'b000 : _zz_wrPtr);
      end
      if(io_clearTimeoutError) begin
        timeoutErrorReg <= 1'b0;
      end
      if(io_clearOverflowError) begin
        addrOverflowReg <= 1'b0;
      end
      if(enqueue) begin
        latchedDir <= io_direction;
        latchedBaseSel <= io_baseSel;
      end
      case(state)
        DmaState_IDLE : begin
          if(io_req2d) begin
            req2dRowLength <= io_rowLength;
            req2dSrcStride <= io_srcStride;
            req2dDstStride <= io_dstStride;
            req2dNumRows <= io_numRows;
            req2dSrcOffset <= io_srcOffset;
            req2dDstAddr <= io_dstAddr;
            state <= DmaState_SETUP_2D;
          end else begin
            if(when_DmaController_l394) begin
              state <= DmaState_DISPATCH_READ;
            end
          end
        end
        DmaState_DISPATCH_READ : begin
          state <= DmaState_DISPATCH_SETUP;
        end
        DmaState_DISPATCH_SETUP : begin
          rdPtr <= ((rdPtr == 3'b111) ? 3'b000 : _zz_rdPtr);
          case(readData_direction)
            2'b00 : begin
              dramAddrReg <= (readData_baseAddr + _zz_dramAddrReg);
              l1AddrReg <= readData_dstAddr[15:0];
            end
            2'b01 : begin
              l1AddrReg <= readData_srcOffset[15:0];
              dramAddrReg <= (readData_baseAddr + _zz_dramAddrReg_1);
            end
            2'b10 : begin
              l2AddrReg <= {3'd0, readData_srcOffset};
              l1AddrReg <= readData_dstAddr[15:0];
            end
            default : begin
              l1AddrReg <= readData_srcOffset[15:0];
              l2AddrReg <= {3'd0, readData_dstAddr};
            end
          endcase
          bytesRemaining <= ({4'd0,readData_length} <<< 3'd4);
          readPhase <= 1'b1;
          timeoutCounter <= io_timeoutCfg;
          case(readData_direction)
            2'b00 : begin
              latchedDramAddr <= (readData_baseAddr + _zz_dramAddrReg);
              latchedL1Addr <= readData_dstAddr[15:0];
              latchedL2Addr <= l2AddrReg;
            end
            2'b01 : begin
              latchedL1Addr <= readData_srcOffset[15:0];
              latchedDramAddr <= (readData_baseAddr + _zz_dramAddrReg_1);
              latchedL2Addr <= l2AddrReg;
            end
            2'b10 : begin
              latchedL2Addr <= {3'd0, readData_srcOffset};
              latchedL1Addr <= readData_dstAddr[15:0];
              latchedDramAddr <= dramAddrReg;
            end
            default : begin
              latchedL1Addr <= readData_srcOffset[15:0];
              latchedL2Addr <= {3'd0, readData_dstAddr};
              latchedDramAddr <= dramAddrReg;
            end
          endcase
          state <= DmaState_TRANSFER;
        end
        DmaState_TRANSFER : begin
          if(when_DmaController_l254) begin
            state <= DmaState_DONE;
          end else begin
            if(when_DmaController_l256) begin
              timeoutErrorReg <= 1'b1;
              state <= DmaState_DONE;
            end else begin
              case(curDesc_direction)
                2'b00 : begin
                  if(readPhase) begin
                    if(io_dramGrant) begin
                      state <= DmaState_WAIT_DATA;
                    end
                  end else begin
                    if(io_l1Grant) begin
                      dramAddrReg <= (dramAddrReg + 32'h00000010);
                      l1AddrReg <= (l1AddrReg + 16'h0010);
                      bytesRemaining <= (bytesRemaining - 14'h0010);
                      readPhase <= 1'b1;
                    end
                  end
                end
                2'b01 : begin
                  if(readPhase) begin
                    if(io_l1Grant) begin
                      state <= DmaState_WAIT_DATA;
                    end
                  end else begin
                    if(io_dramGrant) begin
                      l1AddrReg <= (l1AddrReg + 16'h0010);
                      dramAddrReg <= (dramAddrReg + 32'h00000010);
                      bytesRemaining <= (bytesRemaining - 14'h0010);
                      readPhase <= 1'b1;
                    end
                  end
                end
                2'b10 : begin
                  if(readPhase) begin
                    if(io_l2Grant) begin
                      state <= DmaState_WAIT_DATA;
                    end
                  end else begin
                    if(io_l1Grant) begin
                      l2AddrReg <= (l2AddrReg + 23'h000010);
                      l1AddrReg <= (l1AddrReg + 16'h0010);
                      bytesRemaining <= (bytesRemaining - 14'h0010);
                      readPhase <= 1'b1;
                    end
                  end
                end
                default : begin
                  if(readPhase) begin
                    if(io_l1Grant) begin
                      state <= DmaState_WAIT_DATA;
                    end
                  end else begin
                    if(io_l2Grant) begin
                      l1AddrReg <= (l1AddrReg + 16'h0010);
                      l2AddrReg <= (l2AddrReg + 23'h000010);
                      bytesRemaining <= (bytesRemaining - 14'h0010);
                      readPhase <= 1'b1;
                    end
                  end
                end
              endcase
              if(when_DmaController_l361) begin
                timeoutCounter <= io_timeoutCfg;
              end else begin
                if(when_DmaController_l363) begin
                  timeoutCounter <= (timeoutCounter - 20'h00001);
                end
              end
            end
          end
        end
        DmaState_WAIT_DATA : begin
          if(when_DmaController_l481) begin
            readDataBuf <= io_dramRdData;
          end else begin
            if(when_DmaController_l483) begin
              readDataBuf <= io_l2RdData;
            end else begin
              readDataBuf <= io_l1RdData;
            end
          end
          readPhase <= 1'b0;
          state <= DmaState_TRANSFER;
        end
        DmaState_SETUP_2D : begin
          rowLengthReg <= req2dRowLength;
          srcStrideReg <= req2dSrcStride;
          dstStrideReg <= req2dDstStride;
          rowsRemaining <= req2dNumRows;
          case(latchedDir)
            2'b00 : begin
              dramAddrReg <= latchedDramAddr;
              l1AddrReg <= latchedL1Addr;
              srcRowBase <= latchedDramAddr;
              dstRowBase <= latchedL1Addr;
            end
            2'b01 : begin
              l1AddrReg <= latchedL1Addr;
              dramAddrReg <= latchedDramAddr;
              srcRowBase <= {16'd0, latchedL1Addr};
              dstRowBase <= latchedDramAddr[15:0];
            end
            2'b10 : begin
              l2AddrReg <= latchedL2Addr;
              l1AddrReg <= latchedL1Addr;
              srcRowBase <= {9'd0, latchedL2Addr};
              dstRowBase <= latchedL1Addr;
            end
            default : begin
              l1AddrReg <= latchedL1Addr;
              l2AddrReg <= latchedL2Addr;
              srcRowBase <= {16'd0, latchedL1Addr};
              dstRowBase <= latchedL2Addr[15:0];
            end
          endcase
          rowBytesLeft <= req2dRowLength;
          readPhase <= 1'b1;
          timeoutCounter <= io_timeoutCfg;
          state <= DmaState_ROW_TRANSFER;
        end
        DmaState_ROW_TRANSFER : begin
          if(when_DmaController_l254_1) begin
            state <= DmaState_ROW_CHECK;
          end else begin
            if(when_DmaController_l256_1) begin
              timeoutErrorReg <= 1'b1;
              state <= DmaState_DONE;
            end else begin
              case(curDesc_direction)
                2'b00 : begin
                  if(readPhase) begin
                    if(io_dramGrant) begin
                      state <= DmaState_ROW_WAIT_DATA;
                    end
                  end else begin
                    if(io_l1Grant) begin
                      dramAddrReg <= (dramAddrReg + 32'h00000010);
                      l1AddrReg <= (l1AddrReg + 16'h0010);
                      rowBytesLeft <= (rowBytesLeft - 16'h0010);
                      readPhase <= 1'b1;
                    end
                  end
                end
                2'b01 : begin
                  if(readPhase) begin
                    if(io_l1Grant) begin
                      state <= DmaState_ROW_WAIT_DATA;
                    end
                  end else begin
                    if(io_dramGrant) begin
                      l1AddrReg <= (l1AddrReg + 16'h0010);
                      dramAddrReg <= (dramAddrReg + 32'h00000010);
                      rowBytesLeft <= (rowBytesLeft - 16'h0010);
                      readPhase <= 1'b1;
                    end
                  end
                end
                2'b10 : begin
                  if(readPhase) begin
                    if(io_l2Grant) begin
                      state <= DmaState_ROW_WAIT_DATA;
                    end
                  end else begin
                    if(io_l1Grant) begin
                      l2AddrReg <= (l2AddrReg + 23'h000010);
                      l1AddrReg <= (l1AddrReg + 16'h0010);
                      rowBytesLeft <= (rowBytesLeft - 16'h0010);
                      readPhase <= 1'b1;
                    end
                  end
                end
                default : begin
                  if(readPhase) begin
                    if(io_l1Grant) begin
                      state <= DmaState_ROW_WAIT_DATA;
                    end
                  end else begin
                    if(io_l2Grant) begin
                      l1AddrReg <= (l1AddrReg + 16'h0010);
                      l2AddrReg <= (l2AddrReg + 23'h000010);
                      rowBytesLeft <= (rowBytesLeft - 16'h0010);
                      readPhase <= 1'b1;
                    end
                  end
                end
              endcase
              if(when_DmaController_l361_1) begin
                timeoutCounter <= io_timeoutCfg;
              end else begin
                if(when_DmaController_l363_1) begin
                  timeoutCounter <= (timeoutCounter - 20'h00001);
                end
              end
            end
          end
        end
        DmaState_ROW_WAIT_DATA : begin
          if(when_DmaController_l551) begin
            readDataBuf <= io_dramRdData;
          end else begin
            if(when_DmaController_l553) begin
              readDataBuf <= io_l2RdData;
            end else begin
              readDataBuf <= io_l1RdData;
            end
          end
          readPhase <= 1'b0;
          state <= DmaState_ROW_TRANSFER;
        end
        DmaState_ROW_CHECK : begin
          if(when_DmaController_l564) begin
            state <= DmaState_DONE;
          end else begin
            if(when_DmaController_l589) begin
              addrOverflowReg <= 1'b1;
              state <= DmaState_DONE;
            end else begin
              rowsRemaining <= (rowsRemaining - 7'h01);
              case(curDesc_direction)
                2'b00 : begin
                  srcRowBase <= (srcRowBase + _zz_srcRowBase);
                  dstRowBase <= (dstRowBase + dstStrideReg);
                  dramAddrReg <= (srcRowBase + _zz_dramAddrReg_2);
                  l1AddrReg <= (dstRowBase + dstStrideReg);
                end
                2'b01 : begin
                  srcRowBase <= (srcRowBase + _zz_srcRowBase_1);
                  dstRowBase <= (dstRowBase + dstStrideReg);
                  l1AddrReg <= (_zz_l1AddrReg + srcStrideReg);
                  dramAddrReg <= {16'd0, _zz_dramAddrReg_3};
                end
                2'b10 : begin
                  srcRowBase <= (srcRowBase + _zz_srcRowBase_2);
                  dstRowBase <= (dstRowBase + dstStrideReg);
                  l2AddrReg <= _zz_l2AddrReg[22:0];
                  l1AddrReg <= (dstRowBase + dstStrideReg);
                end
                default : begin
                  srcRowBase <= (srcRowBase + _zz_srcRowBase_3);
                  dstRowBase <= (dstRowBase + dstStrideReg);
                  l1AddrReg <= (_zz_l1AddrReg_1 + srcStrideReg);
                  l2AddrReg <= {7'd0, _zz_l2AddrReg_2};
                end
              endcase
              rowBytesLeft <= rowLengthReg;
              readPhase <= 1'b1;
              state <= DmaState_ROW_TRANSFER;
            end
          end
        end
        DmaState_DONE : begin
          if(when_DmaController_l646) begin
            state <= DmaState_DONE_WAIT_COMMIT;
          end else begin
            state <= DmaState_IDLE;
          end
        end
        default : begin
          state <= DmaState_IDLE;
        end
      endcase
      if(!when_DmaController_l665) begin
        if(enqueue) begin
          count <= (count + 4'b0001);
        end else begin
          if(dequeueNow) begin
            count <= (count - 4'b0001);
          end
        end
      end
    end
  end

  always @(posedge clk) begin
    case(state)
      DmaState_IDLE : begin
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
        curDesc_srcOffset <= readData_srcOffset;
        curDesc_dstAddr <= readData_dstAddr;
        curDesc_length <= readData_length;
        curDesc_baseSel <= readData_baseSel;
        curDesc_direction <= readData_direction;
        curDesc_baseAddr <= readData_baseAddr;
        curDesc_plluId <= readData_plluId;
      end
      DmaState_TRANSFER : begin
      end
      DmaState_WAIT_DATA : begin
      end
      DmaState_SETUP_2D : begin
        curDesc_direction <= latchedDir;
        curDesc_baseSel <= latchedBaseSel;
      end
      DmaState_ROW_TRANSFER : begin
      end
      DmaState_ROW_WAIT_DATA : begin
      end
      DmaState_ROW_CHECK : begin
      end
      DmaState_DONE : begin
      end
      default : begin
      end
    endcase
  end


endmodule
