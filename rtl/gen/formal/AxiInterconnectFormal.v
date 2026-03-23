// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : AxiInterconnectFormal
// Git hash  : b8ff5bdd9a21195a427a3531279c7dd655f57ede

`timescale 1ns/1ps

module AxiInterconnectFormal (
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
  input  wire          reset,
  input  wire          clk
);

  wire       [4:0]    _zz_1;
  wire       [3:0]    _zz_2;
  wire       [2:0]    _zz_3;
  wire       [2:0]    _zz_4;
  wire       [1:0]    _zz_5;
  wire       [3:0]    _zz_6;
  wire       [1:0]    _zz_7;
  wire       [4:0]    _zz_8;
  wire       [1:0]    _zz_9;
  reg                 when_AxiLiteCrossbar_l53;
  reg                 when_AxiLiteCrossbar_l229;
  reg        [1:0]    _zz_io_slv0_b_ready;
  reg                 _zz_io_mst_b_valid;
  reg        [31:0]   _zz_when_AxiInterconnect_l52;
  reg        [31:0]   _zz_io_slv0_w_payload_data;
  reg        [3:0]    _zz_io_slv0_w_payload_strb;
  reg                 _zz_when_AxiLiteCrossbar_l90;
  reg                 _zz_when_AxiLiteCrossbar_l90_1;
  wire       [31:0]   _zz_when_AxiInterconnect_l52_1;
  reg        [1:0]    _zz_io_mst_b_valid_1;
  wire                when_AxiInterconnect_l52;
  wire                when_AxiInterconnect_l54;
  wire                when_AxiInterconnect_l56;
  reg                 _zz_io_slv0_aw_valid;
  reg        [1:0]    _zz_io_slv0_aw_valid_1;
  reg        [31:0]   _zz_io_slv0_aw_payload_addr;
  reg        [31:0]   _zz_io_slv0_w_payload_data_1;
  reg        [3:0]    _zz_io_slv0_w_payload_strb_1;
  reg                 _zz_when_AxiLiteCrossbar_l103;
  wire                when_AxiLiteCrossbar_l85;
  wire                when_AxiLiteCrossbar_l85_1;
  wire                when_AxiLiteCrossbar_l85_2;
  wire                when_AxiLiteCrossbar_l90;
  wire                when_AxiLiteCrossbar_l103;
  reg                 _zz_io_mst_b_valid_2;
  reg        [1:0]    _zz_io_mst_b_payload_resp;
  wire                when_AxiLiteCrossbar_l128;
  wire                when_AxiLiteCrossbar_l128_1;
  wire                when_AxiLiteCrossbar_l128_2;
  wire                when_AxiLiteCrossbar_l137;
  reg                 _zz_io_mst_ar_ready;
  reg        [1:0]    _zz_io_slv0_r_ready;
  reg                 _zz_io_mst_r_valid;
  reg                 _zz_io_mst_ar_ready_1;
  reg                 _zz_io_mst_ar_ready_2;
  reg        [1:0]    _zz_io_slv0_ar_valid;
  reg        [31:0]   _zz_io_slv0_ar_payload_addr;
  wire                when_AxiLiteCrossbar_l159;
  reg        [1:0]    _zz_io_mst_r_valid_1;
  wire                when_AxiInterconnect_l52_1;
  wire                when_AxiInterconnect_l54_1;
  wire                when_AxiInterconnect_l56_1;
  reg                 _zz_when_AxiLiteCrossbar_l179;
  wire                when_AxiLiteCrossbar_l173;
  wire                when_AxiLiteCrossbar_l173_1;
  wire                when_AxiLiteCrossbar_l173_2;
  wire                when_AxiLiteCrossbar_l179;
  reg                 _zz_io_mst_r_valid_2;
  reg        [31:0]   _zz_io_mst_r_payload_data;
  reg        [1:0]    _zz_io_mst_r_payload_resp;
  wire                when_AxiLiteCrossbar_l202;
  wire                when_AxiLiteCrossbar_l202_1;
  wire                when_AxiLiteCrossbar_l202_2;
  wire                when_AxiLiteCrossbar_l213;
  wire                when_AxiLiteCrossbar_l237;

  assign _zz_1 = ({1'b0,_zz_2} + _zz_8);
  assign _zz_2 = ({1'b0,_zz_3} + _zz_6);
  assign _zz_3 = ({1'b0,2'b00} + _zz_4);
  assign _zz_5 = {1'b0,io_slv0_b_ready};
  assign _zz_4 = {1'd0, _zz_5};
  assign _zz_7 = {1'b0,io_slv1_b_ready};
  assign _zz_6 = {2'd0, _zz_7};
  assign _zz_9 = {1'b0,io_slv2_b_ready};
  assign _zz_8 = {3'd0, _zz_9};
  initial begin
    `ifndef SYNTHESIS
      `ifdef FORMAL
        assume(reset); // AxiLiteCrossbar.scala:L223
      `else
        if(!reset) begin
          $display("ERROR "); // AxiLiteCrossbar.scala:L223
        end
      `endif
    `endif
  end

  assign io_mst_aw_ready = when_AxiLiteCrossbar_l53;
  assign io_mst_w_ready = when_AxiLiteCrossbar_l53;
  assign _zz_when_AxiInterconnect_l52_1 = (_zz_when_AxiLiteCrossbar_l90 ? _zz_when_AxiInterconnect_l52 : io_mst_aw_payload_addr);
  assign when_AxiInterconnect_l52 = (_zz_when_AxiInterconnect_l52_1 <= 32'h000003ff);
  always @(*) begin
    if(when_AxiInterconnect_l52) begin
      _zz_io_mst_b_valid_1 = 2'b00;
    end else begin
      if(when_AxiInterconnect_l54) begin
        _zz_io_mst_b_valid_1 = 2'b01;
      end else begin
        if(when_AxiInterconnect_l56) begin
          _zz_io_mst_b_valid_1 = 2'b10;
        end else begin
          _zz_io_mst_b_valid_1 = 2'b11;
        end
      end
    end
  end

  assign when_AxiInterconnect_l54 = ((32'h00001000 <= _zz_when_AxiInterconnect_l52_1) && (_zz_when_AxiInterconnect_l52_1 <= 32'h000013ff));
  assign when_AxiInterconnect_l56 = ((32'h00002000 <= _zz_when_AxiInterconnect_l52_1) && (_zz_when_AxiInterconnect_l52_1 <= 32'h000023ff));
  always @(*) begin
    _zz_when_AxiLiteCrossbar_l103 = 1'b0;
    if(when_AxiLiteCrossbar_l85) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv0_aw_ready && io_slv0_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_1) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv1_aw_ready && io_slv1_w_ready);
    end
    if(when_AxiLiteCrossbar_l85_2) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv2_aw_ready && io_slv2_w_ready);
    end
  end

  assign when_AxiLiteCrossbar_l85 = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 2'b00));
  assign when_AxiLiteCrossbar_l85_1 = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 2'b01));
  assign when_AxiLiteCrossbar_l85_2 = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 2'b10));
  assign when_AxiLiteCrossbar_l90 = (((when_AxiLiteCrossbar_l53 && (_zz_when_AxiLiteCrossbar_l90 || (when_AxiLiteCrossbar_l53 && io_mst_aw_valid))) && (_zz_when_AxiLiteCrossbar_l90_1 || (when_AxiLiteCrossbar_l53 && io_mst_w_valid))) && (! _zz_io_slv0_aw_valid));
  assign when_AxiLiteCrossbar_l103 = (_zz_io_slv0_aw_valid && (_zz_io_mst_b_valid || _zz_when_AxiLiteCrossbar_l103));
  assign io_slv0_aw_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 2'b00));
  assign io_slv0_aw_payload_addr = _zz_io_slv0_aw_payload_addr;
  assign io_slv0_aw_payload_prot = 3'b000;
  assign io_slv0_w_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 2'b00));
  assign io_slv0_w_payload_data = _zz_io_slv0_w_payload_data_1;
  assign io_slv0_w_payload_strb = _zz_io_slv0_w_payload_strb_1;
  assign io_slv0_b_ready = (when_AxiLiteCrossbar_l229 && (_zz_io_slv0_b_ready == 2'b00));
  assign io_slv1_aw_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 2'b01));
  assign io_slv1_aw_payload_addr = _zz_io_slv0_aw_payload_addr;
  assign io_slv1_aw_payload_prot = 3'b000;
  assign io_slv1_w_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 2'b01));
  assign io_slv1_w_payload_data = _zz_io_slv0_w_payload_data_1;
  assign io_slv1_w_payload_strb = _zz_io_slv0_w_payload_strb_1;
  assign io_slv1_b_ready = (when_AxiLiteCrossbar_l229 && (_zz_io_slv0_b_ready == 2'b01));
  assign io_slv2_aw_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 2'b10));
  assign io_slv2_aw_payload_addr = _zz_io_slv0_aw_payload_addr;
  assign io_slv2_aw_payload_prot = 3'b000;
  assign io_slv2_w_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 2'b10));
  assign io_slv2_w_payload_data = _zz_io_slv0_w_payload_data_1;
  assign io_slv2_w_payload_strb = _zz_io_slv0_w_payload_strb_1;
  assign io_slv2_b_ready = (when_AxiLiteCrossbar_l229 && (_zz_io_slv0_b_ready == 2'b10));
  always @(*) begin
    _zz_io_mst_b_valid_2 = 1'b0;
    if(when_AxiLiteCrossbar_l128) begin
      _zz_io_mst_b_valid_2 = io_slv0_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_1) begin
      _zz_io_mst_b_valid_2 = io_slv1_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_2) begin
      _zz_io_mst_b_valid_2 = io_slv2_b_valid;
    end
  end

  always @(*) begin
    _zz_io_mst_b_payload_resp = 2'b00;
    if(when_AxiLiteCrossbar_l128) begin
      _zz_io_mst_b_payload_resp = io_slv0_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_1) begin
      _zz_io_mst_b_payload_resp = io_slv1_b_payload_resp;
    end
    if(when_AxiLiteCrossbar_l128_2) begin
      _zz_io_mst_b_payload_resp = io_slv2_b_payload_resp;
    end
  end

  assign when_AxiLiteCrossbar_l128 = (_zz_io_slv0_b_ready == 2'b00);
  assign when_AxiLiteCrossbar_l128_1 = (_zz_io_slv0_b_ready == 2'b01);
  assign when_AxiLiteCrossbar_l128_2 = (_zz_io_slv0_b_ready == 2'b10);
  assign io_mst_b_valid = (when_AxiLiteCrossbar_l229 && (_zz_io_mst_b_valid || _zz_io_mst_b_valid_2));
  assign io_mst_b_payload_resp = (_zz_io_mst_b_valid ? 2'b11 : _zz_io_mst_b_payload_resp);
  assign when_AxiLiteCrossbar_l137 = ((when_AxiLiteCrossbar_l229 && io_mst_b_ready) && (_zz_io_mst_b_valid || _zz_io_mst_b_valid_2));
  assign io_mst_ar_ready = ((_zz_io_mst_ar_ready && (! _zz_io_mst_ar_ready_1)) && (! _zz_io_mst_ar_ready_2));
  assign when_AxiLiteCrossbar_l159 = (((_zz_io_mst_ar_ready && (! _zz_io_mst_ar_ready_1)) && (! _zz_io_mst_ar_ready_2)) && io_mst_ar_valid);
  assign when_AxiInterconnect_l52_1 = (io_mst_ar_payload_addr <= 32'h000003ff);
  always @(*) begin
    if(when_AxiInterconnect_l52_1) begin
      _zz_io_mst_r_valid_1 = 2'b00;
    end else begin
      if(when_AxiInterconnect_l54_1) begin
        _zz_io_mst_r_valid_1 = 2'b01;
      end else begin
        if(when_AxiInterconnect_l56_1) begin
          _zz_io_mst_r_valid_1 = 2'b10;
        end else begin
          _zz_io_mst_r_valid_1 = 2'b11;
        end
      end
    end
  end

  assign when_AxiInterconnect_l54_1 = ((32'h00001000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h000013ff));
  assign when_AxiInterconnect_l56_1 = ((32'h00002000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h000023ff));
  always @(*) begin
    _zz_when_AxiLiteCrossbar_l179 = 1'b0;
    if(when_AxiLiteCrossbar_l173) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv0_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_1) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv1_ar_ready;
    end
    if(when_AxiLiteCrossbar_l173_2) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv2_ar_ready;
    end
  end

  assign when_AxiLiteCrossbar_l173 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 2'b00));
  assign when_AxiLiteCrossbar_l173_1 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 2'b01));
  assign when_AxiLiteCrossbar_l173_2 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 2'b10));
  assign when_AxiLiteCrossbar_l179 = (_zz_io_mst_ar_ready_2 && (_zz_io_mst_r_valid || _zz_when_AxiLiteCrossbar_l179));
  assign io_slv0_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 2'b00));
  assign io_slv0_ar_payload_addr = _zz_io_slv0_ar_payload_addr;
  assign io_slv0_ar_payload_prot = 3'b000;
  assign io_slv0_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv0_r_ready == 2'b00)) && io_mst_r_ready);
  assign io_slv1_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 2'b01));
  assign io_slv1_ar_payload_addr = _zz_io_slv0_ar_payload_addr;
  assign io_slv1_ar_payload_prot = 3'b000;
  assign io_slv1_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv0_r_ready == 2'b01)) && io_mst_r_ready);
  assign io_slv2_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 2'b10));
  assign io_slv2_ar_payload_addr = _zz_io_slv0_ar_payload_addr;
  assign io_slv2_ar_payload_prot = 3'b000;
  assign io_slv2_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv0_r_ready == 2'b10)) && io_mst_r_ready);
  always @(*) begin
    _zz_io_mst_r_valid_2 = 1'b0;
    if(when_AxiLiteCrossbar_l202) begin
      _zz_io_mst_r_valid_2 = io_slv0_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_1) begin
      _zz_io_mst_r_valid_2 = io_slv1_r_valid;
    end
    if(when_AxiLiteCrossbar_l202_2) begin
      _zz_io_mst_r_valid_2 = io_slv2_r_valid;
    end
  end

  always @(*) begin
    _zz_io_mst_r_payload_data = 32'h0;
    if(when_AxiLiteCrossbar_l202) begin
      _zz_io_mst_r_payload_data = io_slv0_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_1) begin
      _zz_io_mst_r_payload_data = io_slv1_r_payload_data;
    end
    if(when_AxiLiteCrossbar_l202_2) begin
      _zz_io_mst_r_payload_data = io_slv2_r_payload_data;
    end
  end

  always @(*) begin
    _zz_io_mst_r_payload_resp = 2'b00;
    if(when_AxiLiteCrossbar_l202) begin
      _zz_io_mst_r_payload_resp = io_slv0_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_1) begin
      _zz_io_mst_r_payload_resp = io_slv1_r_payload_resp;
    end
    if(when_AxiLiteCrossbar_l202_2) begin
      _zz_io_mst_r_payload_resp = io_slv2_r_payload_resp;
    end
  end

  assign when_AxiLiteCrossbar_l202 = (_zz_io_slv0_r_ready == 2'b00);
  assign when_AxiLiteCrossbar_l202_1 = (_zz_io_slv0_r_ready == 2'b01);
  assign when_AxiLiteCrossbar_l202_2 = (_zz_io_slv0_r_ready == 2'b10);
  assign io_mst_r_valid = ((! _zz_io_mst_ar_ready) && (_zz_io_mst_r_valid || _zz_io_mst_r_valid_2));
  assign io_mst_r_payload_data = (_zz_io_mst_r_valid ? 32'hdeadbeef : _zz_io_mst_r_payload_data);
  assign io_mst_r_payload_resp = (_zz_io_mst_r_valid ? 2'b11 : _zz_io_mst_r_payload_resp);
  assign when_AxiLiteCrossbar_l213 = (((! _zz_io_mst_ar_ready) && io_mst_r_ready) && (_zz_io_mst_r_valid || _zz_io_mst_r_valid_2));
  assign when_AxiLiteCrossbar_l237 = (_zz_io_mst_ar_ready && (! _zz_io_mst_ar_ready_2));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      when_AxiLiteCrossbar_l53 <= 1'b1;
      when_AxiLiteCrossbar_l229 <= 1'b0;
      _zz_io_slv0_b_ready <= 2'b00;
      _zz_io_mst_b_valid <= 1'b0;
      _zz_when_AxiInterconnect_l52 <= 32'h0;
      _zz_io_slv0_w_payload_data <= 32'h0;
      _zz_io_slv0_w_payload_strb <= 4'b0000;
      _zz_when_AxiLiteCrossbar_l90 <= 1'b0;
      _zz_when_AxiLiteCrossbar_l90_1 <= 1'b0;
      _zz_io_slv0_aw_valid <= 1'b0;
      _zz_io_mst_ar_ready <= 1'b1;
      _zz_io_slv0_r_ready <= 2'b00;
      _zz_io_mst_r_valid <= 1'b0;
      _zz_io_mst_ar_ready_1 <= 1'b0;
      _zz_io_mst_ar_ready_2 <= 1'b0;
    end else begin
      if(when_AxiLiteCrossbar_l53) begin
        if(io_mst_aw_valid) begin
          _zz_when_AxiInterconnect_l52 <= io_mst_aw_payload_addr;
          _zz_when_AxiLiteCrossbar_l90 <= 1'b1;
        end
        if(io_mst_w_valid) begin
          _zz_io_slv0_w_payload_data <= io_mst_w_payload_data;
          _zz_io_slv0_w_payload_strb <= io_mst_w_payload_strb;
          _zz_when_AxiLiteCrossbar_l90_1 <= 1'b1;
        end
      end
      if(when_AxiLiteCrossbar_l90) begin
        _zz_io_slv0_aw_valid <= 1'b1;
        _zz_io_slv0_b_ready <= _zz_io_mst_b_valid_1;
        _zz_io_mst_b_valid <= (_zz_io_mst_b_valid_1 == 2'b11);
        _zz_when_AxiLiteCrossbar_l90 <= 1'b0;
        _zz_when_AxiLiteCrossbar_l90_1 <= 1'b0;
      end
      if(when_AxiLiteCrossbar_l103) begin
        _zz_io_slv0_aw_valid <= 1'b0;
        when_AxiLiteCrossbar_l53 <= 1'b0;
        when_AxiLiteCrossbar_l229 <= 1'b1;
      end
      if(when_AxiLiteCrossbar_l137) begin
        when_AxiLiteCrossbar_l229 <= 1'b0;
        when_AxiLiteCrossbar_l53 <= 1'b1;
      end
      if(when_AxiLiteCrossbar_l159) begin
        _zz_io_slv0_r_ready <= _zz_io_mst_r_valid_1;
        _zz_io_mst_r_valid <= (_zz_io_mst_r_valid_1 == 2'b11);
        _zz_io_mst_ar_ready_2 <= 1'b1;
      end
      if(when_AxiLiteCrossbar_l179) begin
        _zz_io_mst_ar_ready_2 <= 1'b0;
        _zz_io_mst_ar_ready_1 <= 1'b1;
        _zz_io_mst_ar_ready <= 1'b0;
      end
      if(when_AxiLiteCrossbar_l213) begin
        _zz_io_mst_ar_ready <= 1'b1;
        _zz_io_mst_ar_ready_1 <= 1'b0;
      end
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((! (_zz_io_slv0_aw_valid && when_AxiLiteCrossbar_l229))); // AxiLiteCrossbar.scala:L226
        `else
          if(!(! (_zz_io_slv0_aw_valid && when_AxiLiteCrossbar_l229))) begin
            $display("FAILURE "); // AxiLiteCrossbar.scala:L226
            $finish;
          end
        `endif
      `endif
      if(when_AxiLiteCrossbar_l229) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert((_zz_1 <= 5'h01)); // AxiLiteCrossbar.scala:L233
          `else
            if(!(_zz_1 <= 5'h01)) begin
              $display("FAILURE "); // AxiLiteCrossbar.scala:L233
              $finish;
            end
          `endif
        `endif
      end
      if(when_AxiLiteCrossbar_l237) begin
        `ifndef SYNTHESIS
          `ifdef FORMAL
            assert((! _zz_io_mst_ar_ready_1)); // AxiLiteCrossbar.scala:L238
          `else
            if(!(! _zz_io_mst_ar_ready_1)) begin
              $display("FAILURE "); // AxiLiteCrossbar.scala:L238
              $finish;
            end
          `endif
        `endif
      end
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert(((when_AxiLiteCrossbar_l53 || _zz_io_slv0_aw_valid) || when_AxiLiteCrossbar_l229)); // AxiLiteCrossbar.scala:L242
        `else
          if(!((when_AxiLiteCrossbar_l53 || _zz_io_slv0_aw_valid) || when_AxiLiteCrossbar_l229)) begin
            $display("FAILURE "); // AxiLiteCrossbar.scala:L242
            $finish;
          end
        `endif
      `endif
      `ifndef SYNTHESIS
        `ifdef FORMAL
          assert((! (_zz_io_mst_ar_ready_2 && (! _zz_io_mst_ar_ready)))); // AxiLiteCrossbar.scala:L245
        `else
          if(!(! (_zz_io_mst_ar_ready_2 && (! _zz_io_mst_ar_ready)))) begin
            $display("FAILURE "); // AxiLiteCrossbar.scala:L245
            $finish;
          end
        `endif
      `endif
    end
  end

  always @(posedge clk) begin
    if(when_AxiLiteCrossbar_l90) begin
      _zz_io_slv0_aw_valid_1 <= _zz_io_mst_b_valid_1;
      _zz_io_slv0_aw_payload_addr <= _zz_when_AxiInterconnect_l52_1;
      _zz_io_slv0_w_payload_data_1 <= (_zz_when_AxiLiteCrossbar_l90_1 ? _zz_io_slv0_w_payload_data : io_mst_w_payload_data);
      _zz_io_slv0_w_payload_strb_1 <= (_zz_when_AxiLiteCrossbar_l90_1 ? _zz_io_slv0_w_payload_strb : io_mst_w_payload_strb);
    end
    if(when_AxiLiteCrossbar_l159) begin
      _zz_io_slv0_ar_valid <= _zz_io_mst_r_valid_1;
      _zz_io_slv0_ar_payload_addr <= io_mst_ar_payload_addr;
    end
  end


endmodule
