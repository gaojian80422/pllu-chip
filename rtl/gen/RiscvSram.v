// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : RiscvSram
// Git hash  : 6e7d3dc7e6cdba9f8c7f1411bcbf65ca12d7394d

`timescale 1ns/1ps

module RiscvSram (
  input  wire          io_axi_aw_valid,
  output wire          io_axi_aw_ready,
  input  wire [16:0]   io_axi_aw_payload_addr,
  input  wire [2:0]    io_axi_aw_payload_prot,
  input  wire          io_axi_w_valid,
  output wire          io_axi_w_ready,
  input  wire [31:0]   io_axi_w_payload_data,
  input  wire [3:0]    io_axi_w_payload_strb,
  output wire          io_axi_b_valid,
  input  wire          io_axi_b_ready,
  output wire [1:0]    io_axi_b_payload_resp,
  input  wire          io_axi_ar_valid,
  output wire          io_axi_ar_ready,
  input  wire [16:0]   io_axi_ar_payload_addr,
  input  wire [2:0]    io_axi_ar_payload_prot,
  output wire          io_axi_r_valid,
  input  wire          io_axi_r_ready,
  output wire [31:0]   io_axi_r_payload_data,
  output wire [1:0]    io_axi_r_payload_resp,
  input  wire          clk,
  input  wire          reset
);

  wire       [7:0]    mem0_spinal_port1;
  wire       [7:0]    mem1_spinal_port1;
  wire       [7:0]    mem2_spinal_port1;
  wire       [7:0]    mem3_spinal_port1;
  wire       [7:0]    _zz_mem0_port;
  wire       [7:0]    _zz_mem1_port;
  wire       [7:0]    _zz_mem2_port;
  wire       [7:0]    _zz_mem3_port;
  reg                 _zz_1;
  reg                 _zz_2;
  reg                 _zz_3;
  reg                 _zz_4;
  reg                 wIdle;
  reg        [16:0]   awAddrReg;
  reg        [31:0]   wDataReg;
  reg        [3:0]    wStrbReg;
  reg                 awGot;
  reg                 wGot;
  wire                awAvail;
  wire                wAvail;
  wire                doWrite;
  wire       [16:0]   wAddr;
  wire       [31:0]   wData;
  wire       [3:0]    wStrb;
  wire       [14:0]   wWordAddr;
  wire                when_RiscvSram_l74;
  wire                when_RiscvSram_l75;
  wire                when_RiscvSram_l76;
  wire                when_RiscvSram_l77;
  wire                when_RiscvSram_l87;
  reg                 rIdle;
  reg        [16:0]   arAddrReg;
  wire                when_RiscvSram_l99;
  wire       [14:0]   rWordAddr;
  wire                when_RiscvSram_l111;
  (* ram_style = "distributed" *) reg [7:0] mem0 [0:24575];
  (* ram_style = "distributed" *) reg [7:0] mem1 [0:24575];
  (* ram_style = "distributed" *) reg [7:0] mem2 [0:24575];
  (* ram_style = "distributed" *) reg [7:0] mem3 [0:24575];

  assign _zz_mem0_port = wData[7 : 0];
  assign _zz_mem1_port = wData[15 : 8];
  assign _zz_mem2_port = wData[23 : 16];
  assign _zz_mem3_port = wData[31 : 24];
  always @(posedge clk) begin
    if(_zz_4) begin
      mem0[wWordAddr] <= _zz_mem0_port;
    end
  end

  assign mem0_spinal_port1 = mem0[rWordAddr];
  always @(posedge clk) begin
    if(_zz_3) begin
      mem1[wWordAddr] <= _zz_mem1_port;
    end
  end

  assign mem1_spinal_port1 = mem1[rWordAddr];
  always @(posedge clk) begin
    if(_zz_2) begin
      mem2[wWordAddr] <= _zz_mem2_port;
    end
  end

  assign mem2_spinal_port1 = mem2[rWordAddr];
  always @(posedge clk) begin
    if(_zz_1) begin
      mem3[wWordAddr] <= _zz_mem3_port;
    end
  end

  assign mem3_spinal_port1 = mem3[rWordAddr];
  always @(*) begin
    _zz_1 = 1'b0;
    if(doWrite) begin
      if(when_RiscvSram_l77) begin
        _zz_1 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_2 = 1'b0;
    if(doWrite) begin
      if(when_RiscvSram_l76) begin
        _zz_2 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_3 = 1'b0;
    if(doWrite) begin
      if(when_RiscvSram_l75) begin
        _zz_3 = 1'b1;
      end
    end
  end

  always @(*) begin
    _zz_4 = 1'b0;
    if(doWrite) begin
      if(when_RiscvSram_l74) begin
        _zz_4 = 1'b1;
      end
    end
  end

  assign io_axi_aw_ready = wIdle;
  assign io_axi_w_ready = wIdle;
  assign awAvail = (awGot || (wIdle && io_axi_aw_valid));
  assign wAvail = (wGot || (wIdle && io_axi_w_valid));
  assign doWrite = ((wIdle && awAvail) && wAvail);
  assign wAddr = (awGot ? awAddrReg : io_axi_aw_payload_addr);
  assign wData = (wGot ? wDataReg : io_axi_w_payload_data);
  assign wStrb = (wGot ? wStrbReg : io_axi_w_payload_strb);
  assign wWordAddr = wAddr[16 : 2];
  assign when_RiscvSram_l74 = wStrb[0];
  assign when_RiscvSram_l75 = wStrb[1];
  assign when_RiscvSram_l76 = wStrb[2];
  assign when_RiscvSram_l77 = wStrb[3];
  assign io_axi_b_valid = (! wIdle);
  assign io_axi_b_payload_resp = 2'b00;
  assign when_RiscvSram_l87 = ((! wIdle) && io_axi_b_ready);
  assign io_axi_ar_ready = rIdle;
  assign when_RiscvSram_l99 = (rIdle && io_axi_ar_valid);
  assign rWordAddr = arAddrReg[16 : 2];
  assign io_axi_r_valid = (! rIdle);
  assign io_axi_r_payload_data = {{{mem3_spinal_port1,mem2_spinal_port1},mem1_spinal_port1},mem0_spinal_port1};
  assign io_axi_r_payload_resp = 2'b00;
  assign when_RiscvSram_l111 = ((! rIdle) && io_axi_r_ready);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      wIdle <= 1'b1;
      awAddrReg <= 17'h0;
      wDataReg <= 32'h0;
      wStrbReg <= 4'b0000;
      awGot <= 1'b0;
      wGot <= 1'b0;
      rIdle <= 1'b1;
      arAddrReg <= 17'h0;
    end else begin
      if(wIdle) begin
        if(io_axi_aw_valid) begin
          awAddrReg <= io_axi_aw_payload_addr;
          awGot <= 1'b1;
        end
        if(io_axi_w_valid) begin
          wDataReg <= io_axi_w_payload_data;
          wStrbReg <= io_axi_w_payload_strb;
          wGot <= 1'b1;
        end
      end
      if(doWrite) begin
        wIdle <= 1'b0;
        awGot <= 1'b0;
        wGot <= 1'b0;
      end
      if(when_RiscvSram_l87) begin
        wIdle <= 1'b1;
      end
      if(when_RiscvSram_l99) begin
        arAddrReg <= io_axi_ar_payload_addr;
        rIdle <= 1'b0;
      end
      if(when_RiscvSram_l111) begin
        rIdle <= 1'b1;
      end
    end
  end


endmodule
