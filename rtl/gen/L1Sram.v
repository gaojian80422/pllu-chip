// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : L1Sram
// Git hash  : 612014e9b3650ba2a7b7b6f371745732c8bfdfb4

`timescale 1ns/1ps

module L1Sram (
  output wire [2:0]    io_slotCounter,
  input  wire          io_swap,
  output wire          io_activeBuf,
  input  wire          io_macRdReq,
  input  wire [15:0]   io_macRdAddr,
  output wire [127:0]  io_macRdData,
  output wire          io_macGrant,
  input  wire          io_dmaReq,
  input  wire          io_dmaWr,
  input  wire [15:0]   io_dmaAddr,
  input  wire [127:0]  io_dmaWrData,
  output wire [127:0]  io_dmaRdData,
  output wire          io_dmaGrant,
  input  wire          io_seqRdReq,
  input  wire          io_seqWrReq,
  input  wire          io_seqWrVec,
  input  wire [15:0]   io_seqAddr,
  input  wire [15:0]   io_seqWrData,
  input  wire [127:0]  io_seqWrVecData,
  output wire [15:0]   io_seqRdData,
  output wire [127:0]  io_seqRdVec,
  output wire          io_seqGrant,
  input  wire          io_dbgRdReq,
  input  wire          io_dbgWrReq,
  input  wire [15:0]   io_dbgAddr,
  input  wire [31:0]   io_dbgWrData,
  output wire [127:0]  io_dbgRdData,
  output wire          io_dbgGrant,
  input  wire          clk,
  input  wire          reset
);

  reg        [127:0]  mem_spinal_port0;
  wire                _zz_mem_port;
  wire                _zz_sramRdData;
  reg        [15:0]   _zz_io_seqRdData;
  reg                 _zz_1;
  reg        [2:0]    slotCounter;
  reg                 activeBuf;
  reg                 seqRmwPending;
  reg                 dbgRmwPending;
  wire                macSlot;
  wire                dmaWrSlot;
  wire                sharedSlot;
  wire                dbgSlot;
  wire                macGrantReg;
  wire                dmaGrantReg;
  wire                seqGrantReg;
  wire                dbgGrantReg;
  wire                seqAnyReq;
  wire       [3:0]    starveThreshold;
  reg        [3:0]    seqStarveCnt;
  wire                seqForcePrio;
  wire                dmaInSharedSlot;
  wire                when_L1Sram_l149;
  wire                when_L1Sram_l148;
  reg        [11:0]   sramAddr;
  reg                 sramWrEn;
  reg        [127:0]  sramWrData;
  wire       [127:0]  sramRdData;
  reg        [15:0]   _zz_sramAddr;
  reg        [15:0]   _zz_sramAddr_1;
  reg        [15:0]   _zz_sramAddr_2;
  reg        [11:0]   seqRmwAddr;
  reg        [2:0]    seqRmwSlice;
  reg        [15:0]   seqRmwData;
  wire                when_L1Sram_l225;
  reg        [15:0]   _zz_seqRmwAddr;
  reg        [127:0]  _zz_sramWrData;
  reg        [11:0]   dbgRmwAddr;
  reg        [1:0]    dbgRmwSlice;
  reg        [31:0]   dbgRmwData;
  wire                when_L1Sram_l257;
  reg        [127:0]  _zz_sramWrData_1;
  wire                when_L1Sram_l280;
  reg        [15:0]   _zz_sramAddr_3;
  reg        [2:0]    seqSliceIdx;
  reg [127:0] mem [0:4095];

  assign _zz_sramRdData = 1'b1;
  always @(posedge clk) begin
    if(_zz_sramRdData) begin
      mem_spinal_port0 <= mem[sramAddr];
    end
  end

  always @(posedge clk) begin
    if(_zz_1) begin
      mem[sramAddr] <= sramWrData;
    end
  end

  always @(*) begin
    case(seqSliceIdx)
      3'b000 : _zz_io_seqRdData = sramRdData[15 : 0];
      3'b001 : _zz_io_seqRdData = sramRdData[31 : 16];
      3'b010 : _zz_io_seqRdData = sramRdData[47 : 32];
      3'b011 : _zz_io_seqRdData = sramRdData[63 : 48];
      3'b100 : _zz_io_seqRdData = sramRdData[79 : 64];
      3'b101 : _zz_io_seqRdData = sramRdData[95 : 80];
      3'b110 : _zz_io_seqRdData = sramRdData[111 : 96];
      default : _zz_io_seqRdData = sramRdData[127 : 112];
    endcase
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(sramWrEn) begin
      _zz_1 = 1'b1;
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
  assign when_L1Sram_l149 = (seqStarveCnt != 4'b1111);
  assign when_L1Sram_l148 = (seqAnyReq && io_dmaReq);
  assign dbgGrantReg = (((dbgSlot && (io_dbgRdReq || io_dbgWrReq)) && (! seqRmwPending)) && (! dbgRmwPending));
  assign io_macGrant = macGrantReg;
  assign io_dmaGrant = dmaGrantReg;
  assign io_seqGrant = seqGrantReg;
  assign io_dbgGrant = dbgGrantReg;
  always @(*) begin
    sramAddr = 12'h0;
    if(macGrantReg) begin
      sramAddr = _zz_sramAddr[15 : 4];
    end else begin
      if(dmaGrantReg) begin
        sramAddr = _zz_sramAddr_1[15 : 4];
      end else begin
        if(seqGrantReg) begin
          sramAddr = _zz_sramAddr_2[15 : 4];
        end else begin
          if(dbgGrantReg) begin
            sramAddr = io_dbgAddr[15 : 4];
          end
        end
      end
    end
    if(seqRmwPending) begin
      sramAddr = seqRmwAddr;
    end
    if(dbgRmwPending) begin
      sramAddr = dbgRmwAddr;
    end
    if(when_L1Sram_l280) begin
      sramAddr = _zz_sramAddr_3[15 : 4];
    end
  end

  always @(*) begin
    sramWrEn = 1'b0;
    if(!macGrantReg) begin
      if(dmaGrantReg) begin
        if(io_dmaWr) begin
          sramWrEn = 1'b1;
        end
      end else begin
        if(seqGrantReg) begin
          if(io_seqWrReq) begin
            sramWrEn = 1'b0;
          end
        end
      end
    end
    if(seqRmwPending) begin
      sramWrEn = 1'b1;
    end
    if(dbgRmwPending) begin
      sramWrEn = 1'b1;
    end
    if(when_L1Sram_l280) begin
      sramWrEn = 1'b1;
    end
  end

  always @(*) begin
    sramWrData = 128'h0;
    if(!macGrantReg) begin
      if(dmaGrantReg) begin
        if(io_dmaWr) begin
          sramWrData = io_dmaWrData;
        end
      end
    end
    if(seqRmwPending) begin
      sramWrData = _zz_sramWrData;
    end
    if(dbgRmwPending) begin
      sramWrData = _zz_sramWrData_1;
    end
    if(when_L1Sram_l280) begin
      sramWrData = io_seqWrVecData;
    end
  end

  always @(*) begin
    _zz_sramAddr = io_macRdAddr;
    _zz_sramAddr[15] = (io_macRdAddr[15] ^ activeBuf);
  end

  always @(*) begin
    _zz_sramAddr_1 = io_dmaAddr;
    _zz_sramAddr_1[15] = (io_dmaAddr[15] ^ (! activeBuf));
  end

  always @(*) begin
    _zz_sramAddr_2 = io_seqAddr;
    _zz_sramAddr_2[15] = (io_seqAddr[15] ^ activeBuf);
  end

  assign sramRdData = mem_spinal_port0;
  assign when_L1Sram_l225 = (seqGrantReg && io_seqWrReq);
  always @(*) begin
    _zz_seqRmwAddr = io_seqAddr;
    _zz_seqRmwAddr[15] = (io_seqAddr[15] ^ activeBuf);
  end

  always @(*) begin
    _zz_sramWrData = sramRdData;
    case(seqRmwSlice)
      3'b000 : begin
        _zz_sramWrData[15 : 0] = seqRmwData;
      end
      3'b001 : begin
        _zz_sramWrData[31 : 16] = seqRmwData;
      end
      3'b010 : begin
        _zz_sramWrData[47 : 32] = seqRmwData;
      end
      3'b011 : begin
        _zz_sramWrData[63 : 48] = seqRmwData;
      end
      3'b100 : begin
        _zz_sramWrData[79 : 64] = seqRmwData;
      end
      3'b101 : begin
        _zz_sramWrData[95 : 80] = seqRmwData;
      end
      3'b110 : begin
        _zz_sramWrData[111 : 96] = seqRmwData;
      end
      default : begin
        _zz_sramWrData[127 : 112] = seqRmwData;
      end
    endcase
  end

  assign when_L1Sram_l257 = (dbgGrantReg && io_dbgWrReq);
  always @(*) begin
    _zz_sramWrData_1 = sramRdData;
    case(dbgRmwSlice)
      2'b00 : begin
        _zz_sramWrData_1[31 : 0] = dbgRmwData;
      end
      2'b01 : begin
        _zz_sramWrData_1[63 : 32] = dbgRmwData;
      end
      2'b10 : begin
        _zz_sramWrData_1[95 : 64] = dbgRmwData;
      end
      default : begin
        _zz_sramWrData_1[127 : 96] = dbgRmwData;
      end
    endcase
  end

  assign when_L1Sram_l280 = (io_seqWrVec && seqGrantReg);
  always @(*) begin
    _zz_sramAddr_3 = io_seqAddr;
    _zz_sramAddr_3[15] = (io_seqAddr[15] ^ activeBuf);
  end

  assign io_macRdData = sramRdData;
  assign io_dmaRdData = sramRdData;
  assign io_dbgRdData = sramRdData;
  assign io_seqRdData = _zz_io_seqRdData;
  assign io_seqRdVec = sramRdData;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      slotCounter <= 3'b000;
      activeBuf <= 1'b0;
      seqRmwPending <= 1'b0;
      dbgRmwPending <= 1'b0;
      seqStarveCnt <= 4'b0000;
    end else begin
      slotCounter <= (slotCounter + 3'b001);
      if(io_swap) begin
        activeBuf <= (! activeBuf);
      end
      if(sharedSlot) begin
        if(seqGrantReg) begin
          seqStarveCnt <= 4'b0000;
        end else begin
          if(when_L1Sram_l148) begin
            if(when_L1Sram_l149) begin
              seqStarveCnt <= (seqStarveCnt + 4'b0001);
            end
          end
        end
      end
      if(when_L1Sram_l225) begin
        seqRmwPending <= 1'b1;
      end
      if(seqRmwPending) begin
        seqRmwPending <= 1'b0;
      end
      if(when_L1Sram_l257) begin
        dbgRmwPending <= 1'b1;
      end
      if(dbgRmwPending) begin
        dbgRmwPending <= 1'b0;
      end
    end
  end

  always @(posedge clk) begin
    if(when_L1Sram_l225) begin
      seqRmwAddr <= _zz_seqRmwAddr[15 : 4];
      seqRmwSlice <= io_seqAddr[3 : 1];
      seqRmwData <= io_seqWrData;
    end
    if(when_L1Sram_l257) begin
      dbgRmwAddr <= io_dbgAddr[15 : 4];
      dbgRmwSlice <= io_dbgAddr[3 : 2];
      dbgRmwData <= io_dbgWrData;
    end
    seqSliceIdx <= io_seqAddr[3 : 1];
  end


endmodule
