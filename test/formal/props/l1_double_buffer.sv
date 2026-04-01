// L1 双缓冲隔离恒等属性（显式）
// 属性 ID: L1-S4
//
// 验证: MAC 读地址与 DMA 写地址的 bit[9] 始终相反，
//       即计算侧和 DMA 侧永远访问 SRAM 的不同半区（半区由 activeBuf 决定）。
//
// 硬件隔离机制（来自 rtl/gen/formal/PlluUnitFormal.v L1Sram 模块）:
//   MAC  读地址: _zz_sramAddr[9]     = io_macRdAddr[9] ^ activeBuf
//   DMA  读写地址: _zz_sramAddr_1[9] = io_dmaAddr[9]   ^ (!activeBuf)
//   Seq  读写地址: _zz_sramAddr_2[9] = io_seqAddr[9]   ^ activeBuf
//
// 可观测接口（L1Sram IO）:
//   - io_activeBuf:  output wire, activeBuf 当前值
//   - io_macRdAddr:  input  wire [9:0], MAC 读地址
//   - io_dmaAddr:    input  wire [9:0], DMA 读写地址
//   - io_macRdReq:   input  wire, MAC 读请求
//   - io_dmaReq:     input  wire, DMA 请求
//   - io_macGrant:   output wire, MAC grant
//   - io_dmaGrant:   output wire, DMA grant
//
// 集成方式: 通过 pllu_unit.sby [files] 引入，使用 SV bind 指令关联到 L1Sram。

`ifndef SYNTHESIS
module l1_double_buffer_props (
    input wire       clk,
    input wire       reset,
    input wire       io_activeBuf,   // L1Sram: 当前有效缓冲
    input wire [9:0] io_macRdAddr,   // L1Sram: MAC 读物理地址
    input wire [9:0] io_dmaAddr,     // L1Sram: DMA 读写物理地址
    input wire       io_macRdReq,    // L1Sram: MAC 读请求
    input wire       io_dmaReq,      // L1Sram: DMA 请求
    input wire       io_macGrant,    // L1Sram: MAC grant
    input wire       io_dmaGrant     // L1Sram: DMA grant
);

`ifdef FORMAL

    reg f_past_valid;
    initial f_past_valid = 0;
    always @(posedge clk) f_past_valid <= 1;

    // 计算实际 SRAM 地址 bit[9]（与 L1Sram 内部逻辑完全一致）
    wire mac_sram_bit9;
    wire dma_sram_bit9;
    assign mac_sram_bit9 = io_macRdAddr[9] ^ io_activeBuf;
    assign dma_sram_bit9 = io_dmaAddr[9]   ^ (~io_activeBuf);

    // L1-S4a: 当 MAC 和 DMA 同时发出请求时，实际 SRAM 行 bit[9] 互斥
    always @(posedge clk) begin
        if (f_past_valid && !reset) begin
            if (io_macRdReq && io_dmaReq) begin
                assert (mac_sram_bit9 != dma_sram_bit9);
            end
        end
    end

    // L1-S4b: grant 互斥（至多一个 grant 同时有效）
    always @(posedge clk) begin
        if (f_past_valid && !reset) begin
            assert (!(io_macGrant && io_dmaGrant));
        end
    end

    // L1-S4c: activeBuf 是合法的单 bit 值（0 或 1，非 X/Z）
    always @(posedge clk) begin
        if (f_past_valid && !reset) begin
            assert (io_activeBuf === 1'b0 || io_activeBuf === 1'b1);
        end
    end

`endif // FORMAL

endmodule

// SV bind: 将属性模块实例化并连接到 L1Sram 的所有实例
`ifdef FORMAL
bind L1Sram l1_double_buffer_props db_check (
    .clk        (clk),
    .reset      (reset),
    .io_activeBuf(io_activeBuf),
    .io_macRdAddr(io_macRdAddr),
    .io_dmaAddr  (io_dmaAddr),
    .io_macRdReq (io_macRdReq),
    .io_dmaReq   (io_dmaReq),
    .io_macGrant (io_macGrant),
    .io_dmaGrant (io_dmaGrant)
);
`endif
`endif // SYNTHESIS
