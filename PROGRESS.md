# pllu-chip 项目进度

## 当前状态

- 2846+ sim+compiler 核心测试通过 (0 failed), RTL cocotb 362 测试通过 (2026-04-04)
- **E2E 回归已修复**: Qwen2.5-0.5B 编译 1131 条指令, 推理 3/3 token 100% 匹配 CPU
- **Fused Attention (Online Softmax)**: 支持任意长度序列
- **多架构支持**: compile_hf 泛化支持 Llama/Qwen/GPTNeoX/Phi/StableLM
- **L1 布局修复**: SiLU/RMSNorm 残差区分离，FFN residual 不再被覆盖
- **Fused QKV**: pattern matcher 支持 GPT-NeoX 风格单投影 (n=q+2kv)
- **部分 RoPE**: rotary_pct 透传到 RoPE lowering 和表生成

### 已验证模型矩阵 (E2E 回归测试 2026-04-04)

| 模型 | 架构 | hidden | heads/kv | 指令数 | CPU 一致 | 备注 |
|------|------|--------|----------|--------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | 1161 | ✅ 100% | 基准模型, 3/3 token |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | 1171 | ✅ 100% | chat 模式, 26 tok prefill + 3 decode |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | 1080 | ✅ 7/7 tok | normalized rsqrt LUT, 1-6 tok 全匹配 |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | 1121 | ⚠️ 待验证 | L1 布局修复完成，需重新 E2E 验证 |
| Pythia-70m | gpt_neox | 512 | 8/8 | — | ⚠️ 待验证 | fused QKV + 部分 RoPE 支持完成，需重新编译+推理 |
| TinyLlama-1.1B-Chat | llama | 2048 | 32/4 | — | — | from_pretrained 极慢 (1.1B FP32, 25min+) |

## 待解决问题

### P1 — 活跃

- 无

### P2 — 已修复 (Step 25)

- ~~**SmolLM2-360M FFN residual 覆盖**~~: SiLU 用 `_RESIDUAL_VEC_BASE` 做临时存储覆盖了 RMSNorm 残差。修复: SiLU 改用 `_SCRATCH_VEC_BASE`，elementwise mul 通过 `_ctx.activation_result_in_scratch` 标志从 scratch 读 ✅
- ~~**Pythia-70m attention 未识别**~~: fused QKV (n=q+2kv) 不匹配 3-投影 pattern。修复: `_try_match_attention` 添加 fused QKV 路径 ✅
- ~~**Pythia RoPE identity block 过严**~~: 只接受 head_dim/head_dim÷2 尾维 + 必须 2 broadcast。修复: 接受任意 ≤head_dim 尾维，broadcast 可选 ✅
- ~~**GPT-NeoX 部分 RoPE**~~: rotary_pct<1 时 rope_dim 应 < head_dim，但硬编码为 head_dim。修复: 从 HF config 提取 rotary_pct，rope_dim 透传到 RopeOp + 表生成 ✅

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成（需 DDR IP 选型后处理）
- **TinyLlama-1.1B**: 模型权重未下载完成(缓存仅 config/tokenizer)，纯网络限速问题
- **SmolLM2-360M / Pythia-70m E2E 验证**: 编译器修复完成，需重新编译 + 推理验证

## 下一步

1. **SmolLM2-360M E2E 重新验证**: 重新编译 + 推理，确认 FFN residual 修复效果
2. **Pythia-70m E2E 验证**: 重新编译（应有 attention remap barrier），推理逐层调试
3. **TinyLlama-1.1B**: 模型 2.2GB 下载限速
4. FPGA 方向推进
