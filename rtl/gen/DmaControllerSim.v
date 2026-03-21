// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : DmaControllerSim
// Git hash  : 81131dee9f0310581e40cfc168c81758ea7038ee

`timescale 1ns/1ps

module DmaControllerSim (
  input  wire          io_req,
  input  wire          io_req2d,
  input  wire          io_waitDma,
  input  wire [15:0]   io_srcOffset,
  input  wire [15:0]   io_dstAddr,
  input  wire [9:0]    io_length,
  input  wire [1:0]    io_baseSel,
  input  wire [1:0]    io_direction,
  output reg           io_done,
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
  output wire          io_busy,
  output wire [3:0]    io_queueCnt,
  input  wire [5:0]    io_plluId,
  input  wire          clk,
  input  wire          reset
);
  localparam DmaState_IDLE = 3'd0;
  localparam DmaState_DISPATCH_READ = 3'd1;
  localparam DmaState_DISPATCH_SETUP = 3'd2;
  localparam DmaState_TRANSFER = 3'd3;
  localparam DmaState_WAIT_DATA = 3'd4;
  localparam DmaState_DONE = 3'd5;

  reg        [45:0]   queue_spinal_port1;
  wire       [2:0]    _zz_wrPtr;
  wire       [45:0]   _zz_queue_port;
  wire                _zz_queue_port_1;
  wire                _zz__zz_readData_srcOffset;
  wire       [2:0]    _zz_rdPtr;
  wire       [19:0]   _zz__zz_dramAddrReg;
  wire       [19:0]   _zz__zz_l1AddrReg;
  reg        [31:0]   _zz_dramAddrReg_2;
  wire       [19:0]   _zz__zz_dramAddrReg_1;
  wire       [19:0]   _zz_l1AddrReg_1;
  reg        [31:0]   _zz_dramAddrReg_3;
  wire       [19:0]   _zz_l1AddrReg_2;
  wire       [19:0]   _zz_l2AddrReg;
  reg                 _zz_1;
  reg        [31:0]   baseRegs_0;
  reg        [31:0]   baseRegs_1;
  reg        [31:0]   baseRegs_2;
  wire                when_DmaController_l82;
  wire       [3:0]    _zz_2;
  reg        [2:0]    wrPtr;
  reg        [2:0]    rdPtr;
  reg        [3:0]    count;
  wire                queueFull;
  wire                queueEmpty;
  wire                enqueue;
  reg        [2:0]    state;
  reg        [19:0]   timeoutCounter;
  reg                 timeoutErrorReg;
  reg        [15:0]   curDesc_srcOffset;
  reg        [15:0]   curDesc_dstAddr;
  reg        [9:0]    curDesc_length;
  reg        [1:0]    curDesc_baseSel;
  reg        [1:0]    curDesc_direction;
  wire       [15:0]   readData_srcOffset;
  wire       [15:0]   readData_dstAddr;
  wire       [9:0]    readData_length;
  wire       [1:0]    readData_baseSel;
  wire       [1:0]    readData_direction;
  wire       [45:0]   _zz_readData_srcOffset;
  reg        [31:0]   dramAddrReg;
  reg        [22:0]   l2AddrReg;
  reg        [15:0]   l1AddrReg;
  reg        [13:0]   bytesRemaining;
  reg        [127:0]  readDataBuf;
  reg                 readPhase;
  wire                when_DmaController_l176;
  wire                when_DmaController_l180;
  wire       [31:0]   _zz_dramAddrReg;
  wire       [15:0]   _zz_l1AddrReg;
  wire                when_DmaController_l205;
  wire       [31:0]   _zz_dramAddrReg_1;
  wire                when_DmaController_l216;
  wire                when_DmaController_l242;
  wire                when_DmaController_l357;
  wire                when_DmaController_l359;
  wire                when_DmaController_l244;
  wire                when_DmaController_l368;
  wire                when_DmaController_l370;
  wire                dequeueNow;
  wire                when_DmaController_l388;
  `ifndef SYNTHESIS
  reg [111:0] state_string;
  `endif

  reg [45:0] queue [0:7];

  assign _zz_wrPtr = (wrPtr + 3'b001);
  assign _zz_rdPtr = (rdPtr + 3'b001);
  assign _zz__zz_dramAddrReg = ({4'd0,readData_srcOffset} <<< 3'd4);
  assign _zz__zz_l1AddrReg = ({4'd0,readData_dstAddr} <<< 3'd4);
  assign _zz__zz_dramAddrReg_1 = ({4'd0,readData_dstAddr} <<< 3'd4);
  assign _zz_l1AddrReg_1 = ({4'd0,readData_srcOffset} <<< 3'd4);
  assign _zz_l1AddrReg_2 = ({4'd0,readData_srcOffset} <<< 3'd4);
  assign _zz_l2AddrReg = ({4'd0,readData_dstAddr} <<< 3'd4);
  assign _zz_queue_port = {io_direction,{io_baseSel,{io_length,{io_dstAddr,io_srcOffset}}}};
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

  always @(*) begin
    case(readData_baseSel)
      2'b00 : begin
        _zz_dramAddrReg_2 = baseRegs_0;
        _zz_dramAddrReg_3 = baseRegs_0;
      end
      2'b01 : begin
        _zz_dramAddrReg_2 = baseRegs_1;
        _zz_dramAddrReg_3 = baseRegs_1;
      end
      default : begin
        _zz_dramAddrReg_2 = baseRegs_2;
        _zz_dramAddrReg_3 = baseRegs_2;
      end
    endcase
  end

  `ifndef SYNTHESIS
  always @(*) begin
    case(state)
      DmaState_IDLE : state_string = "IDLE          ";
      DmaState_DISPATCH_READ : state_string = "DISPATCH_READ ";
      DmaState_DISPATCH_SETUP : state_string = "DISPATCH_SETUP";
      DmaState_TRANSFER : state_string = "TRANSFER      ";
      DmaState_WAIT_DATA : state_string = "WAIT_DATA     ";
      DmaState_DONE : state_string = "DONE          ";
      default : state_string = "??????????????";
    endcase
  end
  `endif

  always @(*) begin
    _zz_1 = 1'b0;
    if(enqueue) begin
      _zz_1 = 1'b1;
    end
  end

  assign when_DmaController_l82 = (io_baseRegWr && (io_baseRegSel < 2'b11));
  assign _zz_2 = ({3'd0,1'b1} <<< io_baseRegSel);
  assign queueFull = (count == 4'b1000);
  assign queueEmpty = (count == 4'b0000);
  assign io_queueCnt = count;
  assign enqueue = (io_req && (! queueFull));
  assign io_timeoutError = timeoutErrorReg;
  assign _zz_readData_srcOffset = queue_spinal_port1;
  assign readData_srcOffset = _zz_readData_srcOffset[15 : 0];
  assign readData_dstAddr = _zz_readData_srcOffset[31 : 16];
  assign readData_length = _zz_readData_srcOffset[41 : 32];
  assign readData_baseSel = _zz_readData_srcOffset[43 : 42];
  assign readData_direction = _zz_readData_srcOffset[45 : 44];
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
        if(!when_DmaController_l242) begin
          if(!when_DmaController_l244) begin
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
      default : begin
      end
    endcase
  end

  assign io_busy = ((state != DmaState_IDLE) || (! queueEmpty));
  always @(*) begin
    io_done = 1'b0;
    case(state)
      DmaState_IDLE : begin
        if(when_DmaController_l176) begin
          io_done = 1'b1;
        end
      end
      DmaState_DISPATCH_READ : begin
      end
      DmaState_DISPATCH_SETUP : begin
      end
      DmaState_TRANSFER : begin
      end
      DmaState_WAIT_DATA : begin
      end
      default : begin
        io_done = 1'b1;
      end
    endcase
  end

  assign when_DmaController_l176 = (io_waitDma && queueEmpty);
  assign when_DmaController_l180 = (! queueEmpty);
  assign _zz_dramAddrReg = {12'd0, _zz__zz_dramAddrReg};
  assign _zz_l1AddrReg = _zz__zz_l1AddrReg[15:0];
  assign when_DmaController_l205 = (readData_baseSel < 2'b11);
  assign _zz_dramAddrReg_1 = {12'd0, _zz__zz_dramAddrReg_1};
  assign when_DmaController_l216 = (readData_baseSel < 2'b11);
  assign when_DmaController_l242 = (bytesRemaining == 14'h0);
  assign when_DmaController_l357 = ((io_dramGrant || io_l2Grant) || io_l1Grant);
  assign when_DmaController_l359 = ((io_timeoutCfg != 20'h0) && (timeoutCounter != 20'h0));
  assign when_DmaController_l244 = ((io_timeoutCfg != 20'h0) && (timeoutCounter == 20'h0));
  assign when_DmaController_l368 = (curDesc_direction == 2'b00);
  assign when_DmaController_l370 = (curDesc_direction == 2'b10);
  assign dequeueNow = (state == DmaState_DISPATCH_SETUP);
  assign when_DmaController_l388 = (enqueue && dequeueNow);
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
      dramAddrReg <= 32'h0;
      l2AddrReg <= 23'h0;
      l1AddrReg <= 16'h0;
      bytesRemaining <= 14'h0;
      readDataBuf <= 128'h0;
      readPhase <= 1'b0;
    end else begin
      if(when_DmaController_l82) begin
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
      case(state)
        DmaState_IDLE : begin
          if(when_DmaController_l180) begin
            state <= DmaState_DISPATCH_READ;
          end
        end
        DmaState_DISPATCH_READ : begin
          state <= DmaState_DISPATCH_SETUP;
        end
        DmaState_DISPATCH_SETUP : begin
          rdPtr <= ((rdPtr == 3'b111) ? 3'b000 : _zz_rdPtr);
          case(readData_direction)
            2'b00 : begin
              if(when_DmaController_l205) begin
                dramAddrReg <= (_zz_dramAddrReg_2 + _zz_dramAddrReg);
              end else begin
                dramAddrReg <= _zz_dramAddrReg;
              end
              l1AddrReg <= _zz_l1AddrReg;
            end
            2'b01 : begin
              l1AddrReg <= _zz_l1AddrReg_1[15:0];
              if(when_DmaController_l216) begin
                dramAddrReg <= (_zz_dramAddrReg_3 + _zz_dramAddrReg_1);
              end else begin
                dramAddrReg <= _zz_dramAddrReg_1;
              end
            end
            2'b10 : begin
              l2AddrReg <= _zz_dramAddrReg[22:0];
              l1AddrReg <= _zz_l1AddrReg;
            end
            default : begin
              l1AddrReg <= _zz_l1AddrReg_2[15:0];
              l2AddrReg <= {3'd0, _zz_l2AddrReg};
            end
          endcase
          bytesRemaining <= ({4'd0,readData_length} <<< 3'd4);
          readPhase <= 1'b1;
          timeoutCounter <= io_timeoutCfg;
          state <= DmaState_TRANSFER;
        end
        DmaState_TRANSFER : begin
          if(when_DmaController_l242) begin
            state <= DmaState_DONE;
          end else begin
            if(when_DmaController_l244) begin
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
              if(when_DmaController_l357) begin
                timeoutCounter <= io_timeoutCfg;
              end else begin
                if(when_DmaController_l359) begin
                  timeoutCounter <= (timeoutCounter - 20'h00001);
                end
              end
            end
          end
        end
        DmaState_WAIT_DATA : begin
          if(when_DmaController_l368) begin
            readDataBuf <= io_dramRdData;
          end else begin
            if(when_DmaController_l370) begin
              readDataBuf <= io_l2RdData;
            end else begin
              readDataBuf <= io_l1RdData;
            end
          end
          readPhase <= 1'b0;
          state <= DmaState_TRANSFER;
        end
        default : begin
          state <= DmaState_IDLE;
        end
      endcase
      if(!when_DmaController_l388) begin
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
      end
      DmaState_TRANSFER : begin
      end
      DmaState_WAIT_DATA : begin
      end
      default : begin
      end
    endcase
  end


endmodule
