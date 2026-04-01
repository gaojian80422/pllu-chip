// Sequencer stall liveness 属性
// 属性 ID: SEQ-L1
//
// 验证: io_stalled (stallWait != 0) 在有限周期内释放。
// stallWait 是 3-bit 状态编码：
//   3'b000 = 无 stall
//   3'b001 = 等待 MAC
//   3'b010 = 等待 SYNC (computeDone)
//   3'b011 = 等待 VEC
//   3'b100 = 等待 LUT
//   3'b101 = 等待 DMA
//   3'b110 = 等待 REDUCE
//   3'b111 = 等待 BARRIER
//
// 信号来源: rtl/gen/formal/Sequencer.v
//   - clk, reset:      主时钟和复位
//   - io_stalled:      wire, 等于 (stallWait != 3'b000)
//   - io_stallType:    wire [2:0], stallWait 编码
//
// 策略: BMC 验证。连续 stall 超过 MAX_STALL_CYCLES 为 safety 违例。
// MAX_STALL_CYCLES = 600，覆盖 MAC(~512) + DMA(~256) 最慢路径。
//
// 集成方式: 通过 sequencer_fsm.sby [files] 引入，使用 SV bind 指令关联到 Sequencer。

`ifndef SYNTHESIS
module sequencer_liveness_props (
    input wire       clk,
    input wire       reset,
    input wire       io_stalled,   // Sequencer: assign io_stalled = isStalled
    input wire [2:0] io_stallType  // Sequencer: assign io_stallType = stallWait
);

`ifdef FORMAL

    parameter integer MAX_STALL_CYCLES = 600;

    reg [9:0] stall_counter;
    reg f_past_valid;

    initial begin
        stall_counter = 0;
        f_past_valid  = 0;
    end

    always @(posedge clk) f_past_valid <= 1;

    always @(posedge clk) begin
        if (reset) begin
            stall_counter <= 0;
        end else if (io_stalled) begin
            stall_counter <= stall_counter + 1;
        end else begin
            stall_counter <= 0;
        end
    end

    // SEQ-L1: stall 不超过 MAX_STALL_CYCLES 连续周期
    always @(posedge clk) begin
        if (f_past_valid && !reset) begin
            assert (stall_counter < MAX_STALL_CYCLES);
        end
    end

`endif // FORMAL

endmodule

// SV bind: 将属性模块实例化并连接到 Sequencer 的所有实例
`ifdef FORMAL
bind Sequencer sequencer_liveness_props liveness_check (
    .clk        (clk),
    .reset      (reset),
    .io_stalled (io_stalled),
    .io_stallType(io_stallType)
);
`endif
`endif // SYNTHESIS
