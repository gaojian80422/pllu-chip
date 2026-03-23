// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : L1Sram
// Git hash  : b8ff5bdd9a21195a427a3531279c7dd655f57ede

`timescale 1ns/1ps

module L1Sram (
  output wire [2:0]    io_slotCounter,
  input  wire          io_swap,
  output wire          io_activeBuf,
  input  wire          io_macRdReq,
  input  wire [9:0]    io_macRdAddr,
  output wire [127:0]  io_macRdData,
  output wire          io_macGrant,
  input  wire          io_dmaReq,
  input  wire          io_dmaWr,
  input  wire [9:0]    io_dmaAddr,
  input  wire [127:0]  io_dmaWrData,
  output wire [127:0]  io_dmaRdData,
  output wire          io_dmaGrant,
  input  wire          io_seqRdReq,
  input  wire          io_seqWrReq,
  input  wire          io_seqWrVec,
  input  wire [9:0]    io_seqAddr,
  input  wire [15:0]   io_seqWrData,
  input  wire [127:0]  io_seqWrVecData,
  output wire [15:0]   io_seqRdData,
  output wire [127:0]  io_seqRdVec,
  output wire          io_seqGrant,
  input  wire          io_dbgRdReq,
  input  wire [9:0]    io_dbgRdAddr,
  output wire [127:0]  io_dbgRdData,
  output wire          io_dbgGrant,
  input  wire          reset,
  input  wire          clk
);

  reg        [127:0]  mem_spinal_port0;
  wire                _zz_mem_port;
  wire                _zz_sramRdData;
  reg        [15:0]   _zz_io_seqRdData;
  wire       [4:0]    _zz_4;
  wire       [3:0]    _zz_5;
  wire       [2:0]    _zz_6;
  wire       [1:0]    _zz_7;
  wire       [0:0]    _zz_8;
  wire       [1:0]    _zz_9;
  wire       [0:0]    _zz_10;
  wire       [3:0]    _zz_11;
  wire       [2:0]    _zz_12;
  wire       [1:0]    _zz_13;
  wire       [0:0]    _zz_14;
  wire       [4:0]    _zz_15;
  wire       [2:0]    _zz_16;
  wire       [1:0]    _zz_17;
  wire       [0:0]    _zz_18;
  reg                 _zz_1;
  reg        [2:0]    slotCounter;
  reg                 activeBuf;
  reg                 seqRmwPending;
  wire                macSlot;
  wire                dmaWrSlot;
  wire                sharedSlot;
  wire                dbgSlot;
  wire                macGrantReg;
  wire                dmaGrantReg;
  wire                seqGrantReg;
  wire                dbgGrantReg;
  wire                dmaInSharedSlot;
  reg        [5:0]    sramAddr;
  reg                 sramWrEn;
  reg        [127:0]  sramWrData;
  wire       [127:0]  sramRdData;
  reg        [9:0]    _zz_sramAddr;
  reg        [9:0]    _zz_sramAddr_1;
  reg        [9:0]    _zz_sramAddr_2;
  reg        [9:0]    _zz_sramAddr_3;
  reg        [5:0]    seqRmwAddr;
  reg        [2:0]    seqRmwSlice;
  reg        [15:0]   seqRmwData;
  wire                when_L1Sram_l204;
  reg        [9:0]    _zz_seqRmwAddr;
  reg        [127:0]  _zz_sramWrData;
  wire                when_L1Sram_l230;
  reg        [9:0]    _zz_sramAddr_4;
  reg        [2:0]    seqSliceIdx;
  reg [127:0] mem [0:63];

  assign _zz_4 = ({1'b0,_zz_5} + _zz_15);
  assign _zz_5 = ({1'b0,_zz_6} + _zz_11);
  assign _zz_6 = ({1'b0,_zz_7} + {1'b0,_zz_9});
  assign _zz_8 = macGrantReg;
  assign _zz_7 = {1'd0, _zz_8};
  assign _zz_10 = dmaGrantReg;
  assign _zz_9 = {1'd0, _zz_10};
  assign _zz_12 = {1'b0,_zz_13};
  assign _zz_11 = {1'd0, _zz_12};
  assign _zz_14 = seqGrantReg;
  assign _zz_13 = {1'd0, _zz_14};
  assign _zz_16 = {1'b0,_zz_17};
  assign _zz_15 = {2'd0, _zz_16};
  assign _zz_18 = dbgGrantReg;
  assign _zz_17 = {1'd0, _zz_18};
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

  initial begin
    `ifndef SYNTHESIS
      `ifdef FORMAL
        assume(reset); // L1Sram.scala:L256
      `else
        if(!reset) begin
          $display("ERROR "); // L1Sram.scala:L256
        end
      `endif
    `endif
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
  assign dmaInSharedSlot = (sharedSlot && io_dmaReq);
  assign dmaGrantReg = (((dmaWrSlot && io_dmaReq) && io_dmaWr) || dmaInSharedSlot);
  assign seqGrantReg = ((sharedSlot && (! io_dmaReq)) && (io_seqRdReq || io_seqWrReq));
  assign dbgGrantReg = ((dbgSlot && io_dbgRdReq) && (! seqRmwPending));
  assign io_macGrant = macGrantReg;
  assign io_dmaGrant = dmaGrantReg;
  assign io_seqGrant = seqGrantReg;
  assign io_dbgGrant = dbgGrantReg;
  always @(*) begin
    sramAddr = 6'h0;
    if(macGrantReg) begin
      sramAddr = _zz_sramAddr[9 : 4];
    end else begin
      if(dmaGrantReg) begin
        sramAddr = _zz_sramAddr_1[9 : 4];
      end else begin
        if(seqGrantReg) begin
          sramAddr = _zz_sramAddr_2[9 : 4];
        end else begin
          if(dbgGrantReg) begin
            sramAddr = _zz_sramAddr_3[9 : 4];
          end
        end
      end
    end
    if(seqRmwPending) begin
      sramAddr = seqRmwAddr;
    end
    if(when_L1Sram_l230) begin
      sramAddr = _zz_sramAddr_4[9 : 4];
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
    if(when_L1Sram_l230) begin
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
    if(when_L1Sram_l230) begin
      sramWrData = io_seqWrVecData;
    end
  end

  always @(*) begin
    _zz_sramAddr = io_macRdAddr;
    _zz_sramAddr[9] = (io_macRdAddr[9] ^ activeBuf);
  end

  always @(*) begin
    _zz_sramAddr_1 = io_dmaAddr;
    _zz_sramAddr_1[9] = (io_dmaAddr[9] ^ (! activeBuf));
  end

  always @(*) begin
    _zz_sramAddr_2 = io_seqAddr;
    _zz_sramAddr_2[9] = (io_seqAddr[9] ^ activeBuf);
  end

  always @(*) begin
    _zz_sramAddr_3 = io_dbgRdAddr;
    _zz_sramAddr_3[9] = (io_dbgRdAddr[9] ^ activeBuf);
  end

  assign sramRdData = mem_spinal_port0;
  assign when_L1Sram_l204 = (seqGrantReg && io_seqWrReq);
  always @(*) begin
    _zz_seqRmwAddr = io_seqAddr;
    _zz_seqRmwAddr[9] = (io_seqAddr[9] ^ activeBuf);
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

  assign when_L1Sram_l230 = (io_seqWrVec && seqGrantReg);
  always @(*) begin
    _zz_sramAddr_4 = io_seqAddr;
    _zz_sramAddr_4[9] = (io_seqAddr[9] ^ activeBuf);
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
    end else begin
      slotCounter <= (slotCounter + 3'b001);
      if(io_swap) begin
        activeBuf <= (! activeBuf);
      end
      if(when_L1Sram_l204) begin
        seqRmwPending <= 1'b1;
      end
      if(seqRmwPending) begin
        seqRmwPending <= 1'b0;
      end
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((_zz_4 <= 5'h01)); // L1Sram.scala:L261
        `else
          if(!(_zz_4 <= 5'h01)) begin
            $display("FAILURE "); // L1Sram.scala:L261
            $finish;
          end
        `endif
      `endif
      if(macGrantReg) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(((((slotCounter == 3'b000) || (slotCounter == 3'b001)) || (slotCounter == 3'b010)) || (slotCounter == 3'b100))); // L1Sram.scala:L265
          `else
            if(!((((slotCounter == 3'b000) || (slotCounter == 3'b001)) || (slotCounter == 3'b010)) || (slotCounter == 3'b100))) begin
              $display("FAILURE "); // L1Sram.scala:L265
              $finish;
            end
          `endif
        `endif
      end
      if(dmaGrantReg) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert((((slotCounter == 3'b011) || (slotCounter == 3'b101)) || (slotCounter == 3'b110))); // L1Sram.scala:L270
          `else
            if(!(((slotCounter == 3'b011) || (slotCounter == 3'b101)) || (slotCounter == 3'b110))) begin
              $display("FAILURE "); // L1Sram.scala:L270
              $finish;
            end
          `endif
        `endif
      end
      if(seqGrantReg) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert((slotCounter == 3'b110)); // L1Sram.scala:L275
          `else
            if(!(slotCounter == 3'b110)) begin
              $display("FAILURE "); // L1Sram.scala:L275
              $finish;
            end
          `endif
        `endif
      end
      if(dbgGrantReg) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert((slotCounter == 3'b111)); // L1Sram.scala:L280
          `else
            if(!(slotCounter == 3'b111)) begin
              $display("FAILURE "); // L1Sram.scala:L280
              $finish;
            end
          `endif
        `endif
      end
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((slotCounter <= 3'b111)); // L1Sram.scala:L284
        `else
          if(!(slotCounter <= 3'b111)) begin
            $display("FAILURE "); // L1Sram.scala:L284
            $finish;
          end
        `endif
      `endif
    end
  end

  always @(posedge clk) begin
    if(when_L1Sram_l204) begin
      seqRmwAddr <= _zz_seqRmwAddr[9 : 4];
      seqRmwSlice <= io_seqAddr[3 : 1];
      seqRmwData <= io_seqWrData;
    end
    seqSliceIdx <= io_seqAddr[3 : 1];
  end


endmodule
