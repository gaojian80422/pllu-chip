// Barrier timeout 精确触发属性
// 属性 ID: BAR-L1
//
// 验证: io_errorTimeout 触发时 io_released 同步断言，且两者均为 sticky。
//
// 信号来源: rtl/gen/formal/BarrierTree.v
//   - clk, reset:          主时钟和复位
//   - io_arrive [3:0]:     PLLU 到达脉冲
//   - io_barrierMask [3:0]: 参与 barrier 的 PLLU 掩码
//   - io_released:          释放信号（releasedReg）
//   - io_errorTimeout:      超时错误信号（errorTimeoutReg）
//   - io_barrierReset:      barrier 复位信号
//
// 硬件实现细节（来自 BarrierTree.v）:
//   - timeoutCnt 是 17-bit 计数器，在 activeReg && !releasedReg && !allArrived 时递增
//   - 超时条件: timeoutCnt == 17'h1869f（即 99999，约 200µs@500MHz）
//   - 超时时: errorTimeoutReg <= 1'b1，releasedReg <= 1'b1（强制释放）
//
// 集成方式: 通过 barrier_tree.sby [files] 引入，使用 SV bind 指令关联到 BarrierTree。

`ifndef SYNTHESIS
module barrier_timeout_props (
    input wire       clk,
    input wire       reset,
    input wire [3:0] io_arrive,
    input wire [3:0] io_barrierMask,
    input wire       io_released,
    input wire       io_errorTimeout,
    input wire       io_barrierReset
);

`ifdef FORMAL

    reg f_past_valid;
    initial f_past_valid = 0;
    always @(posedge clk) f_past_valid <= 1;

    // BAR-L1a: errorTimeout 触发时 released 必须同时断言
    always @(posedge clk) begin
        if (f_past_valid && !reset && !io_barrierReset) begin
            if (io_errorTimeout) begin
                assert (io_released);
            end
        end
    end

    // BAR-L1b: errorTimeoutReg 是 sticky（只在 barrierReset 清零）
    always @(posedge clk) begin
        if (f_past_valid && !reset && !io_barrierReset && !$past(io_barrierReset)) begin
            if ($past(io_errorTimeout)) begin
                assert (io_errorTimeout);
            end
        end
    end

    // BAR-L1c: released sticky——released 一旦断言（非 barrierReset），保持断言
    always @(posedge clk) begin
        if (f_past_valid && !reset && !io_barrierReset && !$past(io_barrierReset)) begin
            if ($past(io_released)) begin
                assert (io_released);
            end
        end
    end

    // BAR-L1d: mask=0 时不应触发超时错误（allArrived 恒真）
    always @(posedge clk) begin
        if (f_past_valid && !reset) begin
            if (io_barrierMask == 4'b0000) begin
                assert (!io_errorTimeout);
            end
        end
    end

`endif // FORMAL

endmodule

// SV bind: 将属性模块实例化并连接到 BarrierTree 的所有实例
`ifdef FORMAL
bind BarrierTree barrier_timeout_props timeout_check (
    .clk          (clk),
    .reset        (reset),
    .io_arrive    (io_arrive),
    .io_barrierMask(io_barrierMask),
    .io_released  (io_released),
    .io_errorTimeout(io_errorTimeout),
    .io_barrierReset(io_barrierReset)
);
`endif
`endif // SYNTHESIS
