// L1Sram 时隙调度形式验证包装器
// 只保留 slotCounter + grant 逻辑, 去掉 SRAM 数据路径
// 断言与 L1Sram.scala 中的形式断言等价

`timescale 1ns/1ps

module L1TimeslotFormal (
  input  wire          clk,
  input  wire          reset,
  // 请求信号
  input  wire          io_macRdReq,
  input  wire          io_dmaReq,
  input  wire          io_dmaWr,
  input  wire          io_seqRdReq,
  input  wire          io_seqWrReq,
  input  wire          io_dbgRdReq,
  // grant 输出
  output wire          io_macGrant,
  output wire          io_dmaGrant,
  output wire          io_seqGrant,
  output wire          io_dbgGrant,
  // 时隙计数器
  output wire [2:0]    io_slotCounter
);

  // --- slotCounter: 自由运行 0-7 ---
  reg [2:0] slotCounter;
  always @(posedge clk or posedge reset) begin
    if (reset)
      slotCounter <= 3'b000;
    else
      slotCounter <= slotCounter + 3'b001;
  end
  assign io_slotCounter = slotCounter;

  // --- 时隙分类 ---
  wire macSlot   = (slotCounter == 3'd0) || (slotCounter == 3'd1) ||
                   (slotCounter == 3'd2) || (slotCounter == 3'd4);
  wire dmaWrSlot = (slotCounter == 3'd3) || (slotCounter == 3'd5);
  wire sharedSlot = (slotCounter == 3'd6);
  wire dbgSlot    = (slotCounter == 3'd7);

  // --- Grant 逻辑 (与 L1Sram.scala 完全一致) ---
  wire dmaInSharedSlot = sharedSlot && io_dmaReq;

  assign io_macGrant = macSlot && io_macRdReq;
  assign io_dmaGrant = (dmaWrSlot && io_dmaReq && io_dmaWr) || dmaInSharedSlot;
  assign io_seqGrant = sharedSlot && !io_dmaReq && (io_seqRdReq || io_seqWrReq);
  assign io_dbgGrant = dbgSlot && io_dbgRdReq;

  // --- 形式验证断言 ---
`ifdef FORMAL
  // 初始假设: 从复位开始
  reg f_past_valid;
  initial f_past_valid = 0;
  always @(posedge clk)
    f_past_valid <= 1;

  initial assume(reset);

  // 同一周期最多一个 grant
  wire [3:0] grant_sum = {3'b0, io_macGrant} + {3'b0, io_dmaGrant} +
                          {3'b0, io_seqGrant} + {3'b0, io_dbgGrant};
  always @(*) begin
    assert(grant_sum <= 4'd1);
  end

  // MAC grant 只在 MAC slots (0,1,2,4)
  always @(*) begin
    if (io_macGrant)
      assert(slotCounter == 3'd0 || slotCounter == 3'd1 ||
             slotCounter == 3'd2 || slotCounter == 3'd4);
  end

  // DMA grant 只在 DMA/shared slots (3,5,6)
  always @(*) begin
    if (io_dmaGrant)
      assert(slotCounter == 3'd3 || slotCounter == 3'd5 || slotCounter == 3'd6);
  end

  // Seq grant 只在 slot 6
  always @(*) begin
    if (io_seqGrant)
      assert(slotCounter == 3'd6);
  end

  // Debug grant 只在 slot 7
  always @(*) begin
    if (io_dbgGrant)
      assert(slotCounter == 3'd7);
  end

  // slotCounter <= 7 (3-bit 保证)
  always @(*) begin
    assert(slotCounter <= 3'd7);
  end
`endif

endmodule
