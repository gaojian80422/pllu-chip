// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : L1SramDualPort
// Git hash  : 758dfe67ef6d05e74e3dca48adadc5b7286c4545

`timescale 1ns/1ps

module L1SramDualPort (
  output wire [2:0]    io_slotCounter,
  input  wire          io_swap,
  output wire          io_activeBuf,
  input  wire          io_macRdReq,
  input  wire [14:0]   io_macRdAddr,
  output wire [127:0]  io_macRdData,
  output wire          io_macGrant,
  input  wire          io_dmaReq,
  input  wire          io_dmaWr,
  input  wire [14:0]   io_dmaAddr,
  input  wire [127:0]  io_dmaWrData,
  output wire [127:0]  io_dmaRdData,
  output wire          io_dmaGrant,
  input  wire          io_seqRdReq,
  input  wire          io_seqWrReq,
  input  wire          io_seqWrVec,
  input  wire [14:0]   io_seqAddr,
  input  wire [15:0]   io_seqWrData,
  input  wire [127:0]  io_seqWrVecData,
  output wire [15:0]   io_seqRdData,
  output wire [127:0]  io_seqRdVec,
  output wire          io_seqGrant,
  input  wire          io_dbgRdReq,
  input  wire          io_dbgWrReq,
  input  wire [14:0]   io_dbgAddr,
  input  wire [31:0]   io_dbgWrData,
  output wire [127:0]  io_dbgRdData,
  output wire          io_dbgGrant,
  input  wire          io_dmaB_req,
  input  wire          io_dmaB_wr,
  input  wire [14:0]   io_dmaB_addr,
  input  wire [127:0]  io_dmaB_wrData,
  output wire [127:0]  io_dmaB_rdData,
  output wire          io_dmaB_grant,
  input  wire          clk,
  input  wire          reset
);

  reg        [127:0]  mem_spinal_port0;
  reg        [127:0]  mem_spinal_port2;
  wire                _zz_mem_port;
  wire                _zz_portA_rdData;
  reg        [15:0]   _zz_io_seqRdData;
  reg                 _zz_1;
  reg                 _zz_2;
  reg        [2:0]    slotCounter;
  reg                 activeBuf;
  reg                 seqRmwPending;
  reg                 dbgRmwPending;
  wire                macSlot;
  wire                dmaWrSlot;
  wire                sharedSlot;
  wire                dbgSlot;
  wire                macGrantReg;
  wire                seqAnyReq;
  wire       [3:0]    starveThreshold;
  reg        [3:0]    seqStarveCnt;
  wire                seqForcePrio;
  wire                dmaInSharedSlot;
  wire                dmaGrantReg;
  wire                seqGrantReg;
  wire                dbgGrantReg;
  wire                when_L1SramDualPort_l126;
  wire                when_L1SramDualPort_l125;
  reg        [10:0]   portA_addr;
  reg                 portA_wrEn;
  reg        [127:0]  portA_wrData;
  reg        [14:0]   _zz_portA_addr;
  reg        [14:0]   _zz_portA_addr_1;
  reg        [14:0]   _zz_portA_addr_2;
  wire       [127:0]  portA_rdData;
  reg        [10:0]   seqRmwAddr;
  reg        [2:0]    seqRmwSlice;
  reg        [15:0]   seqRmwData;
  wire                when_L1SramDualPort_l169;
  reg        [14:0]   _zz_seqRmwAddr;
  reg        [127:0]  _zz_portA_wrData;
  reg        [10:0]   dbgRmwAddr;
  reg        [1:0]    dbgRmwSlice;
  reg        [31:0]   dbgRmwData;
  wire                when_L1SramDualPort_l195;
  reg        [127:0]  _zz_portA_wrData_1;
  wire                when_L1SramDualPort_l218;
  reg        [14:0]   _zz_portA_addr_3;
  reg        [2:0]    seqSliceIdx;
  wire       [10:0]   portB_wordAddr;
  reg        [14:0]   _zz_portB_wordAddr;
  wire                _zz_io_dmaB_rdData;
  wire                when_L1SramDualPort_l244;
  reg                 io_dmaB_req_regNext;
  reg [127:0] mem [0:2047];

  assign _zz_portA_rdData = 1'b1;
  always @(posedge clk) begin
    if(_zz_portA_rdData) begin
      mem_spinal_port0 <= mem[portA_addr];
    end
  end

  always @(posedge clk) begin
    if(_zz_2) begin
      mem[portA_addr] <= portA_wrData;
    end
  end

  always @(posedge clk) begin
    if(_zz_io_dmaB_rdData) begin
      mem_spinal_port2 <= mem[portB_wordAddr];
    end
  end

  always @(posedge clk) begin
    if(_zz_1) begin
      mem[portB_wordAddr] <= io_dmaB_wrData;
    end
  end

  always @(*) begin
    case(seqSliceIdx)
      3'b000 : _zz_io_seqRdData = portA_rdData[15 : 0];
      3'b001 : _zz_io_seqRdData = portA_rdData[31 : 16];
      3'b010 : _zz_io_seqRdData = portA_rdData[47 : 32];
      3'b011 : _zz_io_seqRdData = portA_rdData[63 : 48];
      3'b100 : _zz_io_seqRdData = portA_rdData[79 : 64];
      3'b101 : _zz_io_seqRdData = portA_rdData[95 : 80];
      3'b110 : _zz_io_seqRdData = portA_rdData[111 : 96];
      default : _zz_io_seqRdData = portA_rdData[127 : 112];
    endcase
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(when_L1SramDualPort_l244) begin
      _zz_1 = 1'b1;
    end
  end

  always @(*) begin
    _zz_2 = 1'b0;
    if(portA_wrEn) begin
      _zz_2 = 1'b1;
    end
  end

  assign io_slotCounter = slotCounter;
  assign io_activeBuf = activeBuf;
  assign macSlot = ((((slotCounter == 3'b000) || (slotCounter == 3'b001)) || (slotCounter == 3'b010)) || (slotCounter == 3'b100));
  assign dmaWrSlot = ((slotCounter == 3'b011) || (slotCounter == 3'b101));
  assign sharedSlot = (slotCounter == 3'b110);
  assign dbgSlot = (slotCounter == 3'b111);
  assign macGrantReg = (macSlot && io_macRdReq);
  assign seqAnyReq = ((io_seqRdReq || io_seqWrReq) || io_seqWrVec);
  assign starveThreshold = 4'b0100;
  assign seqForcePrio = (starveThreshold <= seqStarveCnt);
  assign dmaInSharedSlot = ((sharedSlot && io_dmaReq) && (! seqForcePrio));
  assign dmaGrantReg = (((dmaWrSlot && io_dmaReq) && io_dmaWr) || dmaInSharedSlot);
  assign seqGrantReg = ((sharedSlot && seqAnyReq) && ((! io_dmaReq) || seqForcePrio));
  assign dbgGrantReg = (((dbgSlot && (io_dbgRdReq || io_dbgWrReq)) && (! seqRmwPending)) && (! dbgRmwPending));
  assign when_L1SramDualPort_l126 = (seqStarveCnt != 4'b1111);
  assign when_L1SramDualPort_l125 = (seqAnyReq && io_dmaReq);
  assign io_macGrant = macGrantReg;
  assign io_dmaGrant = dmaGrantReg;
  assign io_seqGrant = seqGrantReg;
  assign io_dbgGrant = dbgGrantReg;
  always @(*) begin
    portA_addr = 11'h0;
    if(macGrantReg) begin
      portA_addr = _zz_portA_addr[14 : 4];
    end else begin
      if(dmaGrantReg) begin
        portA_addr = _zz_portA_addr_1[14 : 4];
      end else begin
        if(seqGrantReg) begin
          portA_addr = _zz_portA_addr_2[14 : 4];
        end else begin
          if(dbgGrantReg) begin
            portA_addr = io_dbgAddr[14 : 4];
          end
        end
      end
    end
    if(seqRmwPending) begin
      portA_addr = seqRmwAddr;
    end
    if(dbgRmwPending) begin
      portA_addr = dbgRmwAddr;
    end
    if(when_L1SramDualPort_l218) begin
      portA_addr = _zz_portA_addr_3[14 : 4];
    end
  end

  always @(*) begin
    portA_wrEn = 1'b0;
    if(!macGrantReg) begin
      if(dmaGrantReg) begin
        if(io_dmaWr) begin
          portA_wrEn = 1'b1;
        end
      end
    end
    if(seqRmwPending) begin
      portA_wrEn = 1'b1;
    end
    if(dbgRmwPending) begin
      portA_wrEn = 1'b1;
    end
    if(when_L1SramDualPort_l218) begin
      portA_wrEn = 1'b1;
    end
  end

  always @(*) begin
    portA_wrData = 128'h0;
    if(!macGrantReg) begin
      if(dmaGrantReg) begin
        if(io_dmaWr) begin
          portA_wrData = io_dmaWrData;
        end
      end
    end
    if(seqRmwPending) begin
      portA_wrData = _zz_portA_wrData;
    end
    if(dbgRmwPending) begin
      portA_wrData = _zz_portA_wrData_1;
    end
    if(when_L1SramDualPort_l218) begin
      portA_wrData = io_seqWrVecData;
    end
  end

  always @(*) begin
    _zz_portA_addr = io_macRdAddr;
    _zz_portA_addr[14] = (io_macRdAddr[14] ^ activeBuf);
  end

  always @(*) begin
    _zz_portA_addr_1 = io_dmaAddr;
    _zz_portA_addr_1[14] = (io_dmaAddr[14] ^ (! activeBuf));
  end

  always @(*) begin
    _zz_portA_addr_2 = io_seqAddr;
    _zz_portA_addr_2[14] = (io_seqAddr[14] ^ activeBuf);
  end

  assign portA_rdData = mem_spinal_port0;
  assign when_L1SramDualPort_l169 = (seqGrantReg && io_seqWrReq);
  always @(*) begin
    _zz_seqRmwAddr = io_seqAddr;
    _zz_seqRmwAddr[14] = (io_seqAddr[14] ^ activeBuf);
  end

  always @(*) begin
    _zz_portA_wrData = portA_rdData;
    case(seqRmwSlice)
      3'b000 : begin
        _zz_portA_wrData[15 : 0] = seqRmwData;
      end
      3'b001 : begin
        _zz_portA_wrData[31 : 16] = seqRmwData;
      end
      3'b010 : begin
        _zz_portA_wrData[47 : 32] = seqRmwData;
      end
      3'b011 : begin
        _zz_portA_wrData[63 : 48] = seqRmwData;
      end
      3'b100 : begin
        _zz_portA_wrData[79 : 64] = seqRmwData;
      end
      3'b101 : begin
        _zz_portA_wrData[95 : 80] = seqRmwData;
      end
      3'b110 : begin
        _zz_portA_wrData[111 : 96] = seqRmwData;
      end
      default : begin
        _zz_portA_wrData[127 : 112] = seqRmwData;
      end
    endcase
  end

  assign when_L1SramDualPort_l195 = (dbgGrantReg && io_dbgWrReq);
  always @(*) begin
    _zz_portA_wrData_1 = portA_rdData;
    case(dbgRmwSlice)
      2'b00 : begin
        _zz_portA_wrData_1[31 : 0] = dbgRmwData;
      end
      2'b01 : begin
        _zz_portA_wrData_1[63 : 32] = dbgRmwData;
      end
      2'b10 : begin
        _zz_portA_wrData_1[95 : 64] = dbgRmwData;
      end
      default : begin
        _zz_portA_wrData_1[127 : 96] = dbgRmwData;
      end
    endcase
  end

  assign when_L1SramDualPort_l218 = (io_seqWrVec && seqGrantReg);
  always @(*) begin
    _zz_portA_addr_3 = io_seqAddr;
    _zz_portA_addr_3[14] = (io_seqAddr[14] ^ activeBuf);
  end

  assign io_macRdData = portA_rdData;
  assign io_dmaRdData = portA_rdData;
  assign io_dbgRdData = portA_rdData;
  assign io_seqRdData = _zz_io_seqRdData;
  assign io_seqRdVec = portA_rdData;
  always @(*) begin
    _zz_portB_wordAddr = io_dmaB_addr;
    _zz_portB_wordAddr[14] = (io_dmaB_addr[14] ^ (! activeBuf));
  end

  assign portB_wordAddr = _zz_portB_wordAddr[14 : 4];
  assign _zz_io_dmaB_rdData = (io_dmaB_req && (! io_dmaB_wr));
  assign io_dmaB_rdData = mem_spinal_port2;
  assign when_L1SramDualPort_l244 = (io_dmaB_req && io_dmaB_wr);
  assign io_dmaB_grant = io_dmaB_req_regNext;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      slotCounter <= 3'b000;
      activeBuf <= 1'b0;
      seqRmwPending <= 1'b0;
      dbgRmwPending <= 1'b0;
      seqStarveCnt <= 4'b0000;
      io_dmaB_req_regNext <= 1'b0;
    end else begin
      slotCounter <= (slotCounter + 3'b001);
      if(io_swap) begin
        activeBuf <= (! activeBuf);
      end
      if(sharedSlot) begin
        if(seqGrantReg) begin
          seqStarveCnt <= 4'b0000;
        end else begin
          if(when_L1SramDualPort_l125) begin
            if(when_L1SramDualPort_l126) begin
              seqStarveCnt <= (seqStarveCnt + 4'b0001);
            end
          end
        end
      end
      if(when_L1SramDualPort_l169) begin
        seqRmwPending <= 1'b1;
      end
      if(seqRmwPending) begin
        seqRmwPending <= 1'b0;
      end
      if(when_L1SramDualPort_l195) begin
        dbgRmwPending <= 1'b1;
      end
      if(dbgRmwPending) begin
        dbgRmwPending <= 1'b0;
      end
      io_dmaB_req_regNext <= io_dmaB_req;
    end
  end

  always @(posedge clk) begin
    if(when_L1SramDualPort_l169) begin
      seqRmwAddr <= _zz_seqRmwAddr[14 : 4];
      seqRmwSlice <= io_seqAddr[3 : 1];
      seqRmwData <= io_seqWrData;
    end
    if(when_L1SramDualPort_l195) begin
      dbgRmwAddr <= io_dbgAddr[14 : 4];
      dbgRmwSlice <= io_dbgAddr[3 : 2];
      dbgRmwData <= io_dbgWrData;
    end
    seqSliceIdx <= io_seqAddr[3 : 1];
  end


endmodule
