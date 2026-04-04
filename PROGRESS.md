# pllu-chip 项目进度

## 当前状态

- **2847 tests 通过**: sim + compiler 核心测试 0 failed
- **E2E 回归已修复**: Qwen2.5-0.5B + SmolLM2-360M 均 100% 匹配 CPU
- **Pythia-70m 不再 NaN/崩溃**: 结构链路、RoPE、KV cache、online softmax 饱和已修复

### 已验证模型矩阵

| 模型 | 架构 | hidden | heads/kv | 指令数 | CPU 一致 | 备注 |
|------|------|--------|----------|--------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | 1161 | ✅ 100% | 3/3 token |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | 1171 | ✅ 100% | |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | 1080 | ✅ 7/7 tok | |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | 1121 | ✅ 3/3 tok | " Paris." |
| Pythia-70m | gpt_neox | 512 | 8/8 | 958 | ⚠️ 边缘排序差 | 当前 PLLU=`[' of', ',', ' of']`, 编译一致 CPU=`[',', ',', ',']` |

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
10. ~~Reduce SUM(fp32_accum) 溢出成 inf~~ ✅

## 当前剩余问题

### P1 — 活跃

- **Pythia-70m top-1 边缘排序差**:
  - 与编译一致 CPU 参考（`use_parallel_residual=False`）相比，三步 `logits cosine ≈ 0.9999985`
  - 但 top-1 仍有细微差异：PLLU 首/三步选 `' of'`，CPU float32 选 `','`
  - 现已不是结构错误，也不是 NaN，而是高相似 logits 的边缘排序差

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成
- TinyLlama-1.1B: 模型权重未下载

## 下一步

1. Pythia logits 级精调：定位 `','` vs `' of'` 的最后幅值差来源（可能是 attention score 饱和/最终 hidden norm 微差）
2. FPGA 方向推进
