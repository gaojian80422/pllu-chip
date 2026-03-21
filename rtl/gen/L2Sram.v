// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : L2Sram
// Git hash  : b05f20591af1fa6da9b426ea246e5b2935ea4b48

`timescale 1ns/1ps

module L2Sram (
  input  wire          io_dmaReq,
  input  wire          io_dmaWr,
  input  wire [22:0]   io_dmaAddr,
  input  wire [127:0]  io_dmaWrData,
  output wire [127:0]  io_dmaRdData,
  output wire          io_dmaGrant,
  input  wire          io_plluReq,
  input  wire          io_plluWr,
  input  wire [22:0]   io_plluAddr,
  input  wire [127:0]  io_plluWrData,
  output wire [127:0]  io_plluRdData,
  output wire          io_plluGrant,
  input  wire          io_rvReq,
  input  wire          io_rvWr,
  input  wire [22:0]   io_rvAddr,
  input  wire [127:0]  io_rvWrData,
  input  wire [15:0]   io_rvWrMask,
  output wire [127:0]  io_rvRdData,
  output wire          io_rvGrant,
  input  wire          clk,
  input  wire          reset
);

  reg        [127:0]  mem_spinal_port0;
  wire       [18:0]   _zz_sramAddr;
  wire       [18:0]   _zz_sramAddr_1;
  wire       [18:0]   _zz_sramAddr_2;
  wire                _zz_mem_port;
  wire                _zz_sramRdData;
  reg                 _zz_1;
  reg                 _zz_2;
  reg        [7:0]    rvStarveCtr;
  wire                forceRvGrant;
  wire                dmaGrantSig;
  wire                plluGrantSig;
  wire                rvGrantSig;
  wire                when_L2Sram_l63;
  reg        [13:0]   sramAddr;
  reg                 sramWrEn;
  reg        [127:0]  sramWrData;
  reg        [15:0]   sramWrMask;
  reg                 sramUseMask;
  wire       [127:0]  sramRdData;
  reg [7:0] mem_symbol0 [0:16383];
  reg [7:0] mem_symbol1 [0:16383];
  reg [7:0] mem_symbol2 [0:16383];
  reg [7:0] mem_symbol3 [0:16383];
  reg [7:0] mem_symbol4 [0:16383];
  reg [7:0] mem_symbol5 [0:16383];
  reg [7:0] mem_symbol6 [0:16383];
  reg [7:0] mem_symbol7 [0:16383];
  reg [7:0] mem_symbol8 [0:16383];
  reg [7:0] mem_symbol9 [0:16383];
  reg [7:0] mem_symbol10 [0:16383];
  reg [7:0] mem_symbol11 [0:16383];
  reg [7:0] mem_symbol12 [0:16383];
  reg [7:0] mem_symbol13 [0:16383];
  reg [7:0] mem_symbol14 [0:16383];
  reg [7:0] mem_symbol15 [0:16383];
  reg [7:0] _zz_memsymbol_read;
  reg [7:0] _zz_memsymbol_read_1;
  reg [7:0] _zz_memsymbol_read_2;
  reg [7:0] _zz_memsymbol_read_3;
  reg [7:0] _zz_memsymbol_read_4;
  reg [7:0] _zz_memsymbol_read_5;
  reg [7:0] _zz_memsymbol_read_6;
  reg [7:0] _zz_memsymbol_read_7;
  reg [7:0] _zz_memsymbol_read_8;
  reg [7:0] _zz_memsymbol_read_9;
  reg [7:0] _zz_memsymbol_read_10;
  reg [7:0] _zz_memsymbol_read_11;
  reg [7:0] _zz_memsymbol_read_12;
  reg [7:0] _zz_memsymbol_read_13;
  reg [7:0] _zz_memsymbol_read_14;
  reg [7:0] _zz_memsymbol_read_15;

  assign _zz_sramAddr = io_dmaAddr[22 : 4];
  assign _zz_sramAddr_1 = io_plluAddr[22 : 4];
  assign _zz_sramAddr_2 = io_rvAddr[22 : 4];
  assign _zz_sramRdData = 1'b1;
  always @(*) begin
    mem_spinal_port0 = {_zz_memsymbol_read_15, _zz_memsymbol_read_14, _zz_memsymbol_read_13, _zz_memsymbol_read_12, _zz_memsymbol_read_11, _zz_memsymbol_read_10, _zz_memsymbol_read_9, _zz_memsymbol_read_8, _zz_memsymbol_read_7, _zz_memsymbol_read_6, _zz_memsymbol_read_5, _zz_memsymbol_read_4, _zz_memsymbol_read_3, _zz_memsymbol_read_2, _zz_memsymbol_read_1, _zz_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_sramRdData) begin
      _zz_memsymbol_read <= mem_symbol0[sramAddr];
      _zz_memsymbol_read_1 <= mem_symbol1[sramAddr];
      _zz_memsymbol_read_2 <= mem_symbol2[sramAddr];
      _zz_memsymbol_read_3 <= mem_symbol3[sramAddr];
      _zz_memsymbol_read_4 <= mem_symbol4[sramAddr];
      _zz_memsymbol_read_5 <= mem_symbol5[sramAddr];
      _zz_memsymbol_read_6 <= mem_symbol6[sramAddr];
      _zz_memsymbol_read_7 <= mem_symbol7[sramAddr];
      _zz_memsymbol_read_8 <= mem_symbol8[sramAddr];
      _zz_memsymbol_read_9 <= mem_symbol9[sramAddr];
      _zz_memsymbol_read_10 <= mem_symbol10[sramAddr];
      _zz_memsymbol_read_11 <= mem_symbol11[sramAddr];
      _zz_memsymbol_read_12 <= mem_symbol12[sramAddr];
      _zz_memsymbol_read_13 <= mem_symbol13[sramAddr];
      _zz_memsymbol_read_14 <= mem_symbol14[sramAddr];
      _zz_memsymbol_read_15 <= mem_symbol15[sramAddr];
    end
  end

  always @(posedge clk) begin
    if(sramWrMask[0] && _zz_2) begin
      mem_symbol0[sramAddr] <= sramWrData[7 : 0];
    end
    if(sramWrMask[1] && _zz_2) begin
      mem_symbol1[sramAddr] <= sramWrData[15 : 8];
    end
    if(sramWrMask[2] && _zz_2) begin
      mem_symbol2[sramAddr] <= sramWrData[23 : 16];
    end
    if(sramWrMask[3] && _zz_2) begin
      mem_symbol3[sramAddr] <= sramWrData[31 : 24];
    end
    if(sramWrMask[4] && _zz_2) begin
      mem_symbol4[sramAddr] <= sramWrData[39 : 32];
    end
    if(sramWrMask[5] && _zz_2) begin
      mem_symbol5[sramAddr] <= sramWrData[47 : 40];
    end
    if(sramWrMask[6] && _zz_2) begin
      mem_symbol6[sramAddr] <= sramWrData[55 : 48];
    end
    if(sramWrMask[7] && _zz_2) begin
      mem_symbol7[sramAddr] <= sramWrData[63 : 56];
    end
    if(sramWrMask[8] && _zz_2) begin
      mem_symbol8[sramAddr] <= sramWrData[71 : 64];
    end
    if(sramWrMask[9] && _zz_2) begin
      mem_symbol9[sramAddr] <= sramWrData[79 : 72];
    end
    if(sramWrMask[10] && _zz_2) begin
      mem_symbol10[sramAddr] <= sramWrData[87 : 80];
    end
    if(sramWrMask[11] && _zz_2) begin
      mem_symbol11[sramAddr] <= sramWrData[95 : 88];
    end
    if(sramWrMask[12] && _zz_2) begin
      mem_symbol12[sramAddr] <= sramWrData[103 : 96];
    end
    if(sramWrMask[13] && _zz_2) begin
      mem_symbol13[sramAddr] <= sramWrData[111 : 104];
    end
    if(sramWrMask[14] && _zz_2) begin
      mem_symbol14[sramAddr] <= sramWrData[119 : 112];
    end
    if(sramWrMask[15] && _zz_2) begin
      mem_symbol15[sramAddr] <= sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_1) begin
      mem_symbol0[sramAddr] <= sramWrData[7 : 0];
    end
    if(_zz_1) begin
      mem_symbol1[sramAddr] <= sramWrData[15 : 8];
    end
    if(_zz_1) begin
      mem_symbol2[sramAddr] <= sramWrData[23 : 16];
    end
    if(_zz_1) begin
      mem_symbol3[sramAddr] <= sramWrData[31 : 24];
    end
    if(_zz_1) begin
      mem_symbol4[sramAddr] <= sramWrData[39 : 32];
    end
    if(_zz_1) begin
      mem_symbol5[sramAddr] <= sramWrData[47 : 40];
    end
    if(_zz_1) begin
      mem_symbol6[sramAddr] <= sramWrData[55 : 48];
    end
    if(_zz_1) begin
      mem_symbol7[sramAddr] <= sramWrData[63 : 56];
    end
    if(_zz_1) begin
      mem_symbol8[sramAddr] <= sramWrData[71 : 64];
    end
    if(_zz_1) begin
      mem_symbol9[sramAddr] <= sramWrData[79 : 72];
    end
    if(_zz_1) begin
      mem_symbol10[sramAddr] <= sramWrData[87 : 80];
    end
    if(_zz_1) begin
      mem_symbol11[sramAddr] <= sramWrData[95 : 88];
    end
    if(_zz_1) begin
      mem_symbol12[sramAddr] <= sramWrData[103 : 96];
    end
    if(_zz_1) begin
      mem_symbol13[sramAddr] <= sramWrData[111 : 104];
    end
    if(_zz_1) begin
      mem_symbol14[sramAddr] <= sramWrData[119 : 112];
    end
    if(_zz_1) begin
      mem_symbol15[sramAddr] <= sramWrData[127 : 120];
    end
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(sramWrEn) begin
      if(!sramUseMask) begin
        _zz_1 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_2 = 1'b0;
    if(sramWrEn) begin
      if(sramUseMask) begin
        _zz_2 = 1'b1;
      end
    end
  end

  assign forceRvGrant = (8'hc8 <= rvStarveCtr);
  assign dmaGrantSig = (io_dmaReq && (! forceRvGrant));
  assign plluGrantSig = ((io_plluReq && (! io_dmaReq)) && (! forceRvGrant));
  assign rvGrantSig = (io_rvReq && (((! io_dmaReq) && (! io_plluReq)) || forceRvGrant));
  assign when_L2Sram_l63 = (io_rvReq && (! rvGrantSig));
  assign io_dmaGrant = dmaGrantSig;
  assign io_plluGrant = plluGrantSig;
  assign io_rvGrant = rvGrantSig;
  always @(*) begin
    sramAddr = 14'h0;
    if(dmaGrantSig) begin
      sramAddr = _zz_sramAddr[13:0];
    end else begin
      if(plluGrantSig) begin
        sramAddr = _zz_sramAddr_1[13:0];
      end else begin
        if(rvGrantSig) begin
          sramAddr = _zz_sramAddr_2[13:0];
        end
      end
    end
  end

  always @(*) begin
    sramWrEn = 1'b0;
    if(dmaGrantSig) begin
      if(io_dmaWr) begin
        sramWrEn = 1'b1;
      end
    end else begin
      if(plluGrantSig) begin
        if(io_plluWr) begin
          sramWrEn = 1'b1;
        end
      end else begin
        if(rvGrantSig) begin
          if(io_rvWr) begin
            sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    sramWrData = 128'h0;
    if(dmaGrantSig) begin
      if(io_dmaWr) begin
        sramWrData = io_dmaWrData;
      end
    end else begin
      if(plluGrantSig) begin
        if(io_plluWr) begin
          sramWrData = io_plluWrData;
        end
      end else begin
        if(rvGrantSig) begin
          if(io_rvWr) begin
            sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    sramWrMask = 16'hffff;
    if(!dmaGrantSig) begin
      if(!plluGrantSig) begin
        if(rvGrantSig) begin
          if(io_rvWr) begin
            sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    sramUseMask = 1'b0;
    if(!dmaGrantSig) begin
      if(!plluGrantSig) begin
        if(rvGrantSig) begin
          if(io_rvWr) begin
            sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign sramRdData = mem_spinal_port0;
  assign io_dmaRdData = sramRdData;
  assign io_plluRdData = sramRdData;
  assign io_rvRdData = sramRdData;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      rvStarveCtr <= 8'h0;
    end else begin
      if(when_L2Sram_l63) begin
        rvStarveCtr <= (rvStarveCtr + 8'h01);
      end else begin
        rvStarveCtr <= 8'h0;
      end
    end
  end


endmodule
