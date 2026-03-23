// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : AxiInterconnect
// Git hash  : b8ff5bdd9a21195a427a3531279c7dd655f57ede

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

  reg                 when_AxiLiteCrossbar_l53;
  reg                 _zz_io_mst_b_valid;
  reg        [2:0]    _zz_io_slv0_b_ready;
  reg                 _zz_io_mst_b_valid_1;
  reg        [31:0]   _zz_when_AxiInterconnect_l62;
  reg        [31:0]   _zz_io_slv0_w_payload_data;
  reg        [3:0]    _zz_io_slv0_w_payload_strb;
  reg                 _zz_when_AxiLiteCrossbar_l90;
  reg                 _zz_when_AxiLiteCrossbar_l90_1;
  wire       [31:0]   _zz_when_AxiInterconnect_l62_1;
  reg        [2:0]    _zz_io_mst_b_valid_2;
  wire                when_AxiInterconnect_l62;
  wire                when_AxiInterconnect_l64;
  wire                when_AxiInterconnect_l66;
  wire                when_AxiInterconnect_l68;
  reg                 _zz_io_slv0_aw_valid;
  reg        [2:0]    _zz_io_slv0_aw_valid_1;
  reg        [31:0]   _zz_io_slv0_aw_payload_addr;
  reg        [31:0]   _zz_io_slv0_w_payload_data_1;
  reg        [3:0]    _zz_io_slv0_w_payload_strb_1;
  reg                 _zz_when_AxiLiteCrossbar_l103;
  wire                when_AxiLiteCrossbar_l85;
  wire                when_AxiLiteCrossbar_l85_1;
  wire                when_AxiLiteCrossbar_l85_2;
  wire                when_AxiLiteCrossbar_l85_3;
  wire                when_AxiLiteCrossbar_l90;
  wire                when_AxiLiteCrossbar_l103;
  reg                 _zz_io_mst_b_valid_3;
  reg        [1:0]    _zz_io_mst_b_payload_resp;
  wire                when_AxiLiteCrossbar_l128;
  wire                when_AxiLiteCrossbar_l128_1;
  wire                when_AxiLiteCrossbar_l128_2;
  wire                when_AxiLiteCrossbar_l128_3;
  wire                when_AxiLiteCrossbar_l137;
  reg                 _zz_io_mst_ar_ready;
  reg        [2:0]    _zz_io_slv0_r_ready;
  reg                 _zz_io_mst_r_valid;
  reg                 _zz_io_mst_ar_ready_1;
  reg                 _zz_io_mst_ar_ready_2;
  reg        [2:0]    _zz_io_slv0_ar_valid;
  reg        [31:0]   _zz_io_slv0_ar_payload_addr;
  wire                when_AxiLiteCrossbar_l159;
  reg        [2:0]    _zz_io_mst_r_valid_1;
  wire                when_AxiInterconnect_l62_1;
  wire                when_AxiInterconnect_l64_1;
  wire                when_AxiInterconnect_l66_1;
  wire                when_AxiInterconnect_l68_1;
  reg                 _zz_when_AxiLiteCrossbar_l179;
  wire                when_AxiLiteCrossbar_l173;
  wire                when_AxiLiteCrossbar_l173_1;
  wire                when_AxiLiteCrossbar_l173_2;
  wire                when_AxiLiteCrossbar_l173_3;
  wire                when_AxiLiteCrossbar_l179;
  reg                 _zz_io_mst_r_valid_2;
  reg        [31:0]   _zz_io_mst_r_payload_data;
  reg        [1:0]    _zz_io_mst_r_payload_resp;
  wire                when_AxiLiteCrossbar_l202;
  wire                when_AxiLiteCrossbar_l202_1;
  wire                when_AxiLiteCrossbar_l202_2;
  wire                when_AxiLiteCrossbar_l202_3;
  wire                when_AxiLiteCrossbar_l213;

  assign io_mst_aw_ready = when_AxiLiteCrossbar_l53;
  assign io_mst_w_ready = when_AxiLiteCrossbar_l53;
  assign _zz_when_AxiInterconnect_l62_1 = (_zz_when_AxiLiteCrossbar_l90 ? _zz_when_AxiInterconnect_l62 : io_mst_aw_payload_addr);
  assign when_AxiInterconnect_l62 = (_zz_when_AxiInterconnect_l62_1 <= 32'h00017fff);
  always @(*) begin
    if(when_AxiInterconnect_l62) begin
      _zz_io_mst_b_valid_2 = 3'b000;
    end else begin
      if(when_AxiInterconnect_l64) begin
        _zz_io_mst_b_valid_2 = 3'b001;
      end else begin
        if(when_AxiInterconnect_l66) begin
          _zz_io_mst_b_valid_2 = 3'b010;
        end else begin
          if(when_AxiInterconnect_l68) begin
            _zz_io_mst_b_valid_2 = 3'b011;
          end else begin
            _zz_io_mst_b_valid_2 = 3'b100;
          end
        end
      end
    end
  end

  assign when_AxiInterconnect_l64 = ((32'h20000000 <= _zz_when_AxiInterconnect_l62_1) && (_zz_when_AxiInterconnect_l62_1 <= 32'h207fffff));
  assign when_AxiInterconnect_l66 = ((32'h40000000 <= _zz_when_AxiInterconnect_l62_1) && (_zz_when_AxiInterconnect_l62_1 <= 32'h7fffffff));
  assign when_AxiInterconnect_l68 = ((32'h80000000 <= _zz_when_AxiInterconnect_l62_1) && (_zz_when_AxiInterconnect_l62_1 <= 32'h8fffffff));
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
    if(when_AxiLiteCrossbar_l85_3) begin
      _zz_when_AxiLiteCrossbar_l103 = (io_slv3_aw_ready && io_slv3_w_ready);
    end
  end

  assign when_AxiLiteCrossbar_l85 = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b000));
  assign when_AxiLiteCrossbar_l85_1 = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b001));
  assign when_AxiLiteCrossbar_l85_2 = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b010));
  assign when_AxiLiteCrossbar_l85_3 = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b011));
  assign when_AxiLiteCrossbar_l90 = (((when_AxiLiteCrossbar_l53 && (_zz_when_AxiLiteCrossbar_l90 || (when_AxiLiteCrossbar_l53 && io_mst_aw_valid))) && (_zz_when_AxiLiteCrossbar_l90_1 || (when_AxiLiteCrossbar_l53 && io_mst_w_valid))) && (! _zz_io_slv0_aw_valid));
  assign when_AxiLiteCrossbar_l103 = (_zz_io_slv0_aw_valid && (_zz_io_mst_b_valid_1 || _zz_when_AxiLiteCrossbar_l103));
  assign io_slv0_aw_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b000));
  assign io_slv0_aw_payload_addr = _zz_io_slv0_aw_payload_addr;
  assign io_slv0_aw_payload_prot = 3'b000;
  assign io_slv0_w_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b000));
  assign io_slv0_w_payload_data = _zz_io_slv0_w_payload_data_1;
  assign io_slv0_w_payload_strb = _zz_io_slv0_w_payload_strb_1;
  assign io_slv0_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv0_b_ready == 3'b000));
  assign io_slv1_aw_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b001));
  assign io_slv1_aw_payload_addr = _zz_io_slv0_aw_payload_addr;
  assign io_slv1_aw_payload_prot = 3'b000;
  assign io_slv1_w_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b001));
  assign io_slv1_w_payload_data = _zz_io_slv0_w_payload_data_1;
  assign io_slv1_w_payload_strb = _zz_io_slv0_w_payload_strb_1;
  assign io_slv1_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv0_b_ready == 3'b001));
  assign io_slv2_aw_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b010));
  assign io_slv2_aw_payload_addr = _zz_io_slv0_aw_payload_addr;
  assign io_slv2_aw_payload_prot = 3'b000;
  assign io_slv2_w_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b010));
  assign io_slv2_w_payload_data = _zz_io_slv0_w_payload_data_1;
  assign io_slv2_w_payload_strb = _zz_io_slv0_w_payload_strb_1;
  assign io_slv2_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv0_b_ready == 3'b010));
  assign io_slv3_aw_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b011));
  assign io_slv3_aw_payload_addr = _zz_io_slv0_aw_payload_addr;
  assign io_slv3_aw_payload_prot = 3'b000;
  assign io_slv3_w_valid = (_zz_io_slv0_aw_valid && (_zz_io_slv0_aw_valid_1 == 3'b011));
  assign io_slv3_w_payload_data = _zz_io_slv0_w_payload_data_1;
  assign io_slv3_w_payload_strb = _zz_io_slv0_w_payload_strb_1;
  assign io_slv3_b_ready = (_zz_io_mst_b_valid && (_zz_io_slv0_b_ready == 3'b011));
  always @(*) begin
    _zz_io_mst_b_valid_3 = 1'b0;
    if(when_AxiLiteCrossbar_l128) begin
      _zz_io_mst_b_valid_3 = io_slv0_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_1) begin
      _zz_io_mst_b_valid_3 = io_slv1_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_2) begin
      _zz_io_mst_b_valid_3 = io_slv2_b_valid;
    end
    if(when_AxiLiteCrossbar_l128_3) begin
      _zz_io_mst_b_valid_3 = io_slv3_b_valid;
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
    if(when_AxiLiteCrossbar_l128_3) begin
      _zz_io_mst_b_payload_resp = io_slv3_b_payload_resp;
    end
  end

  assign when_AxiLiteCrossbar_l128 = (_zz_io_slv0_b_ready == 3'b000);
  assign when_AxiLiteCrossbar_l128_1 = (_zz_io_slv0_b_ready == 3'b001);
  assign when_AxiLiteCrossbar_l128_2 = (_zz_io_slv0_b_ready == 3'b010);
  assign when_AxiLiteCrossbar_l128_3 = (_zz_io_slv0_b_ready == 3'b011);
  assign io_mst_b_valid = (_zz_io_mst_b_valid && (_zz_io_mst_b_valid_1 || _zz_io_mst_b_valid_3));
  assign io_mst_b_payload_resp = (_zz_io_mst_b_valid_1 ? 2'b11 : _zz_io_mst_b_payload_resp);
  assign when_AxiLiteCrossbar_l137 = ((_zz_io_mst_b_valid && io_mst_b_ready) && (_zz_io_mst_b_valid_1 || _zz_io_mst_b_valid_3));
  assign io_mst_ar_ready = ((_zz_io_mst_ar_ready && (! _zz_io_mst_ar_ready_1)) && (! _zz_io_mst_ar_ready_2));
  assign when_AxiLiteCrossbar_l159 = (((_zz_io_mst_ar_ready && (! _zz_io_mst_ar_ready_1)) && (! _zz_io_mst_ar_ready_2)) && io_mst_ar_valid);
  assign when_AxiInterconnect_l62_1 = (io_mst_ar_payload_addr <= 32'h00017fff);
  always @(*) begin
    if(when_AxiInterconnect_l62_1) begin
      _zz_io_mst_r_valid_1 = 3'b000;
    end else begin
      if(when_AxiInterconnect_l64_1) begin
        _zz_io_mst_r_valid_1 = 3'b001;
      end else begin
        if(when_AxiInterconnect_l66_1) begin
          _zz_io_mst_r_valid_1 = 3'b010;
        end else begin
          if(when_AxiInterconnect_l68_1) begin
            _zz_io_mst_r_valid_1 = 3'b011;
          end else begin
            _zz_io_mst_r_valid_1 = 3'b100;
          end
        end
      end
    end
  end

  assign when_AxiInterconnect_l64_1 = ((32'h20000000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h207fffff));
  assign when_AxiInterconnect_l66_1 = ((32'h40000000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h7fffffff));
  assign when_AxiInterconnect_l68_1 = ((32'h80000000 <= io_mst_ar_payload_addr) && (io_mst_ar_payload_addr <= 32'h8fffffff));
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
    if(when_AxiLiteCrossbar_l173_3) begin
      _zz_when_AxiLiteCrossbar_l179 = io_slv3_ar_ready;
    end
  end

  assign when_AxiLiteCrossbar_l173 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 3'b000));
  assign when_AxiLiteCrossbar_l173_1 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 3'b001));
  assign when_AxiLiteCrossbar_l173_2 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 3'b010));
  assign when_AxiLiteCrossbar_l173_3 = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 3'b011));
  assign when_AxiLiteCrossbar_l179 = (_zz_io_mst_ar_ready_2 && (_zz_io_mst_r_valid || _zz_when_AxiLiteCrossbar_l179));
  assign io_slv0_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 3'b000));
  assign io_slv0_ar_payload_addr = _zz_io_slv0_ar_payload_addr;
  assign io_slv0_ar_payload_prot = 3'b000;
  assign io_slv0_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv0_r_ready == 3'b000)) && io_mst_r_ready);
  assign io_slv1_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 3'b001));
  assign io_slv1_ar_payload_addr = _zz_io_slv0_ar_payload_addr;
  assign io_slv1_ar_payload_prot = 3'b000;
  assign io_slv1_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv0_r_ready == 3'b001)) && io_mst_r_ready);
  assign io_slv2_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 3'b010));
  assign io_slv2_ar_payload_addr = _zz_io_slv0_ar_payload_addr;
  assign io_slv2_ar_payload_prot = 3'b000;
  assign io_slv2_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv0_r_ready == 3'b010)) && io_mst_r_ready);
  assign io_slv3_ar_valid = (_zz_io_mst_ar_ready_2 && (_zz_io_slv0_ar_valid == 3'b011));
  assign io_slv3_ar_payload_addr = _zz_io_slv0_ar_payload_addr;
  assign io_slv3_ar_payload_prot = 3'b000;
  assign io_slv3_r_ready = (((! _zz_io_mst_ar_ready) && (_zz_io_slv0_r_ready == 3'b011)) && io_mst_r_ready);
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
    if(when_AxiLiteCrossbar_l202_3) begin
      _zz_io_mst_r_valid_2 = io_slv3_r_valid;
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
    if(when_AxiLiteCrossbar_l202_3) begin
      _zz_io_mst_r_payload_data = io_slv3_r_payload_data;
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
    if(when_AxiLiteCrossbar_l202_3) begin
      _zz_io_mst_r_payload_resp = io_slv3_r_payload_resp;
    end
  end

  assign when_AxiLiteCrossbar_l202 = (_zz_io_slv0_r_ready == 3'b000);
  assign when_AxiLiteCrossbar_l202_1 = (_zz_io_slv0_r_ready == 3'b001);
  assign when_AxiLiteCrossbar_l202_2 = (_zz_io_slv0_r_ready == 3'b010);
  assign when_AxiLiteCrossbar_l202_3 = (_zz_io_slv0_r_ready == 3'b011);
  assign io_mst_r_valid = ((! _zz_io_mst_ar_ready) && (_zz_io_mst_r_valid || _zz_io_mst_r_valid_2));
  assign io_mst_r_payload_data = (_zz_io_mst_r_valid ? 32'hdeadbeef : _zz_io_mst_r_payload_data);
  assign io_mst_r_payload_resp = (_zz_io_mst_r_valid ? 2'b11 : _zz_io_mst_r_payload_resp);
  assign when_AxiLiteCrossbar_l213 = (((! _zz_io_mst_ar_ready) && io_mst_r_ready) && (_zz_io_mst_r_valid || _zz_io_mst_r_valid_2));
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      when_AxiLiteCrossbar_l53 <= 1'b1;
      _zz_io_mst_b_valid <= 1'b0;
      _zz_io_slv0_b_ready <= 3'b000;
      _zz_io_mst_b_valid_1 <= 1'b0;
      _zz_when_AxiInterconnect_l62 <= 32'h0;
      _zz_io_slv0_w_payload_data <= 32'h0;
      _zz_io_slv0_w_payload_strb <= 4'b0000;
      _zz_when_AxiLiteCrossbar_l90 <= 1'b0;
      _zz_when_AxiLiteCrossbar_l90_1 <= 1'b0;
      _zz_io_slv0_aw_valid <= 1'b0;
      _zz_io_mst_ar_ready <= 1'b1;
      _zz_io_slv0_r_ready <= 3'b000;
      _zz_io_mst_r_valid <= 1'b0;
      _zz_io_mst_ar_ready_1 <= 1'b0;
      _zz_io_mst_ar_ready_2 <= 1'b0;
    end else begin
      if(when_AxiLiteCrossbar_l53) begin
        if(io_mst_aw_valid) begin
          _zz_when_AxiInterconnect_l62 <= io_mst_aw_payload_addr;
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
        _zz_io_slv0_b_ready <= _zz_io_mst_b_valid_2;
        _zz_io_mst_b_valid_1 <= (_zz_io_mst_b_valid_2 == 3'b100);
        _zz_when_AxiLiteCrossbar_l90 <= 1'b0;
        _zz_when_AxiLiteCrossbar_l90_1 <= 1'b0;
      end
      if(when_AxiLiteCrossbar_l103) begin
        _zz_io_slv0_aw_valid <= 1'b0;
        when_AxiLiteCrossbar_l53 <= 1'b0;
        _zz_io_mst_b_valid <= 1'b1;
      end
      if(when_AxiLiteCrossbar_l137) begin
        _zz_io_mst_b_valid <= 1'b0;
        when_AxiLiteCrossbar_l53 <= 1'b1;
      end
      if(when_AxiLiteCrossbar_l159) begin
        _zz_io_slv0_r_ready <= _zz_io_mst_r_valid_1;
        _zz_io_mst_r_valid <= (_zz_io_mst_r_valid_1 == 3'b100);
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
    end
  end

  always @(posedge clk) begin
    if(when_AxiLiteCrossbar_l90) begin
      _zz_io_slv0_aw_valid_1 <= _zz_io_mst_b_valid_2;
      _zz_io_slv0_aw_payload_addr <= _zz_when_AxiInterconnect_l62_1;
      _zz_io_slv0_w_payload_data_1 <= (_zz_when_AxiLiteCrossbar_l90_1 ? _zz_io_slv0_w_payload_data : io_mst_w_payload_data);
      _zz_io_slv0_w_payload_strb_1 <= (_zz_when_AxiLiteCrossbar_l90_1 ? _zz_io_slv0_w_payload_strb : io_mst_w_payload_strb);
    end
    if(when_AxiLiteCrossbar_l159) begin
      _zz_io_slv0_ar_valid <= _zz_io_mst_r_valid_1;
      _zz_io_slv0_ar_payload_addr <= io_mst_ar_payload_addr;
    end
  end


endmodule
