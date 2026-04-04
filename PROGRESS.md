# pllu-chip 项目进度

## 当前状态

- 2846+ sim+compiler 核心测试通过 (0 failed)
- **E2E 回归已修复**: Qwen2.5-0.5B + SmolLM2-360M 均 100% 匹配 CPU
- **Pythia-70m 结构性问题基本清空**: LN refresh + O bias/residual + standalone GELU 已修复

### 已验证模型矩阵

| 模型 | 架构 | hidden | heads/kv | 指令数 | CPU 一致 | 备注 |
|------|------|--------|----------|--------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | 1161 | ✅ 100% | 基准模型, 3/3 token |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | 1171 | ✅ 100% | chat 模式 |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | 1080 | ✅ 7/7 tok | |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | 1121 | ✅ 3/3 tok | L1 布局修复 |
| Pythia-70m | gpt_neox | 512 | 8/8 | 1140 | ⚠️ decode 第3步 layer5 NaN | 单 token/pos0 几乎精确；decode 前两步已对齐编译参考 CPU |

## Pythia-70m 已修复问题链

1. ~~fused QKV pattern match~~ ✅
2. ~~LayerNorm 窗口吞掉 O projection~~ ✅
3. ~~GPT-NeoX fused QKV per-head interleave 拆分~~ ✅
4. ~~LayerNorm 后缺 refresh_dim512~~ ✅
5. ~~LayerNorm 仍从 O bias / residual add 起匹配~~ ✅
6. ~~standalone GELU 结果只留在 scratch~~ ✅
7. ~~ActivationOp 后缺 refresh_dim2048~~ ✅

## 当前剩余问题

### P1 — 活跃

- **Pythia-70m decode 第 3 步 NaN**: 使用编译一致的 CPU 参考（`use_parallel_residual=False`）时：
  - decode step1: PLLU = CPU = `,`
  - decode step2: PLLU = CPU = `,`
  - decode step3: PLLU layer5 首次 NaN，输出 EOS；CPU 仍输出 `,`
- 单 token / pos0 的逐层 cosine 已达：layer0-4 ≈ 0.999, layer5 ≈ 0.98
- 说明剩余问题集中在**长序列 decode 的 layer5 数值稳定性**，不是主结构错误

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成
- TinyLlama-1.1B: 模型权重未下载

## 下一步

1. Pythia decode-step3 / layer5 barrier 级诊断（定位首个 NaN 子步骤）
2. FPGA 方向推进
