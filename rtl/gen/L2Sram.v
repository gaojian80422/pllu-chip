// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : L2Sram
// Git hash  : e39b597c0ad3a20f16a3f5b006e21d7726151e71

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
  wire                plluGrantSig;
  wire                rvGrantSig;
  reg        [13:0]   sramAddr;
  reg                 sramWrEn;
  reg        [127:0]  sramWrData;
  wire       [127:0]  sramRdData;
  reg [127:0] mem [0:16383];

  assign _zz_sramAddr = io_dmaAddr[22 : 4];
  assign _zz_sramAddr_1 = io_plluAddr[22 : 4];
  assign _zz_sramAddr_2 = io_rvAddr[22 : 4];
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
    _zz_1 = 1'b0;
    if(sramWrEn) begin
      _zz_1 = 1'b1;
    end
  end

  assign plluGrantSig = (io_plluReq && (! io_dmaReq));
  assign rvGrantSig = ((io_rvReq && (! io_dmaReq)) && (! io_plluReq));
  assign io_dmaGrant = io_dmaReq;
  assign io_plluGrant = plluGrantSig;
  assign io_rvGrant = rvGrantSig;
  always @(*) begin
    sramAddr = 14'h0;
    if(io_dmaReq) begin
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
    if(io_dmaReq) begin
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
    if(io_dmaReq) begin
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

  assign sramRdData = mem_spinal_port0;
  assign io_dmaRdData = sramRdData;
  assign io_plluRdData = sramRdData;
  assign io_rvRdData = sramRdData;

endmodule
