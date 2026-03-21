// Generator : SpinalHDL v1.12.0    git head : 1aa7d7b5732f11cca2dd83bacc2a4cb92ca8e5c9
// Component : SeqRegFile
// Git hash  : 9cfbc518144097384f803537f5ececbd9011be0c

`timescale 1ns/1ps

module SeqRegFile (
  input  wire [3:0]    io_raddr1,
  output wire [15:0]   io_rdata1,
  input  wire [3:0]    io_raddr2,
  output wire [15:0]   io_rdata2,
  input  wire [3:0]    io_raddr3,
  output wire [15:0]   io_rdata3,
  input  wire          io_wen,
  input  wire [3:0]    io_waddr,
  input  wire [15:0]   io_wdata,
  output wire [15:0]   io_debugRegs_0,
  output wire [15:0]   io_debugRegs_1,
  output wire [15:0]   io_debugRegs_2,
  output wire [15:0]   io_debugRegs_3,
  output wire [15:0]   io_debugRegs_4,
  output wire [15:0]   io_debugRegs_5,
  output wire [15:0]   io_debugRegs_6,
  output wire [15:0]   io_debugRegs_7,
  output wire [15:0]   io_debugRegs_8,
  output wire [15:0]   io_debugRegs_9,
  output wire [15:0]   io_debugRegs_10,
  output wire [15:0]   io_debugRegs_11,
  output wire [15:0]   io_debugRegs_12,
  output wire [15:0]   io_debugRegs_13,
  output wire [15:0]   io_debugRegs_14,
  output wire [15:0]   io_debugRegs_15,
  input  wire          clk,
  input  wire          reset
);

  reg        [15:0]   _zz_io_rdata1;
  reg        [15:0]   _zz_io_rdata2;
  reg        [15:0]   _zz_io_rdata3;
  reg        [15:0]   regs_0;
  reg        [15:0]   regs_1;
  reg        [15:0]   regs_2;
  reg        [15:0]   regs_3;
  reg        [15:0]   regs_4;
  reg        [15:0]   regs_5;
  reg        [15:0]   regs_6;
  reg        [15:0]   regs_7;
  reg        [15:0]   regs_8;
  reg        [15:0]   regs_9;
  reg        [15:0]   regs_10;
  reg        [15:0]   regs_11;
  reg        [15:0]   regs_12;
  reg        [15:0]   regs_13;
  reg        [15:0]   regs_14;
  reg        [15:0]   regs_15;
  wire                when_SeqRegFile_l27;
  wire       [15:0]   _zz_1;

  always @(*) begin
    case(io_raddr1)
      4'b0000 : _zz_io_rdata1 = regs_0;
      4'b0001 : _zz_io_rdata1 = regs_1;
      4'b0010 : _zz_io_rdata1 = regs_2;
      4'b0011 : _zz_io_rdata1 = regs_3;
      4'b0100 : _zz_io_rdata1 = regs_4;
      4'b0101 : _zz_io_rdata1 = regs_5;
      4'b0110 : _zz_io_rdata1 = regs_6;
      4'b0111 : _zz_io_rdata1 = regs_7;
      4'b1000 : _zz_io_rdata1 = regs_8;
      4'b1001 : _zz_io_rdata1 = regs_9;
      4'b1010 : _zz_io_rdata1 = regs_10;
      4'b1011 : _zz_io_rdata1 = regs_11;
      4'b1100 : _zz_io_rdata1 = regs_12;
      4'b1101 : _zz_io_rdata1 = regs_13;
      4'b1110 : _zz_io_rdata1 = regs_14;
      default : _zz_io_rdata1 = regs_15;
    endcase
  end

  always @(*) begin
    case(io_raddr2)
      4'b0000 : _zz_io_rdata2 = regs_0;
      4'b0001 : _zz_io_rdata2 = regs_1;
      4'b0010 : _zz_io_rdata2 = regs_2;
      4'b0011 : _zz_io_rdata2 = regs_3;
      4'b0100 : _zz_io_rdata2 = regs_4;
      4'b0101 : _zz_io_rdata2 = regs_5;
      4'b0110 : _zz_io_rdata2 = regs_6;
      4'b0111 : _zz_io_rdata2 = regs_7;
      4'b1000 : _zz_io_rdata2 = regs_8;
      4'b1001 : _zz_io_rdata2 = regs_9;
      4'b1010 : _zz_io_rdata2 = regs_10;
      4'b1011 : _zz_io_rdata2 = regs_11;
      4'b1100 : _zz_io_rdata2 = regs_12;
      4'b1101 : _zz_io_rdata2 = regs_13;
      4'b1110 : _zz_io_rdata2 = regs_14;
      default : _zz_io_rdata2 = regs_15;
    endcase
  end

  always @(*) begin
    case(io_raddr3)
      4'b0000 : _zz_io_rdata3 = regs_0;
      4'b0001 : _zz_io_rdata3 = regs_1;
      4'b0010 : _zz_io_rdata3 = regs_2;
      4'b0011 : _zz_io_rdata3 = regs_3;
      4'b0100 : _zz_io_rdata3 = regs_4;
      4'b0101 : _zz_io_rdata3 = regs_5;
      4'b0110 : _zz_io_rdata3 = regs_6;
      4'b0111 : _zz_io_rdata3 = regs_7;
      4'b1000 : _zz_io_rdata3 = regs_8;
      4'b1001 : _zz_io_rdata3 = regs_9;
      4'b1010 : _zz_io_rdata3 = regs_10;
      4'b1011 : _zz_io_rdata3 = regs_11;
      4'b1100 : _zz_io_rdata3 = regs_12;
      4'b1101 : _zz_io_rdata3 = regs_13;
      4'b1110 : _zz_io_rdata3 = regs_14;
      default : _zz_io_rdata3 = regs_15;
    endcase
  end

  assign io_rdata1 = ((io_raddr1 == 4'b0000) ? 16'h0 : _zz_io_rdata1);
  assign io_rdata2 = ((io_raddr2 == 4'b0000) ? 16'h0 : _zz_io_rdata2);
  assign io_rdata3 = ((io_raddr3 == 4'b0000) ? 16'h0 : _zz_io_rdata3);
  assign when_SeqRegFile_l27 = (io_wen && (io_waddr != 4'b0000));
  assign _zz_1 = ({15'd0,1'b1} <<< io_waddr);
  assign io_debugRegs_0 = regs_0;
  assign io_debugRegs_1 = regs_1;
  assign io_debugRegs_2 = regs_2;
  assign io_debugRegs_3 = regs_3;
  assign io_debugRegs_4 = regs_4;
  assign io_debugRegs_5 = regs_5;
  assign io_debugRegs_6 = regs_6;
  assign io_debugRegs_7 = regs_7;
  assign io_debugRegs_8 = regs_8;
  assign io_debugRegs_9 = regs_9;
  assign io_debugRegs_10 = regs_10;
  assign io_debugRegs_11 = regs_11;
  assign io_debugRegs_12 = regs_12;
  assign io_debugRegs_13 = regs_13;
  assign io_debugRegs_14 = regs_14;
  assign io_debugRegs_15 = regs_15;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      regs_0 <= 16'h0;
      regs_1 <= 16'h0;
      regs_2 <= 16'h0;
      regs_3 <= 16'h0;
      regs_4 <= 16'h0;
      regs_5 <= 16'h0;
      regs_6 <= 16'h0;
      regs_7 <= 16'h0;
      regs_8 <= 16'h0;
      regs_9 <= 16'h0;
      regs_10 <= 16'h0;
      regs_11 <= 16'h0;
      regs_12 <= 16'h0;
      regs_13 <= 16'h0;
      regs_14 <= 16'h0;
      regs_15 <= 16'h0;
    end else begin
      if(when_SeqRegFile_l27) begin
        if(_zz_1[0]) begin
          regs_0 <= io_wdata;
        end
        if(_zz_1[1]) begin
          regs_1 <= io_wdata;
        end
        if(_zz_1[2]) begin
          regs_2 <= io_wdata;
        end
        if(_zz_1[3]) begin
          regs_3 <= io_wdata;
        end
        if(_zz_1[4]) begin
          regs_4 <= io_wdata;
        end
        if(_zz_1[5]) begin
          regs_5 <= io_wdata;
        end
        if(_zz_1[6]) begin
          regs_6 <= io_wdata;
        end
        if(_zz_1[7]) begin
          regs_7 <= io_wdata;
        end
        if(_zz_1[8]) begin
          regs_8 <= io_wdata;
        end
        if(_zz_1[9]) begin
          regs_9 <= io_wdata;
        end
        if(_zz_1[10]) begin
          regs_10 <= io_wdata;
        end
        if(_zz_1[11]) begin
          regs_11 <= io_wdata;
        end
        if(_zz_1[12]) begin
          regs_12 <= io_wdata;
        end
        if(_zz_1[13]) begin
          regs_13 <= io_wdata;
        end
        if(_zz_1[14]) begin
          regs_14 <= io_wdata;
        end
        if(_zz_1[15]) begin
          regs_15 <= io_wdata;
        end
      end
    end
  end


endmodule
