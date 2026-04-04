# pllu-chip 项目进度

## 当前状态

- 2846+ sim+compiler 核心测试通过 (0 failed)
- **E2E 回归已修复**: Qwen2.5-0.5B + SmolLM2-360M 均 100% 匹配 CPU
- **Pythia-70m 持续进展**: O projection 恢复 + QKV interleave 拆分修复

### 已验证模型矩阵

| 模型 | 架构 | hidden | heads/kv | 指令数 | CPU 一致 | 备注 |
|------|------|--------|----------|--------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | 1161 | ✅ 100% | 基准模型, 3/3 token |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | 1171 | ✅ 100% | chat 模式 |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | 1080 | ✅ 7/7 tok | |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | 1121 | ✅ 3/3 tok | L1 布局修复 |
| Pythia-70m | gpt_neox | 512 | 8/8 | 1118 | ⚠️ '???' → 'eto' | 3 bug 已修, 输出有意义但不匹配 |

## Pythia-70m 已修复问题链

1. ~~**Fused QKV pattern match**~~: 单投影 (n=q+2kv) 不匹配 → 添加 fused QKV 路径 ✅
2. ~~**LayerNorm 窗口吞掉 O projection**~~: 18-feature 窗口扫描跳过 matmul → 起始 feature 必须是合理 norm op ✅
3. ~~**QKV interleave 拆分**~~: GPT-NeoX 按 per-head [Q_h|K_h|V_h] 排列 → reshape+slice ✅

## 待解决问题

### P1 — Pythia 剩余偏差

- QKV 权重拆分已验证 (cosine=1.0)，但推理仍输出 'eto' 而非 CPU 的 'the capital of'
- 需要逐层 barrier 诊断定位首个偏差来源 (attention/FFN/norm/bias/parity)

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成
- **TinyLlama-1.1B**: 模型权重未下载

## 下一步

1. Pythia 逐层 hidden state 对比 (需修复 CPU 参考的 RoPE 调用)
2. FPGA 方向推进
