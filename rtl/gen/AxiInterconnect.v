// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : AxiInterconnect
// Git hash  : bc06c93ee38ae4881e0a7e9531f130f90a73fef4

`timescale 1ns/1ps

module AxiInterconnect (
  input  wire          io_mst_aw_valid,
  output wire          io_mst_aw_ready,
  input  wire [31:0]   io_mst_aw_payload_addr,
  input  wire [2:0]    io_mst_aw_payload_prot,
  input  wire          io_mst_w_valid,
  output wire          io_mst_w_ready,
  input  wire [31:0]   io_mst_w_payload_data,
  input  wire [3:0]    io_mst_w_payload_strb,
  output wire          io_mst_b_valid,
  input  wire          io_mst_b_ready,
  output wire [1:0]    io_mst_b_payload_resp,
  input  wire          io_mst_ar_valid,
  output wire          io_mst_ar_ready,
  input  wire [31:0]   io_mst_ar_payload_addr,
  input  wire [2:0]    io_mst_ar_payload_prot,
  output wire          io_mst_r_valid,
  input  wire          io_mst_r_ready,
  output wire [31:0]   io_mst_r_payload_data,
  output wire [1:0]    io_mst_r_payload_resp,
  output wire          io_slv0_aw_valid,
  input  wire          io_slv0_aw_ready,
  output wire [31:0]   io_slv0_aw_payload_addr,
  output wire [2:0]    io_slv0_aw_payload_prot,
  output wire          io_slv0_w_valid,
  input  wire          io_slv0_w_ready,
  output wire [31:0]   io_slv0_w_payload_data,
  output wire [3:0]    io_slv0_w_payload_strb,
  input  wire          io_slv0_b_valid,
  output wire          io_slv0_b_ready,
  input  wire [1:0]    io_slv0_b_payload_resp,
  output wire          io_slv0_ar_valid,
  input  wire          io_slv0_ar_ready,
  output wire [31:0]   io_slv0_ar_payload_addr,
  output wire [2:0]    io_slv0_ar_payload_prot,
  input  wire          io_slv0_r_valid,
  output wire          io_slv0_r_ready,
  input  wire [31:0]   io_slv0_r_payload_data,
  input  wire [1:0]    io_slv0_r_payload_resp,
  output wire          io_slv1_aw_valid,
  input  wire          io_slv1_aw_ready,
  output wire [31:0]   io_slv1_aw_payload_addr,
  output wire [2:0]    io_slv1_aw_payload_prot,
  output wire          io_slv1_w_valid,
  input  wire          io_slv1_w_ready,
  output wire [31:0]   io_slv1_w_payload_data,
  output wire [3:0]    io_slv1_w_payload_strb,
  input  wire          io_slv1_b_valid,
  output wire          io_slv1_b_ready,
  input  wire [1:0]    io_slv1_b_payload_resp,
  output wire          io_slv1_ar_valid,
  input  wire          io_slv1_ar_ready,
  output wire [31:0]   io_slv1_ar_payload_addr,
  output wire [2:0]    io_slv1_ar_payload_prot,
  input  wire          io_slv1_r_valid,
  output wire          io_slv1_r_ready,
  input  wire [31:0]   io_slv1_r_payload_data,
  input  wire [1:0]    io_slv1_r_payload_resp,
  output wire          io_slv2_aw_valid,
  input  wire          io_slv2_aw_ready,
  output wire [31:0]   io_slv2_aw_payload_addr,
  output wire [2:0]    io_slv2_aw_payload_prot,
  output wire          io_slv2_w_valid,
  input  wire          io_slv2_w_ready,
  output wire [31:0]   io_slv2_w_payload_data,
  output wire [3:0]    io_slv2_w_payload_strb,
  input  wire          io_slv2_b_valid,
  output wire          io_slv2_b_ready,
  input  wire [1:0]    io_slv2_b_payload_resp,
  output wire          io_slv2_ar_valid,
  input  wire          io_slv2_ar_ready,
  output wire [31:0]   io_slv2_ar_payload_addr,
  output wire [2:0]    io_slv2_ar_payload_prot,
  input  wire          io_slv2_r_valid,
  output wire          io_slv2_r_ready,
  input  wire [31:0]   io_slv2_r_payload_data,
  input  wire [1:0]    io_slv2_r_payload_resp,
  output wire          io_slv3_aw_valid,
  input  wire          io_slv3_aw_ready,
  output wire [31:0]   io_slv3_aw_payload_addr,
  output wire [2:0]    io_slv3_aw_payload_prot,
  output wire          io_slv3_w_valid,
  input  wire          io_slv3_w_ready,
  output wire [31:0]   io_slv3_w_payload_data,
  output wire [3:0]    io_slv3_w_payload_strb,
  input  wire          io_slv3_b_valid,
  output wire          io_slv3_b_ready,
  input  wire [1:0]    io_slv3_b_payload_resp,
  output wire          io_slv3_ar_valid,
  input  wire          io_slv3_ar_ready,
  output wire [31:0]   io_slv3_ar_payload_addr,
  output wire [2:0]    io_slv3_ar_payload_prot,
  input  wire          io_slv3_r_valid,
  output wire          io_slv3_r_ready,
  input  wire [31:0]   io_slv3_r_payload_data,
  input  wire [1:0]    io_slv3_r_payload_resp,
  input  wire          clk,
  input  wire          reset
);

  reg                 wIdle;
  reg                 wWaitB;
  reg        [2:0]    wSelReg;
  reg                 wDecerr;
  reg        [31:0]   awAddrReg;
  reg        [31:0]   wDataReg;
  reg        [3:0]    wStrbReg;
  reg                 awGot;
  reg                 wGot;
  wire                awAvail;
  wire                wAvail;
  wire                doWrite;
  wire       [31:0]   wEffAddr;
  wire       [31:0]   wEffData;
  wire       [3:0]    wEffStrb;
  reg        [2:0]    wSel;
  wire                when_AxiInterconnect_l81;
  wire                when_AxiInterconnect_l83;
  wire                when_AxiInterconnect_l85;
  wire                when_AxiInterconnect_l87;
  reg                 slBValid;
  reg        [1:0]    slBResp;
  wire                when_AxiInterconnect_l174;
  wire                when_AxiInterconnect_l174_1;
  wire                when_AxiInterconnect_l174_2;
  wire                when_AxiInterconnect_l174_3;
  wire                when_AxiInterconnect_l184;
  reg                 rIdle;
  reg        [2:0]    rSelReg;
  reg                 rDecerr;
  reg        [31:0]   arAddrReg;
  reg                 arSent;
  wire                when_AxiInterconnect_l204;
  reg        [2:0]    _zz_rSelReg;
  wire                when_AxiInterconnect_l81_1;
  wire                when_AxiInterconnect_l83_1;
  wire                when_AxiInterconnect_l85_1;
  wire                when_AxiInterconnect_l87_1;
  wire                arIncoming;
  reg        [2:0]    arSelNow;
  wire                when_AxiInterconnect_l81_2;
  wire                when_AxiInterconnect_l83_2;
  wire                when_AxiInterconnect_l85_2;
  wire                when_AxiInterconnect_l87_2;
  reg                 slRValid;
  reg        [31:0]   slRData;
  reg        [1:0]    slRResp;
  wire                when_AxiInterconnect_l234;
  wire                when_AxiInterconnect_l234_1;
  wire                when_AxiInterconnect_l234_2;
  wire                when_AxiInterconnect_l234_3;
  wire                when_AxiInterconnect_l246;

  assign io_mst_aw_ready = wIdle;
  assign io_mst_w_ready = wIdle;
  assign awAvail = (awGot || (wIdle && io_mst_aw_valid));
  assign wAvail = (wGot || (wIdle && io_mst_w_valid));
  assign doWrite = ((wIdle && awAvail) && wAvail);
  assign wEffAddr = (awGot ? awAddrReg : io_mst_aw_payload_addr);
  assign wEffData = (wGot ? wDataReg : io_mst_w_payload_data);
  assign wEffStrb = (wGot ? wStrbReg : io_mst_w_payload_strb);
  assign when_AxiInterconnect_l81 = (wEffAddr <= 32'h00017fff);
  always @(*) begin
    if(when_AxiInterconnect_l81) begin
      wSel = 3'b000;
    end else begin
      if(when_AxiInterconnect_l83) begin
        wSel = 3'b001;
      end else begin
        if(when_AxiInterconnect_l85) begin
          wSel = 3'b010;
        end else begin
          if(when_AxiInterconnect_l87) begin
            wSel = 3'b011;
          end else begin
            wSel = 3'b100;
          end
        end
      end
    end
  end

  assign when_AxiInterconnect_l83 = ((32'h20000000 <= wEffAddr) && (wEffAddr <= 32'h207fffff));
  assign when_AxiInterconnect_l85 = ((32'h40000000 <= wEffAddr) && (wEffAddr <= 32'h7fffffff));
  assign when_AxiInterconnect_l87 = ((32'h80000000 <= wEffAddr) && (wEffAddr <= 32'h8fffffff));
  assign io_slv0_aw_valid = (doWrite && (wSel == 3'b000));
  assign io_slv0_aw_payload_addr = wEffAddr;
  assign io_slv0_aw_payload_prot = 3'b000;
  assign io_slv0_w_valid = (doWrite && (wSel == 3'b000));
  assign io_slv0_w_payload_data = wEffData;
  assign io_slv0_w_payload_strb = wEffStrb;
  assign io_slv0_b_ready = (wWaitB && (wSelReg == 3'b000));
  assign io_slv1_aw_valid = (doWrite && (wSel == 3'b001));
  assign io_slv1_aw_payload_addr = wEffAddr;
  assign io_slv1_aw_payload_prot = 3'b000;
  assign io_slv1_w_valid = (doWrite && (wSel == 3'b001));
  assign io_slv1_w_payload_data = wEffData;
  assign io_slv1_w_payload_strb = wEffStrb;
  assign io_slv1_b_ready = (wWaitB && (wSelReg == 3'b001));
  assign io_slv2_aw_valid = (doWrite && (wSel == 3'b010));
  assign io_slv2_aw_payload_addr = wEffAddr;
  assign io_slv2_aw_payload_prot = 3'b000;
  assign io_slv2_w_valid = (doWrite && (wSel == 3'b010));
  assign io_slv2_w_payload_data = wEffData;
  assign io_slv2_w_payload_strb = wEffStrb;
  assign io_slv2_b_ready = (wWaitB && (wSelReg == 3'b010));
  assign io_slv3_aw_valid = (doWrite && (wSel == 3'b011));
  assign io_slv3_aw_payload_addr = wEffAddr;
  assign io_slv3_aw_payload_prot = 3'b000;
  assign io_slv3_w_valid = (doWrite && (wSel == 3'b011));
  assign io_slv3_w_payload_data = wEffData;
  assign io_slv3_w_payload_strb = wEffStrb;
  assign io_slv3_b_ready = (wWaitB && (wSelReg == 3'b011));
  always @(*) begin
    slBValid = 1'b0;
    if(when_AxiInterconnect_l174) begin
      slBValid = io_slv0_b_valid;
    end
    if(when_AxiInterconnect_l174_1) begin
      slBValid = io_slv1_b_valid;
    end
    if(when_AxiInterconnect_l174_2) begin
      slBValid = io_slv2_b_valid;
    end
    if(when_AxiInterconnect_l174_3) begin
      slBValid = io_slv3_b_valid;
    end
  end

  always @(*) begin
    slBResp = 2'b00;
    if(when_AxiInterconnect_l174) begin
      slBResp = io_slv0_b_payload_resp;
    end
    if(when_AxiInterconnect_l174_1) begin
      slBResp = io_slv1_b_payload_resp;
    end
    if(when_AxiInterconnect_l174_2) begin
      slBResp = io_slv2_b_payload_resp;
    end
    if(when_AxiInterconnect_l174_3) begin
      slBResp = io_slv3_b_payload_resp;
    end
  end

  assign when_AxiInterconnect_l174 = (wSelReg == 3'b000);
  assign when_AxiInterconnect_l174_1 = (wSelReg == 3'b001);
  assign when_AxiInterconnect_l174_2 = (wSelReg == 3'b010);
  assign when_AxiInterconnect_l174_3 = (wSelReg == 3'b011);
  assign io_mst_b_valid = (wWaitB && (wDecerr || slBValid));
  assign io_mst_b_payload_resp = (wDecerr ? 2'b11 : slBResp);
  assign when_AxiInterconnect_l184 = ((wWaitB && io_mst_b_ready) && (wDecerr || slBValid));
  assign io_mst_ar_ready = (rIdle && (! arSent));
  assign when_AxiInterconnect_l204 = ((rIdle && (! arSent)) && io_mst_ar_valid);
  assign when_AxiInterconnect_l81_1 = (io_mst_ar_payload_addr <= 32'h00017fff);
  always @(*) begin
    if(when_AxiInterconnect_l81_1) begin
      _zz_rSelReg = 3'b000;
    end else begin
      if(when_AxiInterconnect_l83_1) begin
        _zz_rSelReg = 3'b001;
      end else begin
        if(when_AxiInterconnect_l85_1) begin
          _zz_rSelReg = 3'b010;
        end else begin
          if(when_AxiInterconnect_l87_1) begin
            _zz_rSelReg = 3'b011;
          end else begin
            _zz_rSelReg = 3'b100;
          end
        end
      end
    end
  end

  assign when_AxiInterconnect_l83_1 = ((32'h20000000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h207fffff));
  assign when_AxiInterconnect_l85_1 = ((32'h40000000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h7fffffff));
  assign when_AxiInterconnect_l87_1 = ((32'h80000000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h8fffffff));
  assign arIncoming = ((rIdle && (! arSent)) && io_mst_ar_valid);
  assign when_AxiInterconnect_l81_2 = (io_mst_ar_payload_addr <= 32'h00017fff);
  always @(*) begin
    if(when_AxiInterconnect_l81_2) begin
      arSelNow = 3'b000;
    end else begin
      if(when_AxiInterconnect_l83_2) begin
        arSelNow = 3'b001;
      end else begin
        if(when_AxiInterconnect_l85_2) begin
          arSelNow = 3'b010;
        end else begin
          if(when_AxiInterconnect_l87_2) begin
            arSelNow = 3'b011;
          end else begin
            arSelNow = 3'b100;
          end
        end
      end
    end
  end

  assign when_AxiInterconnect_l83_2 = ((32'h20000000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h207fffff));
  assign when_AxiInterconnect_l85_2 = ((32'h40000000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h7fffffff));
  assign when_AxiInterconnect_l87_2 = ((32'h80000000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h8fffffff));
  assign io_slv0_ar_valid = (arIncoming && (arSelNow == 3'b000));
  assign io_slv0_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv0_ar_payload_prot = 3'b000;
  assign io_slv0_r_ready = (((! rIdle) && (rSelReg == 3'b000)) && io_mst_r_ready);
  assign io_slv1_ar_valid = (arIncoming && (arSelNow == 3'b001));
  assign io_slv1_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv1_ar_payload_prot = 3'b000;
  assign io_slv1_r_ready = (((! rIdle) && (rSelReg == 3'b001)) && io_mst_r_ready);
  assign io_slv2_ar_valid = (arIncoming && (arSelNow == 3'b010));
  assign io_slv2_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv2_ar_payload_prot = 3'b000;
  assign io_slv2_r_ready = (((! rIdle) && (rSelReg == 3'b010)) && io_mst_r_ready);
  assign io_slv3_ar_valid = (arIncoming && (arSelNow == 3'b011));
  assign io_slv3_ar_payload_addr = io_mst_ar_payload_addr;
  assign io_slv3_ar_payload_prot = 3'b000;
  assign io_slv3_r_ready = (((! rIdle) && (rSelReg == 3'b011)) && io_mst_r_ready);
  always @(*) begin
    slRValid = 1'b0;
    if(when_AxiInterconnect_l234) begin
      slRValid = io_slv0_r_valid;
    end
    if(when_AxiInterconnect_l234_1) begin
      slRValid = io_slv1_r_valid;
    end
    if(when_AxiInterconnect_l234_2) begin
      slRValid = io_slv2_r_valid;
    end
    if(when_AxiInterconnect_l234_3) begin
      slRValid = io_slv3_r_valid;
    end
  end

  always @(*) begin
    slRData = 32'h0;
    if(when_AxiInterconnect_l234) begin
      slRData = io_slv0_r_payload_data;
    end
    if(when_AxiInterconnect_l234_1) begin
      slRData = io_slv1_r_payload_data;
    end
    if(when_AxiInterconnect_l234_2) begin
      slRData = io_slv2_r_payload_data;
    end
    if(when_AxiInterconnect_l234_3) begin
      slRData = io_slv3_r_payload_data;
    end
  end

  always @(*) begin
    slRResp = 2'b00;
    if(when_AxiInterconnect_l234) begin
      slRResp = io_slv0_r_payload_resp;
    end
    if(when_AxiInterconnect_l234_1) begin
      slRResp = io_slv1_r_payload_resp;
    end
    if(when_AxiInterconnect_l234_2) begin
      slRResp = io_slv2_r_payload_resp;
    end
    if(when_AxiInterconnect_l234_3) begin
      slRResp = io_slv3_r_payload_resp;
    end
  end

  assign when_AxiInterconnect_l234 = (rSelReg == 3'b000);
  assign when_AxiInterconnect_l234_1 = (rSelReg == 3'b001);
  assign when_AxiInterconnect_l234_2 = (rSelReg == 3'b010);
  assign when_AxiInterconnect_l234_3 = (rSelReg == 3'b011);
  assign io_mst_r_valid = ((! rIdle) && (rDecerr || slRValid));
  assign io_mst_r_payload_data = (rDecerr ? 32'h0 : slRData);
  assign io_mst_r_payload_resp = (rDecerr ? 2'b11 : slRResp);
  assign when_AxiInterconnect_l246 = (((! rIdle) && io_mst_r_ready) && (rDecerr || slRValid));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      wIdle <= 1'b1;
      wWaitB <= 1'b0;
      wSelReg <= 3'b000;
      wDecerr <= 1'b0;
      awAddrReg <= 32'h0;
      wDataReg <= 32'h0;
      wStrbReg <= 4'b0000;
      awGot <= 1'b0;
      wGot <= 1'b0;
      rIdle <= 1'b1;
      rSelReg <= 3'b000;
      rDecerr <= 1'b0;
      arAddrReg <= 32'h0;
      arSent <= 1'b0;
    end else begin
      if(wIdle) begin
        if(io_mst_aw_valid) begin
          awAddrReg <= io_mst_aw_payload_addr;
          awGot <= 1'b1;
        end
        if(io_mst_w_valid) begin
          wDataReg <= io_mst_w_payload_data;
          wStrbReg <= io_mst_w_payload_strb;
          wGot <= 1'b1;
        end
      end
      if(doWrite) begin
        wSelReg <= wSel;
        wDecerr <= (wSel == 3'b100);
        wIdle <= 1'b0;
        wWaitB <= 1'b1;
        awGot <= 1'b0;
        wGot <= 1'b0;
      end
      if(when_AxiInterconnect_l184) begin
        wWaitB <= 1'b0;
        wIdle <= 1'b1;
      end
      if(when_AxiInterconnect_l204) begin
        rSelReg <= _zz_rSelReg;
        rDecerr <= (_zz_rSelReg == 3'b100);
        arAddrReg <= io_mst_ar_payload_addr;
        arSent <= 1'b1;
        rIdle <= 1'b0;
      end
      if(when_AxiInterconnect_l246) begin
        rIdle <= 1'b1;
        arSent <= 1'b0;
      end
    end
  end


endmodule
