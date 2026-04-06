# pllu-chip 项目进度

## 当前状态

- **最新 Python 全量通过**: `2895 passed, 40 skipped, 7 deselected`
- **最新模型矩阵全通过**: `test_e2e_model_regression.py` 共 7 项全部通过
- **最新 RTL 双仿真全通过**: Verilator `81/81`、Icarus `81/81`
- **Qwen 长 chat 已修复**: `rope_theta` 现正确传入 RoPE 表生成，`"What is 1+1?"` chat 严格 E2E 3/3 token 对齐
- **TinyLlama 已打通**: 已修复 residual half 与 dual weight window，原始长 chat E2E 恢复 CPU 一致

### 已验证模型矩阵

| 模型 | 架构 | hidden | heads/kv | 指令数 | CPU 一致 | 备注 |
|------|------|--------|----------|--------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | 1181 | ✅ 3/3 tok | `raw_greedy + float32` |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | 1181 | ✅ 3/3 tok | 短 prompt 主回归 + 长 chat slow 回归 |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | 1086 | ✅ 3/3 tok | `raw_greedy + float32` |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | 1115 | ✅ 3/3 tok | `raw_greedy + float32` |
| Pythia-70m | gpt_neox | 512 | 8/8 | 996 | ✅ 3/3 tok | 默认 `use_parallel_residual=True`，输出 `" the capital of"` |
| TinyLlama-1.1B-Chat | llama | 2048 | 32/4 | 1399 | ✅ 3/3 tok | 长 chat prompt `"What is the meaning of life?"` |

## Pythia-70m 已修复问题链

1. ~~fused QKV pattern match~~ ✅
2. ~~LayerNorm 窗口吞掉 O projection~~ ✅
3. ~~GPT-NeoX fused QKV per-head interleave 拆分~~ ✅
4. ~~LayerNorm 后缺 refresh_dim512~~ ✅
5. ~~LayerNorm 从 O bias / residual add 起匹配~~ ✅
6. ~~standalone GELU 结果只留在 scratch~~ ✅
7. ~~ActivationOp 后缺 refresh_dim2048~~ ✅
8. ~~KV head offset signed16 溢出~~ ✅
9. ~~partial RoPE 表语义与 HF 不一致~~ ✅
10. ~~Reduce SUM(fp32_accum) 溢出成 inf/NaN~~ ✅
11. ~~fused attention score/max/sum_exp 走 FP16 标量路径~~ ✅
12. ~~默认 parallel residual 语义丢失双分支数据流~~ ✅

## 当前剩余问题

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成

## 下一步

1. FPGA 方向推进
2. 如需扩矩阵，继续验证更大模型/新模型
