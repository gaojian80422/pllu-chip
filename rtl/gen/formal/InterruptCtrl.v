// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : InterruptCtrl
// Git hash  : ede15e1ebefd342954fd20f5bc80857f4deb4abb

`timescale 1ns/1ps

module InterruptCtrl (
  input  wire          io_axi_aw_valid,
  output wire          io_axi_aw_ready,
  input  wire [7:0]    io_axi_aw_payload_addr,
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
  input  wire [7:0]    io_axi_ar_payload_addr,
  input  wire [2:0]    io_axi_ar_payload_prot,
  output wire          io_axi_r_valid,
  input  wire          io_axi_r_ready,
  output wire [31:0]   io_axi_r_payload_data,
  output wire [1:0]    io_axi_r_payload_resp,
  input  wire [7:0]    io_sources,
  output wire          io_irq,
  input  wire          reset,
  input  wire          clk
);

  reg        [7:0]    pending;
  reg        [7:0]    enable;
  wire                factory_readErrorFlag;
  wire                factory_writeErrorFlag;
  wire                factory_readHaltRequest;
  wire                factory_writeHaltRequest;
  wire                factory_writeJoinEvent_valid;
  wire                factory_writeJoinEvent_ready;
  wire                factory_writeOccur;
  reg        [1:0]    factory_writeRsp_resp;
  wire                factory_writeJoinEvent_translated_valid;
  wire                factory_writeJoinEvent_translated_ready;
  wire       [1:0]    factory_writeJoinEvent_translated_payload_resp;
  wire                _zz_factory_writeJoinEvent_translated_ready;
  wire                factory_writeJoinEvent_translated_haltWhen_valid;
  wire                factory_writeJoinEvent_translated_haltWhen_ready;
  wire       [1:0]    factory_writeJoinEvent_translated_haltWhen_payload_resp;
  wire                factory_writeJoinEvent_translated_haltWhen_halfPipe_valid;
  wire                factory_writeJoinEvent_translated_haltWhen_halfPipe_ready;
  wire       [1:0]    factory_writeJoinEvent_translated_haltWhen_halfPipe_payload_resp;
  reg                 factory_writeJoinEvent_translated_haltWhen_rValid;
  wire                factory_writeJoinEvent_translated_haltWhen_halfPipe_fire;
  reg        [1:0]    factory_writeJoinEvent_translated_haltWhen_rData_resp;
  wire                factory_readDataStage_valid;
  wire                factory_readDataStage_ready;
  wire       [7:0]    factory_readDataStage_payload_addr;
  wire       [2:0]    factory_readDataStage_payload_prot;
  reg                 io_axi_ar_rValid;
  wire                factory_readDataStage_fire;
  reg        [7:0]    io_axi_ar_rData_addr;
  reg        [2:0]    io_axi_ar_rData_prot;
  reg        [31:0]   factory_readRsp_data;
  reg        [1:0]    factory_readRsp_resp;
  wire                _zz_factory_readDataStage_ready;
  wire                factory_readDataStage_haltWhen_valid;
  wire                factory_readDataStage_haltWhen_ready;
  wire       [7:0]    factory_readDataStage_haltWhen_payload_addr;
  wire       [2:0]    factory_readDataStage_haltWhen_payload_prot;
  wire                factory_readDataStage_haltWhen_translated_valid;
  wire                factory_readDataStage_haltWhen_translated_ready;
  wire       [31:0]   factory_readDataStage_haltWhen_translated_payload_data;
  wire       [1:0]    factory_readDataStage_haltWhen_translated_payload_resp;
  wire       [7:0]    factory_readAddressMasked;
  wire       [7:0]    factory_writeAddressMasked;
  wire                factory_readOccur;
  reg        [7:0]    clearReg;
  wire                writeToClear;
  wire       [7:0]    clearVal;
  reg                 reset_past_1;
  reg                 _zz_when_InterruptCtrl_l78;
  reg                 _zz_when_InterruptCtrl_l78_1;
  wire                when_InterruptCtrl_l78;
  reg                 reset_past_1_1;
  reg                 _zz_when_InterruptCtrl_l78_2;
  reg                 _zz_when_InterruptCtrl_l78_3;
  wire                when_InterruptCtrl_l78_1;
  reg                 reset_past_1_2;
  reg                 _zz_when_InterruptCtrl_l78_4;
  reg                 _zz_when_InterruptCtrl_l78_5;
  wire                when_InterruptCtrl_l78_2;
  reg                 reset_past_1_3;
  reg                 _zz_when_InterruptCtrl_l78_6;
  reg                 _zz_when_InterruptCtrl_l78_7;
  wire                when_InterruptCtrl_l78_3;
  reg                 reset_past_1_4;
  reg                 _zz_when_InterruptCtrl_l78_8;
  reg                 _zz_when_InterruptCtrl_l78_9;
  wire                when_InterruptCtrl_l78_4;
  reg                 reset_past_1_5;
  reg                 _zz_when_InterruptCtrl_l78_10;
  reg                 _zz_when_InterruptCtrl_l78_11;
  wire                when_InterruptCtrl_l78_5;
  reg                 reset_past_1_6;
  reg                 _zz_when_InterruptCtrl_l78_12;
  reg                 _zz_when_InterruptCtrl_l78_13;
  wire                when_InterruptCtrl_l78_6;
  reg                 reset_past_1_7;
  reg                 _zz_when_InterruptCtrl_l78_14;
  reg                 _zz_when_InterruptCtrl_l78_15;
  wire                when_InterruptCtrl_l78_7;

  initial begin
    `ifndef SYNTHESIS
      `ifdef FORMAL
        assume(reset); // InterruptCtrl.scala:L67
      `else
        if(!reset) begin
          $display("ERROR "); // InterruptCtrl.scala:L67
        end
      `endif
    `endif
  end

  assign factory_readErrorFlag = 1'b0;
  assign factory_writeErrorFlag = 1'b0;
  assign factory_readHaltRequest = 1'b0;
  assign factory_writeHaltRequest = 1'b0;
  assign factory_writeOccur = (factory_writeJoinEvent_valid && factory_writeJoinEvent_ready);
  assign factory_writeJoinEvent_valid = (io_axi_aw_valid && io_axi_w_valid);
  assign io_axi_aw_ready = factory_writeOccur;
  assign io_axi_w_ready = factory_writeOccur;
  assign factory_writeJoinEvent_translated_valid = factory_writeJoinEvent_valid;
  assign factory_writeJoinEvent_ready = factory_writeJoinEvent_translated_ready;
  assign factory_writeJoinEvent_translated_payload_resp = factory_writeRsp_resp;
  assign _zz_factory_writeJoinEvent_translated_ready = (! factory_writeHaltRequest);
  assign factory_writeJoinEvent_translated_haltWhen_valid = (factory_writeJoinEvent_translated_valid && _zz_factory_writeJoinEvent_translated_ready);
  assign factory_writeJoinEvent_translated_ready = (factory_writeJoinEvent_translated_haltWhen_ready && _zz_factory_writeJoinEvent_translated_ready);
  assign factory_writeJoinEvent_translated_haltWhen_payload_resp = factory_writeJoinEvent_translated_payload_resp;
  assign factory_writeJoinEvent_translated_haltWhen_halfPipe_fire = (factory_writeJoinEvent_translated_haltWhen_halfPipe_valid && factory_writeJoinEvent_translated_haltWhen_halfPipe_ready);
  assign factory_writeJoinEvent_translated_haltWhen_ready = (! factory_writeJoinEvent_translated_haltWhen_rValid);
  assign factory_writeJoinEvent_translated_haltWhen_halfPipe_valid = factory_writeJoinEvent_translated_haltWhen_rValid;
  assign factory_writeJoinEvent_translated_haltWhen_halfPipe_payload_resp = factory_writeJoinEvent_translated_haltWhen_rData_resp;
  assign io_axi_b_valid = factory_writeJoinEvent_translated_haltWhen_halfPipe_valid;
  assign factory_writeJoinEvent_translated_haltWhen_halfPipe_ready = io_axi_b_ready;
  assign io_axi_b_payload_resp = factory_writeJoinEvent_translated_haltWhen_halfPipe_payload_resp;
  assign factory_readDataStage_fire = (factory_readDataStage_valid && factory_readDataStage_ready);
  assign io_axi_ar_ready = (! io_axi_ar_rValid);
  assign factory_readDataStage_valid = io_axi_ar_rValid;
  assign factory_readDataStage_payload_addr = io_axi_ar_rData_addr;
  assign factory_readDataStage_payload_prot = io_axi_ar_rData_prot;
  assign _zz_factory_readDataStage_ready = (! factory_readHaltRequest);
  assign factory_readDataStage_haltWhen_valid = (factory_readDataStage_valid && _zz_factory_readDataStage_ready);
  assign factory_readDataStage_ready = (factory_readDataStage_haltWhen_ready && _zz_factory_readDataStage_ready);
  assign factory_readDataStage_haltWhen_payload_addr = factory_readDataStage_payload_addr;
  assign factory_readDataStage_haltWhen_payload_prot = factory_readDataStage_payload_prot;
  assign factory_readDataStage_haltWhen_translated_valid = factory_readDataStage_haltWhen_valid;
  assign factory_readDataStage_haltWhen_ready = factory_readDataStage_haltWhen_translated_ready;
  assign factory_readDataStage_haltWhen_translated_payload_data = factory_readRsp_data;
  assign factory_readDataStage_haltWhen_translated_payload_resp = factory_readRsp_resp;
  assign io_axi_r_valid = factory_readDataStage_haltWhen_translated_valid;
  assign factory_readDataStage_haltWhen_translated_ready = io_axi_r_ready;
  assign io_axi_r_payload_data = factory_readDataStage_haltWhen_translated_payload_data;
  assign io_axi_r_payload_resp = factory_readDataStage_haltWhen_translated_payload_resp;
  always @(*) begin
    if(factory_writeErrorFlag) begin
      factory_writeRsp_resp = 2'b10;
    end else begin
      factory_writeRsp_resp = 2'b00;
    end
  end

  always @(*) begin
    if(factory_readErrorFlag) begin
      factory_readRsp_resp = 2'b10;
    end else begin
      factory_readRsp_resp = 2'b00;
    end
  end

  always @(*) begin
    factory_readRsp_data = 32'h0;
    case(factory_readAddressMasked)
      8'h0 : begin
        factory_readRsp_data[7 : 0] = pending;
      end
      8'h04 : begin
        factory_readRsp_data[7 : 0] = enable;
      end
      default : begin
      end
    endcase
  end

  assign factory_readAddressMasked = (factory_readDataStage_payload_addr & (~ 8'h03));
  assign factory_writeAddressMasked = (io_axi_aw_payload_addr & (~ 8'h03));
  assign factory_readOccur = (io_axi_r_valid && io_axi_r_ready);
  assign writeToClear = ((((io_axi_w_valid && io_axi_w_ready) && io_axi_aw_valid) && io_axi_aw_ready) && (io_axi_aw_payload_addr[7 : 2] == 6'h02));
  assign clearVal = (writeToClear ? io_axi_w_payload_data[7 : 0] : 8'h0);
  assign io_irq = (|(pending & enable));
  assign when_InterruptCtrl_l78 = (((! reset_past_1) && _zz_when_InterruptCtrl_l78) && (! _zz_when_InterruptCtrl_l78_1));
  assign when_InterruptCtrl_l78_1 = (((! reset_past_1_1) && _zz_when_InterruptCtrl_l78_2) && (! _zz_when_InterruptCtrl_l78_3));
  assign when_InterruptCtrl_l78_2 = (((! reset_past_1_2) && _zz_when_InterruptCtrl_l78_4) && (! _zz_when_InterruptCtrl_l78_5));
  assign when_InterruptCtrl_l78_3 = (((! reset_past_1_3) && _zz_when_InterruptCtrl_l78_6) && (! _zz_when_InterruptCtrl_l78_7));
  assign when_InterruptCtrl_l78_4 = (((! reset_past_1_4) && _zz_when_InterruptCtrl_l78_8) && (! _zz_when_InterruptCtrl_l78_9));
  assign when_InterruptCtrl_l78_5 = (((! reset_past_1_5) && _zz_when_InterruptCtrl_l78_10) && (! _zz_when_InterruptCtrl_l78_11));
  assign when_InterruptCtrl_l78_6 = (((! reset_past_1_6) && _zz_when_InterruptCtrl_l78_12) && (! _zz_when_InterruptCtrl_l78_13));
  assign when_InterruptCtrl_l78_7 = (((! reset_past_1_7) && _zz_when_InterruptCtrl_l78_14) && (! _zz_when_InterruptCtrl_l78_15));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      pending <= 8'h0;
      enable <= 8'h0;
      factory_writeJoinEvent_translated_haltWhen_rValid <= 1'b0;
      io_axi_ar_rValid <= 1'b0;
      clearReg <= 8'h0;
    end else begin
      if(factory_writeJoinEvent_translated_haltWhen_valid) begin
        factory_writeJoinEvent_translated_haltWhen_rValid <= 1'b1;
      end
      if(factory_writeJoinEvent_translated_haltWhen_halfPipe_fire) begin
        factory_writeJoinEvent_translated_haltWhen_rValid <= 1'b0;
      end
      if(io_axi_ar_valid) begin
        io_axi_ar_rValid <= 1'b1;
      end
      if(factory_readDataStage_fire) begin
        io_axi_ar_rValid <= 1'b0;
      end
      clearReg <= 8'h0;
      pending <= ((pending | io_sources) & (~ clearVal));
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((io_irq == (|(pending & enable)))); // InterruptCtrl.scala:L70
        `else
          if(!(io_irq == (|(pending & enable)))) begin
            $display("FAILURE "); // InterruptCtrl.scala:L70
            $finish;
          end
        `endif
      `endif
      if(when_InterruptCtrl_l78) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(pending[0]); // InterruptCtrl.scala:L79
          `else
            if(!pending[0]) begin
              $display("FAILURE "); // InterruptCtrl.scala:L79
              $finish;
            end
          `endif
        `endif
      end
      if(when_InterruptCtrl_l78_1) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(pending[1]); // InterruptCtrl.scala:L79
          `else
            if(!pending[1]) begin
              $display("FAILURE "); // InterruptCtrl.scala:L79
              $finish;
            end
          `endif
        `endif
      end
      if(when_InterruptCtrl_l78_2) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(pending[2]); // InterruptCtrl.scala:L79
          `else
            if(!pending[2]) begin
              $display("FAILURE "); // InterruptCtrl.scala:L79
              $finish;
            end
          `endif
        `endif
      end
      if(when_InterruptCtrl_l78_3) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(pending[3]); // InterruptCtrl.scala:L79
          `else
            if(!pending[3]) begin
              $display("FAILURE "); // InterruptCtrl.scala:L79
              $finish;
            end
          `endif
        `endif
      end
      if(when_InterruptCtrl_l78_4) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(pending[4]); // InterruptCtrl.scala:L79
          `else
            if(!pending[4]) begin
              $display("FAILURE "); // InterruptCtrl.scala:L79
              $finish;
            end
          `endif
        `endif
      end
      if(when_InterruptCtrl_l78_5) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(pending[5]); // InterruptCtrl.scala:L79
          `else
            if(!pending[5]) begin
              $display("FAILURE "); // InterruptCtrl.scala:L79
              $finish;
            end
          `endif
        `endif
      end
      if(when_InterruptCtrl_l78_6) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(pending[6]); // InterruptCtrl.scala:L79
          `else
            if(!pending[6]) begin
              $display("FAILURE "); // InterruptCtrl.scala:L79
              $finish;
            end
          `endif
        `endif
      end
      if(when_InterruptCtrl_l78_7) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert(pending[7]); // InterruptCtrl.scala:L79
          `else
            if(!pending[7]) begin
              $display("FAILURE "); // InterruptCtrl.scala:L79
              $finish;
            end
          `endif
        `endif
      end
      case(factory_writeAddressMasked)
        8'h04 : begin
          if(factory_writeOccur) begin
            enable <= io_axi_w_payload_data[7 : 0];
          end
        end
        default : begin
        end
      endcase
    end
  end

  always @(posedge clk) begin
    if(factory_writeJoinEvent_translated_haltWhen_ready) begin
      factory_writeJoinEvent_translated_haltWhen_rData_resp <= factory_writeJoinEvent_translated_haltWhen_payload_resp;
    end
    if(io_axi_ar_ready) begin
      io_axi_ar_rData_addr <= io_axi_ar_payload_addr;
      io_axi_ar_rData_prot <= io_axi_ar_payload_prot;
    end
    reset_past_1 <= reset;
    _zz_when_InterruptCtrl_l78 <= io_sources[0];
    _zz_when_InterruptCtrl_l78_1 <= clearVal[0];
    reset_past_1_1 <= reset;
    _zz_when_InterruptCtrl_l78_2 <= io_sources[1];
    _zz_when_InterruptCtrl_l78_3 <= clearVal[1];
    reset_past_1_2 <= reset;
    _zz_when_InterruptCtrl_l78_4 <= io_sources[2];
    _zz_when_InterruptCtrl_l78_5 <= clearVal[2];
    reset_past_1_3 <= reset;
    _zz_when_InterruptCtrl_l78_6 <= io_sources[3];
    _zz_when_InterruptCtrl_l78_7 <= clearVal[3];
    reset_past_1_4 <= reset;
    _zz_when_InterruptCtrl_l78_8 <= io_sources[4];
    _zz_when_InterruptCtrl_l78_9 <= clearVal[4];
    reset_past_1_5 <= reset;
    _zz_when_InterruptCtrl_l78_10 <= io_sources[5];
    _zz_when_InterruptCtrl_l78_11 <= clearVal[5];
    reset_past_1_6 <= reset;
    _zz_when_InterruptCtrl_l78_12 <= io_sources[6];
    _zz_when_InterruptCtrl_l78_13 <= clearVal[6];
    reset_past_1_7 <= reset;
    _zz_when_InterruptCtrl_l78_14 <= io_sources[7];
    _zz_when_InterruptCtrl_l78_15 <= clearVal[7];
  end


endmodule
