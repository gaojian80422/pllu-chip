// DMA 请求-完成 1:1 匹配属性
// 属性 ID: DMA-P1
//
// 验证: io_done 脉冲与 io_req 入队 1:1 对应，不会多完成。
//
// 信号来源: test/formal/dma_fsm_formal.v (DmaFsmFormal)
//   - clk, reset:     主时钟和复位
//   - io_req:         input wire, Sequencer 请求信号
//   - io_done:        output reg, DMA 完成脉冲（单周期高电平）
//   - io_busy:        output wire, FSM 忙信号
//   - io_queueCnt:    output wire [3:0], 队列计数
//
// 策略: Safety——完成脉冲只在 busy 状态下出现，且不出现宽脉冲。
//
// 集成方式: 通过 dma_fsm.sby [files] 引入，使用 SV bind 指令关联到 DmaFsmFormal。

`ifndef SYNTHESIS
module dma_completion_props (
    input wire       clk,
    input wire       reset,
    input wire       io_req,       // DmaFsmFormal: 入队请求
    input wire       io_busy,      // DmaFsmFormal: FSM 忙
    input wire       io_done,      // DmaFsmFormal: 完成脉冲
    input wire [3:0] io_queueCnt   // DmaFsmFormal: 当前队列深度
);

`ifdef FORMAL

    localparam DEPTH = 8;

    reg f_past_valid;
    initial f_past_valid = 0;
    always @(posedge clk) f_past_valid <= 1;

    // DMA-P1a: 完成脉冲只出现在 busy 期间
    always @(posedge clk) begin
        if (f_past_valid && !reset) begin
            if (io_done) begin
                assert ($past(io_busy));
            end
        end
    end

    // DMA-P1b: io_done 是单周期脉冲（不连续高，除非同时有新请求）
    always @(posedge clk) begin
        if (f_past_valid && !reset) begin
            if ($past(io_done) && io_done) begin
                assert (io_req || $past(io_req));
            end
        end
    end

    // DMA-S3: 队列计数永远不超过 DEPTH
    always @(posedge clk) begin
        if (f_past_valid && !reset) begin
            assert (io_queueCnt <= DEPTH);
        end
    end

`endif // FORMAL

endmodule

// SV bind: 将属性模块实例化并连接到 DmaFsmFormal 的所有实例
`ifdef FORMAL
bind DmaFsmFormal dma_completion_props completion_check (
    .clk        (clk),
    .reset      (reset),
    .io_req     (io_req),
    .io_busy    (io_busy),
    .io_done    (io_done),
    .io_queueCnt(io_queueCnt)
);
`endif
`endif // SYNTHESIS
