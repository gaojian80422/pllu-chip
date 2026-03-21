// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : PlluDebugBridgeSim
// Git hash  : 81131dee9f0310581e40cfc168c81758ea7038ee

`timescale 1ns/1ps

module PlluDebugBridgeSim (
  input  wire          io_axi_aw_valid,
  output wire          io_axi_aw_ready,
  input  wire [9:0]    io_axi_aw_payload_addr,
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
  input  wire [9:0]    io_axi_ar_payload_addr,
  input  wire [2:0]    io_axi_ar_payload_prot,
  output wire          io_axi_r_valid,
  input  wire          io_axi_r_ready,
  output wire [31:0]   io_axi_r_payload_data,
  output wire [1:0]    io_axi_r_payload_resp,
  output reg  [9:0]    io_debugAddr,
  output reg  [31:0]   io_debugWrData,
  output wire          io_debugWrEn,
  input  wire [31:0]   io_debugRdData,
  input  wire          clk,
  input  wire          reset
);

  reg                 bPending;
  reg        [9:0]    wrAddrReg;
  reg        [31:0]   wrDataReg;
  reg                 doWrite;
  wire                when_PlluDebugBridge_l46;
  wire                when_PlluDebugBridge_l52;
  reg                 rPending;
  reg                 rValid;
  reg        [9:0]    rdAddrReg;
  reg        [31:0]   rData;
  wire                when_PlluDebugBridge_l74;
  wire                when_PlluDebugBridge_l85;

  assign io_axi_aw_ready = (io_axi_w_valid && (! bPending));
  assign io_axi_w_ready = (io_axi_aw_valid && (! bPending));
  assign io_axi_b_valid = bPending;
  assign io_axi_b_payload_resp = 2'b00;
  assign when_PlluDebugBridge_l46 = ((io_axi_aw_valid && io_axi_w_valid) && (! bPending));
  assign when_PlluDebugBridge_l52 = (io_axi_b_valid && io_axi_b_ready);
  assign io_axi_ar_ready = ((! rPending) && (! rValid));
  assign io_axi_r_valid = rValid;
  assign io_axi_r_payload_data = rData;
  assign io_axi_r_payload_resp = 2'b00;
  assign when_PlluDebugBridge_l74 = ((io_axi_ar_valid && (! rPending)) && (! rValid));
  assign when_PlluDebugBridge_l85 = (io_axi_r_valid && io_axi_r_ready);
  assign io_debugWrEn = doWrite;
  always @(*) begin
    if(doWrite) begin
      io_debugAddr = wrAddrReg;
    end else begin
      if(rPending) begin
        io_debugAddr = rdAddrReg;
      end else begin
        io_debugAddr = 10'h0;
      end
    end
  end

  always @(*) begin
    if(doWrite) begin
      io_debugWrData = wrDataReg;
    end else begin
      if(rPending) begin
        io_debugWrData = 32'h0;
      end else begin
        io_debugWrData = 32'h0;
      end
    end
  end

  always @(posedge clk or posedge reset) begin
    if(reset) begin
      bPending <= 1'b0;
      wrAddrReg <= 10'h0;
      wrDataReg <= 32'h0;
      doWrite <= 1'b0;
      rPending <= 1'b0;
      rValid <= 1'b0;
      rdAddrReg <= 10'h0;
      rData <= 32'h0;
    end else begin
      doWrite <= 1'b0;
      if(when_PlluDebugBridge_l46) begin
        wrAddrReg <= io_axi_aw_payload_addr;
        wrDataReg <= io_axi_w_payload_data;
        doWrite <= 1'b1;
        bPending <= 1'b1;
      end
      if(when_PlluDebugBridge_l52) begin
        bPending <= 1'b0;
      end
      if(when_PlluDebugBridge_l74) begin
        rdAddrReg <= io_axi_ar_payload_addr;
        rPending <= 1'b1;
      end
      if(rPending) begin
        rData <= io_debugRdData;
        rPending <= 1'b0;
        rValid <= 1'b1;
      end
      if(when_PlluDebugBridge_l85) begin
        rValid <= 1'b0;
      end
    end
  end


endmodule
