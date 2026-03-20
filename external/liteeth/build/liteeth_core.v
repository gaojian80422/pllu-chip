// external/liteeth/build/liteeth_core.v
// LiteEth 行为模型 — 简化AXI-Lite MMIO以太网控制器
//
// 此文件为cocotb测试使用的行为模型，替代由Migen生成的实际LiteEth核。
// 实现AXI-Lite MMIO寄存器文件 + 内部环回功能 + IRQ输出。
//
// 寄存器映射（AXI-Lite，12位地址）:
//   0x000 CTRL      (RW) — [0]=rx_irq_en, [1]=tx_irq_en, [2]=loopback_en
//   0x004 TX_DATA   (W)  — 写入触发TX，数据存入TX缓冲
//   0x008 RX_DATA   (R)  — 读取RX缓冲数据（loopback模式从TX拷贝）
//   0x00C STATUS    (R)  — [0]=rx_valid, [1]=tx_ready
//   0x010 IRQ_CTRL  (RW) — [0]=手动置位rx_irq, [1]=手动置位tx_irq（测试用）
//   0x014 IRQ_CLR   (W)  — [0]=清除rx_irq, [1]=清除tx_irq

`timescale 1ns/1ps

module LiteEthBlackBox (
    input         clk,
    input         rst,

    // AXI-Lite写地址通道
    input         axi_awvalid,
    output reg    axi_awready,
    input  [11:0] axi_awaddr,

    // AXI-Lite写数据通道
    input         axi_wvalid,
    output reg    axi_wready,
    input  [31:0] axi_wdata,
    input  [ 3:0] axi_wstrb,

    // AXI-Lite写响应通道
    output reg    axi_bvalid,
    input         axi_bready,

    // AXI-Lite读地址通道
    input         axi_arvalid,
    output reg    axi_arready,
    input  [11:0] axi_araddr,

    // AXI-Lite读数据通道
    output reg    axi_rvalid,
    input         axi_rready,
    output reg [31:0] axi_rdata,

    // 中断输出
    output        irq_rx,
    output        irq_tx
);

    // 内部寄存器
    reg [31:0] reg_ctrl;      // 0x000: [0]=rx_irq_en, [1]=tx_irq_en, [2]=loopback_en
    reg [31:0] reg_tx_data;   // 0x004: TX数据缓冲
    reg [31:0] reg_rx_data;   // 0x008: RX数据缓冲
    reg        rx_valid;      // RX有效标志（loopback写TX后置位）
    reg        irq_rx_r;      // RX中断寄存器
    reg        irq_tx_r;      // TX中断寄存器

    assign irq_rx = irq_rx_r;
    assign irq_tx = irq_tx_r;

    // 写状态机
    reg [1:0] wr_state;
    reg [11:0] wr_addr_reg;
    reg [31:0] wr_data_reg;
    reg [ 3:0] wr_strb_reg;
    reg        wr_addr_valid;
    reg        wr_data_valid;

    localparam WR_IDLE = 2'd0;
    localparam WR_RESP = 2'd1;

    // 读状态机
    reg [1:0] rd_state;
    localparam RD_IDLE = 2'd0;
    localparam RD_DATA = 2'd1;

    // -------------------------------------------------------------------------
    // 写通道
    // -------------------------------------------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_state      <= WR_IDLE;
            axi_awready   <= 1'b1;
            axi_wready    <= 1'b1;
            axi_bvalid    <= 1'b0;
            wr_addr_valid <= 1'b0;
            wr_data_valid <= 1'b0;
            wr_addr_reg   <= 12'b0;
            wr_data_reg   <= 32'b0;
            wr_strb_reg   <= 4'b0;
            reg_ctrl      <= 32'b0;
            reg_tx_data   <= 32'b0;
            reg_rx_data   <= 32'b0;
            rx_valid      <= 1'b0;
            irq_rx_r      <= 1'b0;
            irq_tx_r      <= 1'b0;
        end else begin
            // B通道握手清除
            if (axi_bvalid && axi_bready)
                axi_bvalid <= 1'b0;

            case (wr_state)
                WR_IDLE: begin
                    if (axi_awvalid && axi_awready) begin
                        wr_addr_reg   <= axi_awaddr;
                        wr_addr_valid <= 1'b1;
                        axi_awready   <= 1'b0;
                    end
                    if (axi_wvalid && axi_wready) begin
                        wr_data_reg   <= axi_wdata;
                        wr_strb_reg   <= axi_wstrb;
                        wr_data_valid <= 1'b1;
                        axi_wready    <= 1'b0;
                    end
                    if ((wr_addr_valid || (axi_awvalid && axi_awready)) &&
                        (wr_data_valid || (axi_wvalid  && axi_wready))) begin
                        wr_state <= WR_RESP;
                    end
                end

                WR_RESP: begin
                    // 寄存器写入逻辑
                    case (wr_addr_reg)
                        12'h000: begin  // CTRL
                            if (wr_strb_reg[0]) reg_ctrl[ 7: 0] <= wr_data_reg[ 7: 0];
                            if (wr_strb_reg[1]) reg_ctrl[15: 8] <= wr_data_reg[15: 8];
                        end
                        12'h004: begin  // TX_DATA — 写入触发TX（loopback模式同步到RX）
                            reg_tx_data <= wr_data_reg;
                            if (reg_ctrl[2]) begin  // loopback_en
                                reg_rx_data <= wr_data_reg;
                                rx_valid    <= 1'b1;
                                // loopback触发RX中断（若使能）
                                if (reg_ctrl[0]) irq_rx_r <= 1'b1;
                            end
                            // TX中断（若使能）
                            if (reg_ctrl[1]) irq_tx_r <= 1'b1;
                        end
                        12'h010: begin  // IRQ_CTRL — 手动置位中断（测试用）
                            if (wr_data_reg[0]) irq_rx_r <= 1'b1;
                            if (wr_data_reg[1]) irq_tx_r <= 1'b1;
                        end
                        12'h014: begin  // IRQ_CLR — 清除中断
                            if (wr_data_reg[0]) irq_rx_r <= 1'b0;
                            if (wr_data_reg[1]) irq_tx_r <= 1'b0;
                        end
                        default: ;
                    endcase
                    axi_bvalid    <= 1'b1;
                    wr_addr_valid <= 1'b0;
                    wr_data_valid <= 1'b0;
                    wr_state      <= WR_IDLE;
                    axi_awready   <= 1'b1;
                    axi_wready    <= 1'b1;
                end

                default: wr_state <= WR_IDLE;
            endcase

            // RX数据被读取后清除rx_valid
            if (rd_state == RD_DATA && axi_rvalid && axi_rready) begin
                if (axi_araddr == 12'h008)  // RX_DATA读取
                    rx_valid <= 1'b0;
            end
        end
    end

    // -------------------------------------------------------------------------
    // 读通道
    // -------------------------------------------------------------------------
    reg [11:0] ar_addr_hold;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rd_state    <= RD_IDLE;
            axi_arready <= 1'b1;
            axi_rvalid  <= 1'b0;
            axi_rdata   <= 32'b0;
            ar_addr_hold <= 12'b0;
        end else begin
            case (rd_state)
                RD_IDLE: begin
                    axi_rvalid <= 1'b0;
                    if (axi_arvalid && axi_arready) begin
                        axi_arready  <= 1'b0;
                        ar_addr_hold <= axi_araddr;
                        // 寄存器读取
                        case (axi_araddr)
                            12'h000: axi_rdata <= reg_ctrl;
                            12'h004: axi_rdata <= reg_tx_data;
                            12'h008: axi_rdata <= reg_rx_data;
                            12'h00C: axi_rdata <= {30'b0, 1'b1, rx_valid};  // STATUS: tx_ready=1, rx_valid
                            12'h010: axi_rdata <= {30'b0, irq_tx_r, irq_rx_r};
                            default: axi_rdata <= 32'hDEAD_BEEF;
                        endcase
                        axi_rvalid <= 1'b1;
                        rd_state   <= RD_DATA;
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

endmodule
