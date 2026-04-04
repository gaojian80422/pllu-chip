# pllu-chip 项目进度

## 当前状态

- 2846+ sim+compiler 核心测试通过 (0 failed), RTL cocotb 362 测试通过 (2026-04-04)
- **E2E 回归已修复**: Qwen2.5-0.5B + SmolLM2-360M 均 100% 匹配 CPU
- **L1 布局修复**: SiLU/RMSNorm 残差区分离，FFN residual 不再被覆盖
- **Fused QKV**: pattern matcher 支持 GPT-NeoX 风格单投影 (n=q+2kv)
- **部分 RoPE**: rotary_pct 透传到 RoPE lowering 和表生成

### 已验证模型矩阵 (E2E 回归测试 2026-04-04)

| 模型 | 架构 | hidden | heads/kv | 指令数 | CPU 一致 | 备注 |
|------|------|--------|----------|--------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | 1161 | ✅ 100% | 基准模型, 3/3 token |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | 1171 | ✅ 100% | chat 模式, 26 tok prefill + 3 decode |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | 1080 | ✅ 7/7 tok | normalized rsqrt LUT |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | 1121 | ✅ 3/3 tok | L1 布局修复后 100% 匹配 CPU (" Paris.") |
| Pythia-70m | gpt_neox | 512 | 8/8 | 1107 | ❌ '???' | fused QKV 编译OK，SET_LUT 预加载序列不对齐 |
| TinyLlama-1.1B-Chat | llama | 2048 | 32/4 | — | — | from_pretrained 极慢 (1.1B FP32, 25min+) |

## 待解决问题

### P1 — 活跃

- **Pythia-70m SET_LUT 不对齐**: 程序仅 4 个 SET_LUT (预加载 5 个)，LayerNorm1 的 rsqrt SET_LUT 缺失导致后续所有 LUT 错位。推测 LayerNorm1 pattern 未匹配

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成（需 DDR IP 选型后处理）
- **TinyLlama-1.1B**: 模型权重未下载完成

## 下一步

1. **Pythia-70m LayerNorm 诊断**: 加 debug prints 到 pattern matcher 确认 LayerNorm1 匹配状态，修复后重新编译+验证
2. **TinyLlama-1.1B**: 模型下载
3. FPGA 方向推进
