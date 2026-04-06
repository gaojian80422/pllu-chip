# pllu-chip 项目进度

## 当前阶段

- 编译器 / 仿真主线继续收口，`TinyLlama` raw short prompt 路径已修复，当前进入更广回归与 FPGA 推进阶段。
- 当前基线：正式模型矩阵上次全绿；本轮定向回归确认 `Qwen` / `SmolLM2` / `Pythia` / `TinyLlama` 仍保持 CPU 对齐。

## Step 状态

- Step 40: 最新代码状态全量验证收口完成，确认主线回到稳定绿态。
- Step 41: 新提示词短回归暴露 `TinyLlama` raw short prompt 缺口。
- Step 42: 问题面收缩到 `token0 / layer0 / layer1` 的历史 KV 形成链。
- Step 43: 修复 `normalized rsqrt` 的 subnormal FP16 标量路径，`TinyLlama` raw short prompt 恢复 CPU 对齐。

## 待解决问题

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成

## 已完成

- Python 非模型全量：`2895 passed, 40 skipped, 7 deselected`
- 模型 E2E 回归矩阵（上一轮全量）：`7 passed`
- RTL cocotb 双仿真：Verilator `81/81`、Icarus `81/81`
- `TinyLlama` raw short prompt：`"Hello"` → `","`，`"largest planet:"` → `"Jup"`，均已恢复 CPU 对齐
- 定向回归：`test_op_lowering.py` `92 passed`、`test_gqa_patterns.py` `12 passed`、`TestTinyLlama::test_e2e_inference` `passed`

## 下一步

1. FPGA 方向推进
2. 如需扩矩阵，继续补更多 raw prompt / 全量模型回归
