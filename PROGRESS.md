# pllu-chip 项目进度

## 当前状态

- **2851 tests 通过**: sim + compiler 核心测试 0 failed
- **E2E 回归已修复**: Qwen2.5-0.5B、SmolLM2-360M、Pythia-70m 均已打通
- **Pythia-70m 最终修复**: fused attention 标量路径 FP32 化，消除最后一点 top-1 排序差

### 已验证模型矩阵

| 模型 | 架构 | hidden | heads/kv | 指令数 | CPU 一致 | 备注 |
|------|------|--------|----------|--------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | 1161 | ✅ 100% | 3/3 token |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | 1171 | ✅ 100% | |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | 1080 | ✅ 7/7 tok | |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | 1121 | ✅ 3/3 tok | " Paris." |
| Pythia-70m | gpt_neox | 512 | 8/8 | 949 | ✅ 3/3 tok* | 编译一致 CPU 参考（`use_parallel_residual=False`）输出 `',,,'` |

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

## 当前剩余问题

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成
- TinyLlama-1.1B: 模型权重未下载
- **Pythia 与原始 HF 默认语义差异**: 当前编译路径仍以 `use_parallel_residual=False` 作为语义基准（为避免 export/CSE 破坏 pattern 识别）

## 下一步

1. 若需要，还可继续推进 `use_parallel_residual=True` 原始 GPT-NeoX 语义编译支持
2. FPGA 方向推进
