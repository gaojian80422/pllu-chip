// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : AxiLite4SimpleArbiter
// Git hash  : bedfae7549fc6939b4891f5c382f73aa3d3c8402

`timescale 1ns/1ps

module AxiLite4SimpleArbiter (
  input  wire          io_ibus_aw_valid,
  output wire          io_ibus_aw_ready,
  input  wire [31:0]   io_ibus_aw_payload_addr,
  input  wire [2:0]    io_ibus_aw_payload_prot,
  input  wire          io_ibus_w_valid,
  output wire          io_ibus_w_ready,
  input  wire [31:0]   io_ibus_w_payload_data,
  input  wire [3:0]    io_ibus_w_payload_strb,
  output wire          io_ibus_b_valid,
  input  wire          io_ibus_b_ready,
  output wire [1:0]    io_ibus_b_payload_resp,
  input  wire          io_ibus_ar_valid,
  output reg           io_ibus_ar_ready,
  input  wire [31:0]   io_ibus_ar_payload_addr,
  input  wire [2:0]    io_ibus_ar_payload_prot,
  output reg           io_ibus_r_valid,
  input  wire          io_ibus_r_ready,
  output reg  [31:0]   io_ibus_r_payload_data,
  output reg  [1:0]    io_ibus_r_payload_resp,
  input  wire          io_dbus_aw_valid,
  output reg           io_dbus_aw_ready,
  input  wire [31:0]   io_dbus_aw_payload_addr,
  input  wire [2:0]    io_dbus_aw_payload_prot,
  input  wire          io_dbus_w_valid,
  output reg           io_dbus_w_ready,
  input  wire [31:0]   io_dbus_w_payload_data,
  input  wire [3:0]    io_dbus_w_payload_strb,
  output reg           io_dbus_b_valid,
  input  wire          io_dbus_b_ready,
  output reg  [1:0]    io_dbus_b_payload_resp,
  input  wire          io_dbus_ar_valid,
  output reg           io_dbus_ar_ready,
  input  wire [31:0]   io_dbus_ar_payload_addr,
  input  wire [2:0]    io_dbus_ar_payload_prot,
  output reg           io_dbus_r_valid,
  input  wire          io_dbus_r_ready,
  output reg  [31:0]   io_dbus_r_payload_data,
  output reg  [1:0]    io_dbus_r_payload_resp,
  output reg           io_out_aw_valid,
  input  wire          io_out_aw_ready,
  output reg  [31:0]   io_out_aw_payload_addr,
  output reg  [2:0]    io_out_aw_payload_prot,
  output reg           io_out_w_valid,
  input  wire          io_out_w_ready,
  output reg  [31:0]   io_out_w_payload_data,
  output reg  [3:0]    io_out_w_payload_strb,
  input  wire          io_out_b_valid,
  output reg           io_out_b_ready,
  input  wire [1:0]    io_out_b_payload_resp,
  output reg           io_out_ar_valid,
  input  wire          io_out_ar_ready,
  output reg  [31:0]   io_out_ar_payload_addr,
  output reg  [2:0]    io_out_ar_payload_prot,
  input  wire          io_out_r_valid,
  output reg           io_out_r_ready,
  input  wire [31:0]   io_out_r_payload_data,
  input  wire [1:0]    io_out_r_payload_resp,
  input  wire          clk,
  input  wire          reset
);
  localparam State_IDLE = 2'd0;
  localparam State_DBUS_WR = 2'd1;
  localparam State_DBUS_RD = 2'd2;
  localparam State_IBUS_RD = 2'd3;

  reg        [1:0]    state_1;
  reg        [2:0]    fairCnt;
  wire                dbusWantRead;
  wire                forceFair;
  wire                when_AxiLite4SimpleArbiter_l115;
  wire                when_AxiLite4SimpleArbiter_l125;
  wire                when_AxiLite4SimpleArbiter_l135;
  wire                when_AxiLite4SimpleArbiter_l145;
  wire                when_AxiLite4SimpleArbiter_l171;
  wire                when_AxiLite4SimpleArbiter_l184;
  wire                when_AxiLite4SimpleArbiter_l197;
  `ifndef SYNTHESIS
  reg [55:0] state_1_string;
  `endif


  `ifndef SYNTHESIS
  always @(*) begin
    case(state_1)
      State_IDLE : state_1_string = "IDLE   ";
      State_DBUS_WR : state_1_string = "DBUS_WR";
      State_DBUS_RD : state_1_string = "DBUS_RD";
      State_IBUS_RD : state_1_string = "IBUS_RD";
      default : state_1_string = "???????";
    endcase
  end
  `endif

  always @(*) begin
    io_ibus_ar_ready = 1'b0;
    case(state_1)
      State_IDLE : begin
        if(forceFair) begin
          if(when_AxiLite4SimpleArbiter_l115) begin
            io_ibus_ar_ready = 1'b1;
          end
        end else begin
          if(!io_dbus_aw_valid) begin
            if(!dbusWantRead) begin
              if(io_ibus_ar_valid) begin
                if(when_AxiLite4SimpleArbiter_l145) begin
                  io_ibus_ar_ready = 1'b1;
                end
              end
            end
          end
        end
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_ibus_r_valid = 1'b0;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
        io_ibus_r_valid = io_out_r_valid;
      end
    endcase
  end

  always @(*) begin
    io_ibus_r_payload_data = 32'h0;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
        io_ibus_r_payload_data = io_out_r_payload_data;
      end
    endcase
  end

  always @(*) begin
    io_ibus_r_payload_resp = 2'b00;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
        io_ibus_r_payload_resp = io_out_r_payload_resp;
      end
    endcase
  end

  assign io_ibus_aw_ready = 1'b0;
  assign io_ibus_w_ready = 1'b0;
  assign io_ibus_b_valid = 1'b0;
  assign io_ibus_b_payload_resp = 2'b00;
  always @(*) begin
    io_dbus_aw_ready = 1'b0;
    case(state_1)
      State_IDLE : begin
        if(!forceFair) begin
          if(io_dbus_aw_valid) begin
            if(when_AxiLite4SimpleArbiter_l125) begin
              io_dbus_aw_ready = 1'b1;
            end
          end
        end
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_dbus_w_ready = 1'b0;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
        io_dbus_w_ready = io_out_w_ready;
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_dbus_b_valid = 1'b0;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
        io_dbus_b_valid = io_out_b_valid;
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_dbus_b_payload_resp = 2'b00;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
        io_dbus_b_payload_resp = io_out_b_payload_resp;
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_dbus_ar_ready = 1'b0;
    case(state_1)
      State_IDLE : begin
        if(!forceFair) begin
          if(!io_dbus_aw_valid) begin
            if(dbusWantRead) begin
              if(when_AxiLite4SimpleArbiter_l135) begin
                io_dbus_ar_ready = 1'b1;
              end
            end
          end
        end
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_dbus_r_valid = 1'b0;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
        io_dbus_r_valid = io_out_r_valid;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_dbus_r_payload_data = 32'h0;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
        io_dbus_r_payload_data = io_out_r_payload_data;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_dbus_r_payload_resp = 2'b00;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
        io_dbus_r_payload_resp = io_out_r_payload_resp;
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_aw_valid = 1'b0;
    case(state_1)
      State_IDLE : begin
        if(!forceFair) begin
          if(io_dbus_aw_valid) begin
            if(when_AxiLite4SimpleArbiter_l125) begin
              io_out_aw_valid = 1'b1;
            end
          end
        end
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_aw_payload_addr = 32'h0;
    case(state_1)
      State_IDLE : begin
        if(!forceFair) begin
          if(io_dbus_aw_valid) begin
            if(when_AxiLite4SimpleArbiter_l125) begin
              io_out_aw_payload_addr = io_dbus_aw_payload_addr;
            end
          end
        end
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_aw_payload_prot = 3'b000;
    case(state_1)
      State_IDLE : begin
        if(!forceFair) begin
          if(io_dbus_aw_valid) begin
            if(when_AxiLite4SimpleArbiter_l125) begin
              io_out_aw_payload_prot = io_dbus_aw_payload_prot;
            end
          end
        end
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_w_valid = 1'b0;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
        io_out_w_valid = io_dbus_w_valid;
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_w_payload_data = 32'h0;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
        io_out_w_payload_data = io_dbus_w_payload_data;
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_w_payload_strb = 4'b0000;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
        io_out_w_payload_strb = io_dbus_w_payload_strb;
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_b_ready = 1'b0;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
        io_out_b_ready = io_dbus_b_ready;
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_ar_valid = 1'b0;
    case(state_1)
      State_IDLE : begin
        if(forceFair) begin
          if(when_AxiLite4SimpleArbiter_l115) begin
            io_out_ar_valid = 1'b1;
          end
        end else begin
          if(!io_dbus_aw_valid) begin
            if(dbusWantRead) begin
              if(when_AxiLite4SimpleArbiter_l135) begin
                io_out_ar_valid = 1'b1;
              end
            end else begin
              if(io_ibus_ar_valid) begin
                if(when_AxiLite4SimpleArbiter_l145) begin
                  io_out_ar_valid = 1'b1;
                end
              end
            end
          end
        end
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_ar_payload_addr = 32'h0;
    case(state_1)
      State_IDLE : begin
        if(forceFair) begin
          if(when_AxiLite4SimpleArbiter_l115) begin
            io_out_ar_payload_addr = io_ibus_ar_payload_addr;
          end
        end else begin
          if(!io_dbus_aw_valid) begin
            if(dbusWantRead) begin
              if(when_AxiLite4SimpleArbiter_l135) begin
                io_out_ar_payload_addr = io_dbus_ar_payload_addr;
              end
            end else begin
              if(io_ibus_ar_valid) begin
                if(when_AxiLite4SimpleArbiter_l145) begin
                  io_out_ar_payload_addr = io_ibus_ar_payload_addr;
                end
              end
            end
          end
        end
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_ar_payload_prot = 3'b000;
    case(state_1)
      State_IDLE : begin
        if(forceFair) begin
          if(when_AxiLite4SimpleArbiter_l115) begin
            io_out_ar_payload_prot = io_ibus_ar_payload_prot;
          end
        end else begin
          if(!io_dbus_aw_valid) begin
            if(dbusWantRead) begin
              if(when_AxiLite4SimpleArbiter_l135) begin
                io_out_ar_payload_prot = io_dbus_ar_payload_prot;
              end
            end else begin
              if(io_ibus_ar_valid) begin
                if(when_AxiLite4SimpleArbiter_l145) begin
                  io_out_ar_payload_prot = io_ibus_ar_payload_prot;
                end
              end
            end
          end
        end
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
      end
      default : begin
      end
    endcase
  end

  always @(*) begin
    io_out_r_ready = 1'b0;
    case(state_1)
      State_IDLE : begin
      end
      State_DBUS_WR : begin
      end
      State_DBUS_RD : begin
        io_out_r_ready = io_dbus_r_ready;
      end
      default : begin
        io_out_r_ready = io_ibus_r_ready;
      end
    endcase
  end

  assign dbusWantRead = (io_dbus_ar_valid && (! io_dbus_aw_valid));
  assign forceFair = ((3'b100 <= fairCnt) && io_ibus_ar_valid);
  assign when_AxiLite4SimpleArbiter_l115 = (io_ibus_ar_valid && io_out_ar_ready);
  assign when_AxiLite4SimpleArbiter_l125 = (io_dbus_aw_valid && io_out_aw_ready);
  assign when_AxiLite4SimpleArbiter_l135 = (io_dbus_ar_valid && io_out_ar_ready);
  assign when_AxiLite4SimpleArbiter_l145 = (io_ibus_ar_valid && io_out_ar_ready);
  assign when_AxiLite4SimpleArbiter_l171 = (io_out_b_valid && io_dbus_b_ready);
  assign when_AxiLite4SimpleArbiter_l184 = (io_out_r_valid && io_dbus_r_ready);
  assign when_AxiLite4SimpleArbiter_l197 = (io_out_r_valid && io_ibus_r_ready);
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      state_1 <= State_IDLE;
      fairCnt <= 3'b000;
    end else begin
      case(state_1)
        State_IDLE : begin
          if(forceFair) begin
            if(when_AxiLite4SimpleArbiter_l115) begin
              state_1 <= State_IBUS_RD;
              fairCnt <= 3'b000;
            end
          end else begin
            if(io_dbus_aw_valid) begin
              if(when_AxiLite4SimpleArbiter_l125) begin
                state_1 <= State_DBUS_WR;
                fairCnt <= (fairCnt + 3'b001);
              end
            end else begin
              if(dbusWantRead) begin
                if(when_AxiLite4SimpleArbiter_l135) begin
                  state_1 <= State_DBUS_RD;
                  fairCnt <= (fairCnt + 3'b001);
                end
              end else begin
                if(io_ibus_ar_valid) begin
                  if(when_AxiLite4SimpleArbiter_l145) begin
                    state_1 <= State_IBUS_RD;
                    fairCnt <= 3'b000;
                  end
                end
              end
            end
          end
        end
        State_DBUS_WR : begin
          if(when_AxiLite4SimpleArbiter_l171) begin
            state_1 <= State_IDLE;
          end
        end
        State_DBUS_RD : begin
          if(when_AxiLite4SimpleArbiter_l184) begin
            state_1 <= State_IDLE;
          end
        end
        default : begin
          if(when_AxiLite4SimpleArbiter_l197) begin
            state_1 <= State_IDLE;
          end
        end
      endcase
    end
  end


endmodule
