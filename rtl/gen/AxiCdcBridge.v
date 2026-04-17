// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : AxiCdcBridge
// Git hash  : 1e0de71b9f920cddfcfc5f85ce6369edba4fcb24

`timescale 1ns/1ps

module AxiCdcBridge (
  input  wire          io_axiIn_aw_valid,
  output wire          io_axiIn_aw_ready,
  input  wire [7:0]    io_axiIn_aw_payload_addr,
  input  wire [2:0]    io_axiIn_aw_payload_prot,
  input  wire          io_axiIn_w_valid,
  output wire          io_axiIn_w_ready,
  input  wire [31:0]   io_axiIn_w_payload_data,
  input  wire [3:0]    io_axiIn_w_payload_strb,
  output wire          io_axiIn_b_valid,
  input  wire          io_axiIn_b_ready,
  output wire [1:0]    io_axiIn_b_payload_resp,
  input  wire          io_axiIn_ar_valid,
  output wire          io_axiIn_ar_ready,
  input  wire [7:0]    io_axiIn_ar_payload_addr,
  input  wire [2:0]    io_axiIn_ar_payload_prot,
  output wire          io_axiIn_r_valid,
  input  wire          io_axiIn_r_ready,
  output wire [31:0]   io_axiIn_r_payload_data,
  output wire [1:0]    io_axiIn_r_payload_resp,
  input  wire          io_clk_io,
  input  wire          io_rst_io,
  output wire          io_axiOut_aw_valid,
  input  wire          io_axiOut_aw_ready,
  output wire [7:0]    io_axiOut_aw_payload_addr,
  output wire [2:0]    io_axiOut_aw_payload_prot,
  output wire          io_axiOut_w_valid,
  input  wire          io_axiOut_w_ready,
  output wire [31:0]   io_axiOut_w_payload_data,
  output wire [3:0]    io_axiOut_w_payload_strb,
  input  wire          io_axiOut_b_valid,
  output wire          io_axiOut_b_ready,
  input  wire [1:0]    io_axiOut_b_payload_resp,
  output wire          io_axiOut_ar_valid,
  input  wire          io_axiOut_ar_ready,
  output wire [7:0]    io_axiOut_ar_payload_addr,
  output wire [2:0]    io_axiOut_ar_payload_prot,
  input  wire          io_axiOut_r_valid,
  output wire          io_axiOut_r_ready,
  input  wire [31:0]   io_axiOut_r_payload_data,
  input  wire [1:0]    io_axiOut_r_payload_resp,
  input  wire          clk,
  input  wire          reset
);

  reg                 awReqToggle;
  reg        [7:0]    awDataHold;
  reg                 awBusy;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 awAckSyn0;
  (* ASYNC_REG = "TRUE" *) reg                 awAckSyn1;
  reg                 awAckLast;
  reg                 awArea_ackToggle;
  (* async_reg = "true" *) reg        [7:0]    awArea_dataCapt;
  reg                 awArea_valid;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 awArea_reqSyn0;
  (* ASYNC_REG = "TRUE" *) reg                 awArea_reqSyn1;
  reg                 awArea_reqLast;
  wire                when_AxiCdcBridge_l83;
  wire                when_AxiCdcBridge_l88;
  wire                when_AxiCdcBridge_l94;
  wire                when_AxiCdcBridge_l99;
  reg                 wReqToggle;
  reg        [35:0]   wDataHold;
  reg                 wBusy;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 wAckSyn0;
  (* ASYNC_REG = "TRUE" *) reg                 wAckSyn1;
  reg                 wAckLast;
  reg                 wArea_ackToggle;
  (* async_reg = "true" *) reg        [35:0]   wArea_dataCapt;
  reg                 wArea_valid;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 wArea_reqSyn0;
  (* ASYNC_REG = "TRUE" *) reg                 wArea_reqSyn1;
  reg                 wArea_reqLast;
  wire                when_AxiCdcBridge_l139;
  wire                when_AxiCdcBridge_l144;
  wire                when_AxiCdcBridge_l149;
  wire                when_AxiCdcBridge_l154;
  reg                 arReqToggle;
  reg        [7:0]    arDataHold;
  reg                 arBusy;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 arAckSyn0;
  (* ASYNC_REG = "TRUE" *) reg                 arAckSyn1;
  reg                 arAckLast;
  reg                 arArea_ackToggle;
  (* async_reg = "true" *) reg        [7:0]    arArea_dataCapt;
  reg                 arArea_valid;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 arArea_reqSyn0;
  (* ASYNC_REG = "TRUE" *) reg                 arArea_reqSyn1;
  reg                 arArea_reqLast;
  wire                when_AxiCdcBridge_l192;
  wire                when_AxiCdcBridge_l197;
  wire                when_AxiCdcBridge_l202;
  wire                when_AxiCdcBridge_l207;
  reg                 bArea_reqToggle;
  reg        [1:0]    bArea_dataHold;
  reg                 bArea_busy;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 bArea_ackSyn0;
  (* ASYNC_REG = "TRUE" *) reg                 bArea_ackSyn1;
  reg                 bArea_ackLast;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 bReqSyn0;
  (* ASYNC_REG = "TRUE" *) reg                 bReqSyn1;
  reg                 bReqLast;
  (* async_reg = "true" *) reg        [1:0]    bDataCapt;
  reg                 bValid;
  reg                 bAckToggle;
  wire                when_AxiCdcBridge_l249;
  wire                when_AxiCdcBridge_l254;
  wire                when_AxiCdcBridge_l260;
  wire                when_AxiCdcBridge_l265;
  reg                 rArea_reqToggle;
  reg        [33:0]   rArea_dataHold;
  reg                 rArea_busy;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 rArea_ackSyn0;
  (* ASYNC_REG = "TRUE" *) reg                 rArea_ackSyn1;
  reg                 rArea_ackLast;
  (* ASYNC_REG = "TRUE" , async_reg = "true" *) reg                 rReqSyn0;
  (* ASYNC_REG = "TRUE" *) reg                 rReqSyn1;
  reg                 rReqLast;
  (* async_reg = "true" *) reg        [33:0]   rDataCapt;
  reg                 rValid;
  reg                 rAckToggle;
  wire                when_AxiCdcBridge_l306;
  wire                when_AxiCdcBridge_l311;
  wire                when_AxiCdcBridge_l317;
  wire                when_AxiCdcBridge_l322;

  assign io_axiIn_aw_ready = (! awBusy);
  assign when_AxiCdcBridge_l83 = ((! awBusy) && io_axiIn_aw_valid);
  assign when_AxiCdcBridge_l88 = (awBusy && (awAckSyn1 != awAckLast));
  assign when_AxiCdcBridge_l94 = ((awArea_reqSyn1 != awArea_reqLast) && (! awArea_valid));
  assign when_AxiCdcBridge_l99 = (awArea_valid && io_axiOut_aw_ready);
  assign io_axiOut_aw_valid = awArea_valid;
  assign io_axiOut_aw_payload_addr = awArea_dataCapt;
  assign io_axiOut_aw_payload_prot = 3'b000;
  assign io_axiIn_w_ready = (! wBusy);
  assign when_AxiCdcBridge_l139 = ((! wBusy) && io_axiIn_w_valid);
  assign when_AxiCdcBridge_l144 = (wBusy && (wAckSyn1 != wAckLast));
  assign when_AxiCdcBridge_l149 = ((wArea_reqSyn1 != wArea_reqLast) && (! wArea_valid));
  assign when_AxiCdcBridge_l154 = (wArea_valid && io_axiOut_w_ready);
  assign io_axiOut_w_valid = wArea_valid;
  assign io_axiOut_w_payload_data = wArea_dataCapt[31 : 0];
  assign io_axiOut_w_payload_strb = wArea_dataCapt[35 : 32];
  assign io_axiIn_ar_ready = (! arBusy);
  assign when_AxiCdcBridge_l192 = ((! arBusy) && io_axiIn_ar_valid);
  assign when_AxiCdcBridge_l197 = (arBusy && (arAckSyn1 != arAckLast));
  assign when_AxiCdcBridge_l202 = ((arArea_reqSyn1 != arArea_reqLast) && (! arArea_valid));
  assign when_AxiCdcBridge_l207 = (arArea_valid && io_axiOut_ar_ready);
  assign io_axiOut_ar_valid = arArea_valid;
  assign io_axiOut_ar_payload_addr = arArea_dataCapt;
  assign io_axiOut_ar_payload_prot = 3'b000;
  assign io_axiOut_b_ready = (! bArea_busy);
  assign when_AxiCdcBridge_l249 = ((! bArea_busy) && io_axiOut_b_valid);
  assign when_AxiCdcBridge_l254 = (bArea_busy && (bArea_ackSyn1 != bArea_ackLast));
  assign when_AxiCdcBridge_l260 = ((bReqSyn1 != bReqLast) && (! bValid));
  assign when_AxiCdcBridge_l265 = (bValid && io_axiIn_b_ready);
  assign io_axiIn_b_valid = bValid;
  assign io_axiIn_b_payload_resp = bDataCapt;
  assign io_axiOut_r_ready = (! rArea_busy);
  assign when_AxiCdcBridge_l306 = ((! rArea_busy) && io_axiOut_r_valid);
  assign when_AxiCdcBridge_l311 = (rArea_busy && (rArea_ackSyn1 != rArea_ackLast));
  assign when_AxiCdcBridge_l317 = ((rReqSyn1 != rReqLast) && (! rValid));
  assign when_AxiCdcBridge_l322 = (rValid && io_axiIn_r_ready);
  assign io_axiIn_r_valid = rValid;
  assign io_axiIn_r_payload_data = rDataCapt[31 : 0];
  assign io_axiIn_r_payload_resp = rDataCapt[33 : 32];
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      awReqToggle <= 1'b0;
      awDataHold <= 8'h0;
      awBusy <= 1'b0;
      awAckSyn0 <= 1'b0;
      awAckSyn1 <= 1'b0;
      awAckLast <= 1'b0;
      wReqToggle <= 1'b0;
      wDataHold <= 36'h0;
      wBusy <= 1'b0;
      wAckSyn0 <= 1'b0;
      wAckSyn1 <= 1'b0;
      wAckLast <= 1'b0;
      arReqToggle <= 1'b0;
      arDataHold <= 8'h0;
      arBusy <= 1'b0;
      arAckSyn0 <= 1'b0;
      arAckSyn1 <= 1'b0;
      arAckLast <= 1'b0;
      bReqSyn0 <= 1'b0;
      bReqSyn1 <= 1'b0;
      bReqLast <= 1'b0;
      bDataCapt <= 2'b00;
      bValid <= 1'b0;
      bAckToggle <= 1'b0;
      rReqSyn0 <= 1'b0;
      rReqSyn1 <= 1'b0;
      rReqLast <= 1'b0;
      rDataCapt <= 34'h0;
      rValid <= 1'b0;
      rAckToggle <= 1'b0;
    end else begin
      awAckSyn0 <= awArea_ackToggle;
      awAckSyn1 <= awAckSyn0;
      awAckLast <= awAckSyn1;
      if(when_AxiCdcBridge_l83) begin
        awDataHold <= io_axiIn_aw_payload_addr;
        awReqToggle <= (! awReqToggle);
        awBusy <= 1'b1;
      end
      if(when_AxiCdcBridge_l88) begin
        awBusy <= 1'b0;
      end
      wAckSyn0 <= wArea_ackToggle;
      wAckSyn1 <= wAckSyn0;
      wAckLast <= wAckSyn1;
      if(when_AxiCdcBridge_l139) begin
        wDataHold <= {io_axiIn_w_payload_strb,io_axiIn_w_payload_data};
        wReqToggle <= (! wReqToggle);
        wBusy <= 1'b1;
      end
      if(when_AxiCdcBridge_l144) begin
        wBusy <= 1'b0;
      end
      arAckSyn0 <= arArea_ackToggle;
      arAckSyn1 <= arAckSyn0;
      arAckLast <= arAckSyn1;
      if(when_AxiCdcBridge_l192) begin
        arDataHold <= io_axiIn_ar_payload_addr;
        arReqToggle <= (! arReqToggle);
        arBusy <= 1'b1;
      end
      if(when_AxiCdcBridge_l197) begin
        arBusy <= 1'b0;
      end
      bReqSyn0 <= bArea_reqToggle;
      bReqSyn1 <= bReqSyn0;
      bReqLast <= bReqSyn1;
      if(when_AxiCdcBridge_l260) begin
        bDataCapt <= bArea_dataHold;
        bAckToggle <= (! bAckToggle);
        bValid <= 1'b1;
      end
      if(when_AxiCdcBridge_l265) begin
        bValid <= 1'b0;
      end
      rReqSyn0 <= rArea_reqToggle;
      rReqSyn1 <= rReqSyn0;
      rReqLast <= rReqSyn1;
      if(when_AxiCdcBridge_l317) begin
        rDataCapt <= rArea_dataHold;
        rAckToggle <= (! rAckToggle);
        rValid <= 1'b1;
      end
      if(when_AxiCdcBridge_l322) begin
        rValid <= 1'b0;
      end
    end
  end

  always @(posedge io_clk_io or posedge io_rst_io) begin
    if(io_rst_io) begin
      awArea_ackToggle <= 1'b0;
      awArea_dataCapt <= 8'h0;
      awArea_valid <= 1'b0;
      awArea_reqSyn0 <= 1'b0;
      awArea_reqSyn1 <= 1'b0;
      awArea_reqLast <= 1'b0;
      wArea_ackToggle <= 1'b0;
      wArea_dataCapt <= 36'h0;
      wArea_valid <= 1'b0;
      wArea_reqSyn0 <= 1'b0;
      wArea_reqSyn1 <= 1'b0;
      wArea_reqLast <= 1'b0;
      arArea_ackToggle <= 1'b0;
      arArea_dataCapt <= 8'h0;
      arArea_valid <= 1'b0;
      arArea_reqSyn0 <= 1'b0;
      arArea_reqSyn1 <= 1'b0;
      arArea_reqLast <= 1'b0;
      bArea_reqToggle <= 1'b0;
      bArea_dataHold <= 2'b00;
      bArea_busy <= 1'b0;
      bArea_ackSyn0 <= 1'b0;
      bArea_ackSyn1 <= 1'b0;
      bArea_ackLast <= 1'b0;
      rArea_reqToggle <= 1'b0;
      rArea_dataHold <= 34'h0;
      rArea_busy <= 1'b0;
      rArea_ackSyn0 <= 1'b0;
      rArea_ackSyn1 <= 1'b0;
      rArea_ackLast <= 1'b0;
    end else begin
      awArea_reqSyn0 <= awReqToggle;
      awArea_reqSyn1 <= awArea_reqSyn0;
      awArea_reqLast <= awArea_reqSyn1;
      if(when_AxiCdcBridge_l94) begin
        awArea_dataCapt <= awDataHold;
        awArea_ackToggle <= (! awArea_ackToggle);
        awArea_valid <= 1'b1;
      end
      if(when_AxiCdcBridge_l99) begin
        awArea_valid <= 1'b0;
      end
      wArea_reqSyn0 <= wReqToggle;
      wArea_reqSyn1 <= wArea_reqSyn0;
      wArea_reqLast <= wArea_reqSyn1;
      if(when_AxiCdcBridge_l149) begin
        wArea_dataCapt <= wDataHold;
        wArea_ackToggle <= (! wArea_ackToggle);
        wArea_valid <= 1'b1;
      end
      if(when_AxiCdcBridge_l154) begin
        wArea_valid <= 1'b0;
      end
      arArea_reqSyn0 <= arReqToggle;
      arArea_reqSyn1 <= arArea_reqSyn0;
      arArea_reqLast <= arArea_reqSyn1;
      if(when_AxiCdcBridge_l202) begin
        arArea_dataCapt <= arDataHold;
        arArea_ackToggle <= (! arArea_ackToggle);
        arArea_valid <= 1'b1;
      end
      if(when_AxiCdcBridge_l207) begin
        arArea_valid <= 1'b0;
      end
      bArea_ackSyn0 <= bAckToggle;
      bArea_ackSyn1 <= bArea_ackSyn0;
      bArea_ackLast <= bArea_ackSyn1;
      if(when_AxiCdcBridge_l249) begin
        bArea_dataHold <= io_axiOut_b_payload_resp;
        bArea_reqToggle <= (! bArea_reqToggle);
        bArea_busy <= 1'b1;
      end
      if(when_AxiCdcBridge_l254) begin
        bArea_busy <= 1'b0;
      end
      rArea_ackSyn0 <= rAckToggle;
      rArea_ackSyn1 <= rArea_ackSyn0;
      rArea_ackLast <= rArea_ackSyn1;
      if(when_AxiCdcBridge_l306) begin
        rArea_dataHold <= {io_axiOut_r_payload_resp,io_axiOut_r_payload_data};
        rArea_reqToggle <= (! rArea_reqToggle);
        rArea_busy <= 1'b1;
      end
      if(when_AxiCdcBridge_l311) begin
        rArea_busy <= 1'b0;
      end
    end
  end


endmodule
