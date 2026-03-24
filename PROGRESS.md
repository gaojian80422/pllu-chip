# pllu-chip 项目进度

## 当前状态

**Qwen 0.5B E2E: 9 个 bug 修复，输出 "breadth" 重复，M-tile MAC 权重加载待调**

- 全量测试: 2123 tests (761 compiler + 1362 sim), 0 failed
- E2E 状态: 245 指令/层 (≤256 IRAM) → 24 层 HALT → 无 NaN → next=57221 ("breadth") 重复
- 进展: 从 "!!!!!" → "breadth breadth..."，模型在做真正推理

## 下一步

**P0: M-tile MAC 只算 element 0**

- L2 中每个 M-tile 只有 element 0 非零，说明 MAC 只产出 1/8 个输出
- 可能原因: M-tile 循环内权重 DMA 地址偏移错误，或权重未按 M-tile stride 递进
- 调试: 单步跟踪第一个 M-tile 循环的 DMA_REQ + MAC_START 参数

**P1: R14 16-bit 溢出**

- L2 output base = 0x780000/16 = 491520 超出 16-bit 寄存器范围
- 当前靠 Python 整数 + L2 地址 wrapping 凑巧工作
- 需要用 L2_STORE_V/L2_LOAD_V 的 imm 字段或分段寻址

## 待解决问题

- P0 M-tile MAC 输出: 仅 element 0 非零
- P1 R14 16-bit 溢出: L2 地址超出寄存器范围
- P2 FP16 溢出: 深层 VEC/MAC overflow

## 已完成

- **E2E 9 bug 修复**: compile_hf→新lowering, halt/nop, R3×3, R13/R14冲突, num_pllus=64, IRAM溢出, DMA direction, L2_STORE_V, readback L2_LOAD_V/DMA+SWAP 混合
- Chunk 1-4, 架构重构, Task 1-2, 精度验证 — 详见 git log
