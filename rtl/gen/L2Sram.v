// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : L2Sram
// Git hash  : 0907a8a58c3d22c903765dde4b6fa0ce2849e5f4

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

  reg        [127:0]  banks_0_mem_spinal_port0;
  wire                _zz_banks_0_mem_port;
  wire                _zz_banks_0_rdData;
  reg                 _zz_1;
  reg                 _zz_2;
  reg        [7:0]    banks_0_rvStarveCtr;
  wire                banks_0_forceRvGrant;
  wire                banks_0_dmaGrant;
  wire                banks_0_plluGrant;
  wire                banks_0_rvGrant;
  wire                when_L2Sram_l106;
  reg        [13:0]   banks_0_sramAddr;
  reg                 banks_0_sramWrEn;
  reg        [127:0]  banks_0_sramWrData;
  reg        [15:0]   banks_0_sramWrMask;
  reg                 banks_0_sramUseMask;
  wire       [127:0]  banks_0_rdData;
  reg [7:0] banks_0_mem_symbol0 [0:16383];
  reg [7:0] banks_0_mem_symbol1 [0:16383];
  reg [7:0] banks_0_mem_symbol2 [0:16383];
  reg [7:0] banks_0_mem_symbol3 [0:16383];
  reg [7:0] banks_0_mem_symbol4 [0:16383];
  reg [7:0] banks_0_mem_symbol5 [0:16383];
  reg [7:0] banks_0_mem_symbol6 [0:16383];
  reg [7:0] banks_0_mem_symbol7 [0:16383];
  reg [7:0] banks_0_mem_symbol8 [0:16383];
  reg [7:0] banks_0_mem_symbol9 [0:16383];
  reg [7:0] banks_0_mem_symbol10 [0:16383];
  reg [7:0] banks_0_mem_symbol11 [0:16383];
  reg [7:0] banks_0_mem_symbol12 [0:16383];
  reg [7:0] banks_0_mem_symbol13 [0:16383];
  reg [7:0] banks_0_mem_symbol14 [0:16383];
  reg [7:0] banks_0_mem_symbol15 [0:16383];
  reg [7:0] _zz_banks_0_memsymbol_read;
  reg [7:0] _zz_banks_0_memsymbol_read_1;
  reg [7:0] _zz_banks_0_memsymbol_read_2;
  reg [7:0] _zz_banks_0_memsymbol_read_3;
  reg [7:0] _zz_banks_0_memsymbol_read_4;
  reg [7:0] _zz_banks_0_memsymbol_read_5;
  reg [7:0] _zz_banks_0_memsymbol_read_6;
  reg [7:0] _zz_banks_0_memsymbol_read_7;
  reg [7:0] _zz_banks_0_memsymbol_read_8;
  reg [7:0] _zz_banks_0_memsymbol_read_9;
  reg [7:0] _zz_banks_0_memsymbol_read_10;
  reg [7:0] _zz_banks_0_memsymbol_read_11;
  reg [7:0] _zz_banks_0_memsymbol_read_12;
  reg [7:0] _zz_banks_0_memsymbol_read_13;
  reg [7:0] _zz_banks_0_memsymbol_read_14;
  reg [7:0] _zz_banks_0_memsymbol_read_15;

  assign _zz_banks_0_rdData = 1'b1;
  always @(*) begin
    banks_0_mem_spinal_port0 = {_zz_banks_0_memsymbol_read_15, _zz_banks_0_memsymbol_read_14, _zz_banks_0_memsymbol_read_13, _zz_banks_0_memsymbol_read_12, _zz_banks_0_memsymbol_read_11, _zz_banks_0_memsymbol_read_10, _zz_banks_0_memsymbol_read_9, _zz_banks_0_memsymbol_read_8, _zz_banks_0_memsymbol_read_7, _zz_banks_0_memsymbol_read_6, _zz_banks_0_memsymbol_read_5, _zz_banks_0_memsymbol_read_4, _zz_banks_0_memsymbol_read_3, _zz_banks_0_memsymbol_read_2, _zz_banks_0_memsymbol_read_1, _zz_banks_0_memsymbol_read};
  end
  always @(posedge clk) begin
    if(_zz_banks_0_rdData) begin
      _zz_banks_0_memsymbol_read <= banks_0_mem_symbol0[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_1 <= banks_0_mem_symbol1[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_2 <= banks_0_mem_symbol2[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_3 <= banks_0_mem_symbol3[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_4 <= banks_0_mem_symbol4[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_5 <= banks_0_mem_symbol5[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_6 <= banks_0_mem_symbol6[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_7 <= banks_0_mem_symbol7[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_8 <= banks_0_mem_symbol8[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_9 <= banks_0_mem_symbol9[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_10 <= banks_0_mem_symbol10[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_11 <= banks_0_mem_symbol11[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_12 <= banks_0_mem_symbol12[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_13 <= banks_0_mem_symbol13[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_14 <= banks_0_mem_symbol14[banks_0_sramAddr];
      _zz_banks_0_memsymbol_read_15 <= banks_0_mem_symbol15[banks_0_sramAddr];
    end
  end

  always @(posedge clk) begin
    if(banks_0_sramWrMask[0] && _zz_2) begin
      banks_0_mem_symbol0[banks_0_sramAddr] <= banks_0_sramWrData[7 : 0];
    end
    if(banks_0_sramWrMask[1] && _zz_2) begin
      banks_0_mem_symbol1[banks_0_sramAddr] <= banks_0_sramWrData[15 : 8];
    end
    if(banks_0_sramWrMask[2] && _zz_2) begin
      banks_0_mem_symbol2[banks_0_sramAddr] <= banks_0_sramWrData[23 : 16];
    end
    if(banks_0_sramWrMask[3] && _zz_2) begin
      banks_0_mem_symbol3[banks_0_sramAddr] <= banks_0_sramWrData[31 : 24];
    end
    if(banks_0_sramWrMask[4] && _zz_2) begin
      banks_0_mem_symbol4[banks_0_sramAddr] <= banks_0_sramWrData[39 : 32];
    end
    if(banks_0_sramWrMask[5] && _zz_2) begin
      banks_0_mem_symbol5[banks_0_sramAddr] <= banks_0_sramWrData[47 : 40];
    end
    if(banks_0_sramWrMask[6] && _zz_2) begin
      banks_0_mem_symbol6[banks_0_sramAddr] <= banks_0_sramWrData[55 : 48];
    end
    if(banks_0_sramWrMask[7] && _zz_2) begin
      banks_0_mem_symbol7[banks_0_sramAddr] <= banks_0_sramWrData[63 : 56];
    end
    if(banks_0_sramWrMask[8] && _zz_2) begin
      banks_0_mem_symbol8[banks_0_sramAddr] <= banks_0_sramWrData[71 : 64];
    end
    if(banks_0_sramWrMask[9] && _zz_2) begin
      banks_0_mem_symbol9[banks_0_sramAddr] <= banks_0_sramWrData[79 : 72];
    end
    if(banks_0_sramWrMask[10] && _zz_2) begin
      banks_0_mem_symbol10[banks_0_sramAddr] <= banks_0_sramWrData[87 : 80];
    end
    if(banks_0_sramWrMask[11] && _zz_2) begin
      banks_0_mem_symbol11[banks_0_sramAddr] <= banks_0_sramWrData[95 : 88];
    end
    if(banks_0_sramWrMask[12] && _zz_2) begin
      banks_0_mem_symbol12[banks_0_sramAddr] <= banks_0_sramWrData[103 : 96];
    end
    if(banks_0_sramWrMask[13] && _zz_2) begin
      banks_0_mem_symbol13[banks_0_sramAddr] <= banks_0_sramWrData[111 : 104];
    end
    if(banks_0_sramWrMask[14] && _zz_2) begin
      banks_0_mem_symbol14[banks_0_sramAddr] <= banks_0_sramWrData[119 : 112];
    end
    if(banks_0_sramWrMask[15] && _zz_2) begin
      banks_0_mem_symbol15[banks_0_sramAddr] <= banks_0_sramWrData[127 : 120];
    end
  end

  always @(posedge clk) begin
    if(_zz_1) begin
      banks_0_mem_symbol0[banks_0_sramAddr] <= banks_0_sramWrData[7 : 0];
    end
    if(_zz_1) begin
      banks_0_mem_symbol1[banks_0_sramAddr] <= banks_0_sramWrData[15 : 8];
    end
    if(_zz_1) begin
      banks_0_mem_symbol2[banks_0_sramAddr] <= banks_0_sramWrData[23 : 16];
    end
    if(_zz_1) begin
      banks_0_mem_symbol3[banks_0_sramAddr] <= banks_0_sramWrData[31 : 24];
    end
    if(_zz_1) begin
      banks_0_mem_symbol4[banks_0_sramAddr] <= banks_0_sramWrData[39 : 32];
    end
    if(_zz_1) begin
      banks_0_mem_symbol5[banks_0_sramAddr] <= banks_0_sramWrData[47 : 40];
    end
    if(_zz_1) begin
      banks_0_mem_symbol6[banks_0_sramAddr] <= banks_0_sramWrData[55 : 48];
    end
    if(_zz_1) begin
      banks_0_mem_symbol7[banks_0_sramAddr] <= banks_0_sramWrData[63 : 56];
    end
    if(_zz_1) begin
      banks_0_mem_symbol8[banks_0_sramAddr] <= banks_0_sramWrData[71 : 64];
    end
    if(_zz_1) begin
      banks_0_mem_symbol9[banks_0_sramAddr] <= banks_0_sramWrData[79 : 72];
    end
    if(_zz_1) begin
      banks_0_mem_symbol10[banks_0_sramAddr] <= banks_0_sramWrData[87 : 80];
    end
    if(_zz_1) begin
      banks_0_mem_symbol11[banks_0_sramAddr] <= banks_0_sramWrData[95 : 88];
    end
    if(_zz_1) begin
      banks_0_mem_symbol12[banks_0_sramAddr] <= banks_0_sramWrData[103 : 96];
    end
    if(_zz_1) begin
      banks_0_mem_symbol13[banks_0_sramAddr] <= banks_0_sramWrData[111 : 104];
    end
    if(_zz_1) begin
      banks_0_mem_symbol14[banks_0_sramAddr] <= banks_0_sramWrData[119 : 112];
    end
    if(_zz_1) begin
      banks_0_mem_symbol15[banks_0_sramAddr] <= banks_0_sramWrData[127 : 120];
    end
  end

  always @(*) begin
    _zz_1 = 1'b0;
    if(banks_0_sramWrEn) begin
      if(!banks_0_sramUseMask) begin
        _zz_1 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_2 = 1'b0;
    if(banks_0_sramWrEn) begin
      if(banks_0_sramUseMask) begin
        _zz_2 = 1'b1;
      end
    end
  end

  assign banks_0_forceRvGrant = (8'hc8 <= banks_0_rvStarveCtr);
  assign banks_0_dmaGrant = (io_dmaReq && (! banks_0_forceRvGrant));
  assign banks_0_plluGrant = ((io_plluReq && (! io_dmaReq)) && (! banks_0_forceRvGrant));
  assign banks_0_rvGrant = (io_rvReq && (((! io_dmaReq) && (! io_plluReq)) || banks_0_forceRvGrant));
  assign when_L2Sram_l106 = (io_rvReq && (! banks_0_rvGrant));
  always @(*) begin
    banks_0_sramAddr = 14'h0;
    if(banks_0_dmaGrant) begin
      banks_0_sramAddr = io_dmaAddr[17 : 4];
    end else begin
      if(banks_0_plluGrant) begin
        banks_0_sramAddr = io_plluAddr[17 : 4];
      end else begin
        if(banks_0_rvGrant) begin
          banks_0_sramAddr = io_rvAddr[17 : 4];
        end
      end
    end
  end

  always @(*) begin
    banks_0_sramWrEn = 1'b0;
    if(banks_0_dmaGrant) begin
      if(io_dmaWr) begin
        banks_0_sramWrEn = 1'b1;
      end
    end else begin
      if(banks_0_plluGrant) begin
        if(io_plluWr) begin
          banks_0_sramWrEn = 1'b1;
        end
      end else begin
        if(banks_0_rvGrant) begin
          if(io_rvWr) begin
            banks_0_sramWrEn = 1'b1;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_0_sramWrData = 128'h0;
    if(banks_0_dmaGrant) begin
      if(io_dmaWr) begin
        banks_0_sramWrData = io_dmaWrData;
      end
    end else begin
      if(banks_0_plluGrant) begin
        if(io_plluWr) begin
          banks_0_sramWrData = io_plluWrData;
        end
      end else begin
        if(banks_0_rvGrant) begin
          if(io_rvWr) begin
            banks_0_sramWrData = io_rvWrData;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_0_sramWrMask = 16'hffff;
    if(!banks_0_dmaGrant) begin
      if(!banks_0_plluGrant) begin
        if(banks_0_rvGrant) begin
          if(io_rvWr) begin
            banks_0_sramWrMask = io_rvWrMask;
          end
        end
      end
    end
  end

  always @(*) begin
    banks_0_sramUseMask = 1'b0;
    if(!banks_0_dmaGrant) begin
      if(!banks_0_plluGrant) begin
        if(banks_0_rvGrant) begin
          if(io_rvWr) begin
            banks_0_sramUseMask = 1'b1;
          end
        end
      end
    end
  end

  assign banks_0_rdData = banks_0_mem_spinal_port0;
  assign io_dmaGrant = banks_0_dmaGrant;
  assign io_plluGrant = banks_0_plluGrant;
  assign io_rvGrant = banks_0_rvGrant;
  assign io_dmaRdData = banks_0_rdData;
  assign io_plluRdData = banks_0_rdData;
  assign io_rvRdData = banks_0_rdData;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      banks_0_rvStarveCtr <= 8'h0;
    end else begin
      if(when_L2Sram_l106) begin
        banks_0_rvStarveCtr <= (banks_0_rvStarveCtr + 8'h01);
      end else begin
        banks_0_rvStarveCtr <= 8'h0;
      end
    end
  end


endmodule
