# pllu-chip 项目进度

## 当前状态

- 2846+ sim+compiler 核心测试通过 (0 failed), RTL cocotb 362 测试通过 (2026-04-04)
- **E2E 回归已修复**: Qwen2.5-0.5B + SmolLM2-360M 均 100% 匹配 CPU
- **L1 布局修复**: SiLU/RMSNorm 残差区分离，FFN residual 不再被覆盖
- **Fused QKV**: pattern matcher 支持 GPT-NeoX 风格单投影 (n=q+2kv)
- **部分 RoPE**: rotary_pct 透传到 RoPE lowering 和表生成
- **LayerNorm 窗口修复**: 防止 O projection 被 LN 窗口扫描吞掉

### 已验证模型矩阵 (E2E 回归测试 2026-04-04)

| 模型 | 架构 | hidden | heads/kv | 指令数 | CPU 一致 | 备注 |
|------|------|--------|----------|--------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | 1161 | ✅ 100% | 基准模型, 3/3 token |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | 1171 | ✅ 100% | chat 模式, 26 tok prefill + 3 decode |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | 1080 | ✅ 7/7 tok | normalized rsqrt LUT |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | 1121 | ✅ 3/3 tok | L1 布局修复后 100% 匹配 CPU (" Paris.") |
| Pythia-70m | gpt_neox | 512 | 8/8 | 1118 | ⚠️ 进展中 | O proj 修复后 '???' → 'ensitivity'，需继续调试 |
| TinyLlama-1.1B-Chat | llama | 2048 | 32/4 | — | — | from_pretrained 极慢 |

## 待解决问题

### P1 — 活跃

- **Pythia-70m 数值精度**: O projection 修复后模型输出有意义但不正确 (token 22247 vs CPU 253)。需逐层对比 PLLU vs CPU 隐状态定位偏差层

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成
- **TinyLlama-1.1B**: 模型权重未下载

## 下一步

1. **Pythia-70m 逐层调试**: 对比 layer 0/1/... 的 hidden state cosine similarity，定位首个偏差层和偏差类型 (attention/FFN/norm)
2. FPGA 方向推进
