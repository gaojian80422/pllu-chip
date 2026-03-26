# pllu-chip 项目进度

## 当前状态

**Qwen 0.5B E2E 首 token 正确，IRAM 压缩进行中**

- 输入 "Hello" → 输出 ","，与 HF 参考完全一致
- IRAM 1024 扩容 + CALL/RET 子程序指令已落地
- 子程序提取 + DMA 批量化: 3175 → 2001 条（压缩 37%）
- 目标 ≤1024，剩余 977 条待优化

## 下一步

**P0: IRAM ≤1024 达标**

当前 2001 条指令，主要消耗:
- L2 全局归约 Reduce 展开 (64×3=192 条/子程序 × 2 = ~384 条) — ISA 立即数寻址限制阻止循环化
- RMSNorm prescale/scale 分支 (~170 条) — 可考虑 case 体子程序化
- Softmax 8 路分支 (~197 条) — 只出现 1 次不可子程序提取

可行优化方向:
1. 重构全局归约为邻居消息传递（减少 L2 广播收集开销）
2. Prescale/scale case 体提取为子程序（~72 条节省）
3. 更多 op 的子程序化（attention 内部模式）

**P1: 多 token 生成测试** — 验证 KV cache 正确性

## 待解决问题

- P1 IRAM 超出 asic 1024 条上限（当前 2001 条）
- P2 V4 barrier reachability warning 仍存在
- P2 skip_scheduling 已修复（所有 target 启用 NOP）

## 已完成

- **IRAM 1024 扩容**: 硬件 IRAM 256→1024 + CALL/RET 子程序指令 (ISA/仿真/RTL/编译器)
- **子程序提取框架**: PlluLow CallOp/RetOp + subroutine_extraction_pass + call_resolution_pass
  - op_lowering 标记子程序边界 (sub.id/sub.role NOP attributes)
  - 自动提取重复区域 → CALL + RET，sentinel 地址 + post-scheduling 解析
  - RMSNorm 整体 + L2 reduce (max/sum) 嵌套提取
- **DMA 批量 L2→L1**: 全局归约 64×L2_LOAD_V → 1×DMA_REQ (direction=2, base_sel=3)
- **skip_scheduling 修复**: 移除调试遗留，所有 target 启用流水线 NOP 插入
- **代码质量重构**: Precision 枚举 / branch_span 动态计数 / _iter_chunks / LoweringContext / magic number 注释 / slot_index 越界检查 / aligned_slice_bytes 共享
- **E2E 精度验证** — 详见 git log
