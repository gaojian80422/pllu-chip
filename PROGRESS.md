# pllu-chip 项目进度

## 当前阶段

- 编译器 / 仿真 / RTL 主线已完成一轮稳定收口，当前进入 FPGA 推进与后续扩矩阵准备阶段。
- 当前基线：Python 非模型全量通过、已下载模型严格 E2E 回归全通过、RTL cocotb 双仿真全通过。

## Step 状态

- Step 36: Qwen2.5 长 chat 精度问题收口，`rope_theta` 已正确传入 RoPE 表生成路径。
- Step 39: TinyLlama-1.1B 打通，已修复 residual half 与双 weight window 两条主根因链。
- Step 40: 最新代码状态全量验证收口完成，确认主线回到稳定绿态。

## 待解决问题

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成

## 已完成

- Python 非模型全量：`2895 passed, 40 skipped, 7 deselected`
- 模型 E2E 回归矩阵：`7 passed`
- RTL cocotb 双仿真：Verilator `81/81`、Icarus `81/81`
- Qwen2.5 / SmolLM2 / Pythia / TinyLlama 当前已下载模型均恢复 CPU 对齐

## 下一步

1. FPGA 方向推进
2. 如需扩矩阵，继续验证更大模型 / 新模型
