// external/litedram/build/litedram_core.v
// LiteDRAM 行为模型 — 简化AXI4内存控制器（1KB）
//
// 此文件为cocotb测试使用的行为模型，替代由Migen生成的实际LiteDRAM核。
// 实现简化AXI4协议：独立写通道（AW+W→B）和读通道（AR→R）。
// 内存大小: 256×32位 = 1KB，地址[9:2]作为字索引。

`timescale 1ns/1ps

module LiteDramBlackBox (
    input         clk,
    input         rst,

    // AXI4写地址通道
    input         axi_awvalid,
    output reg    axi_awready,
    input  [31:0] axi_awaddr,

    // AXI4写数据通道
    input         axi_wvalid,
    output reg    axi_wready,
    input  [31:0] axi_wdata,
    input  [ 3:0] axi_wstrb,

    // AXI4写响应通道
    output reg    axi_bvalid,
    input         axi_bready,

    // AXI4读地址通道
    input         axi_arvalid,
    output reg    axi_arready,
    input  [31:0] axi_araddr,

    // AXI4读数据通道
    output reg    axi_rvalid,
    input         axi_rready,
    output reg [31:0] axi_rdata
);

    // 1KB内存: 256个32位字
    reg [31:0] mem [0:255];

    // 写状态机
    // 状态: IDLE→AW_WAIT/W_WAIT→WRITE→B_RESP
    localparam WR_IDLE   = 2'd0;
    localparam WR_ACTIVE = 2'd1;  // 等待AW和W都到达
    localparam WR_RESP   = 2'd2;

    reg [1:0]  wr_state;
    reg [31:0] wr_addr_reg;
    reg [31:0] wr_data_reg;
    reg [ 3:0] wr_strb_reg;
    reg        wr_addr_valid;  // AW已捕获
    reg        wr_data_valid;  // W已捕获

    // 读状态机
    localparam RD_IDLE = 2'd0;
    localparam RD_DATA = 2'd1;

    reg [1:0]  rd_state;

    integer i;

    // 写通道状态机
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_state      <= WR_IDLE;
            axi_awready   <= 1'b1;
            axi_wready    <= 1'b1;
            axi_bvalid    <= 1'b0;
            wr_addr_valid <= 1'b0;
            wr_data_valid <= 1'b0;
            wr_addr_reg   <= 32'b0;
            wr_data_reg   <= 32'b0;
            wr_strb_reg   <= 4'b0;
        end else begin
            case (wr_state)
                WR_IDLE: begin
                    axi_bvalid <= 1'b0;
                    // 接受AW
                    if (axi_awvalid && axi_awready) begin
                        wr_addr_reg   <= axi_awaddr;
                        wr_addr_valid <= 1'b1;
                        axi_awready   <= 1'b0;
                    end
                    // 接受W
                    if (axi_wvalid && axi_wready) begin
                        wr_data_reg   <= axi_wdata;
                        wr_strb_reg   <= axi_wstrb;
                        wr_data_valid <= 1'b1;
                        axi_wready    <= 1'b0;
                    end
                    // 两者都到达则执行写操作
                    if ((wr_addr_valid || (axi_awvalid && axi_awready)) &&
                        (wr_data_valid || (axi_wvalid  && axi_wready))) begin
                        wr_state <= WR_RESP;
                    end
                end

                WR_RESP: begin
                    // 执行字节使能写入
                    if (wr_strb_reg[0]) mem[wr_addr_reg[9:2]][ 7: 0] <= wr_data_reg[ 7: 0];
                    if (wr_strb_reg[1]) mem[wr_addr_reg[9:2]][15: 8] <= wr_data_reg[15: 8];
                    if (wr_strb_reg[2]) mem[wr_addr_reg[9:2]][23:16] <= wr_data_reg[23:16];
                    if (wr_strb_reg[3]) mem[wr_addr_reg[9:2]][31:24] <= wr_data_reg[31:24];
                    axi_bvalid    <= 1'b1;
                    wr_addr_valid <= 1'b0;
                    wr_data_valid <= 1'b0;
                    wr_state      <= WR_IDLE;
                    // 重新接受新事务
                    axi_awready <= 1'b1;
                    axi_wready  <= 1'b1;
                end

                default: wr_state <= WR_IDLE;
            endcase

            // B通道握手：主端接受响应后清除bvalid
            if (axi_bvalid && axi_bready) begin
                axi_bvalid <= 1'b0;
            end
        end
    end

    // 读通道状态机
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rd_state     <= RD_IDLE;
            axi_arready  <= 1'b1;
            axi_rvalid   <= 1'b0;
            axi_rdata    <= 32'b0;
        end else begin
            case (rd_state)
                RD_IDLE: begin
                    axi_rvalid <= 1'b0;
                    if (axi_arvalid && axi_arready) begin
                        axi_arready <= 1'b0;
                        axi_rdata   <= mem[axi_araddr[9:2]];
                        axi_rvalid  <= 1'b1;
                        rd_state    <= RD_DATA;
                    end
                end

                RD_DATA: begin
                    if (axi_rvalid && axi_rready) begin
                        axi_rvalid  <= 1'b0;
                        axi_arready <= 1'b1;
                        rd_state    <= RD_IDLE;
                    end
                end

                default: rd_state <= RD_IDLE;
            endcase
        end
    end

    // 内存初始化（仿真用）
    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'h0;
    end

endmodule
