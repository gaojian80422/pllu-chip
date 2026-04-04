# pllu-chip 项目进度

## 当前状态

- **2851 tests 通过**: sim + compiler 核心测试 0 failed
- **E2E 回归已修复**: Qwen2.5-0.5B、SmolLM2-360M、Pythia-70m 全部打通
- **GPT-NeoX 默认语义支持完成**: Pythia-70m 已对齐 HuggingFace 默认 `use_parallel_residual=True`

### 已验证模型矩阵

| 模型 | 架构 | hidden | heads/kv | 指令数 | CPU 一致 | 备注 |
|------|------|--------|----------|--------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | 1161 | ✅ 100% | 3/3 token |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | 1171 | ✅ 100% | |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | 1080 | ✅ 7/7 tok | |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | 1121 | ✅ 3/3 tok | " Paris." |
| Pythia-70m | gpt_neox | 512 | 8/8 | 934 | ✅ 3/3 tok | 默认 `use_parallel_residual=True`，输出 `" the capital of"` |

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
- TinyLlama-1.1B: 模型权重未下载

## 下一步

1. TinyLlama-1.1B / 更大模型继续验证
2. FPGA 方向推进
