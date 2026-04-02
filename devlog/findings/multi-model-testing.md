# 多模型测试发现 (2026-04-02)

## 概述

测试了 20 个已缓存 HuggingFace 模型中的不同架构，验证编译器泛化能力和 overlay 动态加载机制。

## 关键发现

### 1. SmolLM2-360M-Instruct — head/PLLU 不整除精度崩溃

**现象**: Layer 0 cosine=0.013（完全错误），但编译和推理流程正常。
**原因**: 15 Q heads / 64 PLLUs 不能整除。Head remap 在 barrier 后需要把 15×64=960 元素重新分配到 15 个 PLLU（每个一个 head），但 64 PLLUs 中只有 PLLU 0-14 是活跃的。当 960/64=15 元素/PLLU 时，一个 head 的 64 元素分散在 ~4.3 个 PLLU 上，remap 需要跨 PLLU 搬运数据。这个场景的 barrier+remap 逻辑有问题。

**对比**: Qwen2.5-0.5B (14 heads, 896/64=14) 和 SmolLM2-135M (9 heads, 576/64=9) 工作正常——这些模型中 heads/PLLUs 比也不整除，但精度OK。关键区别可能在 head_dim × heads_per_PLLU 的具体数值。

**影响**: P1，阻止 head 数不特定的模型部署。

### 2. Pythia-70m — 首个非 Llama 架构成功编译

**成就**:
- GPTNeoX 架构: fused QKV + parallel attention + LayerNorm + GELU
- GELU pattern matcher: body={math.erf, math.sqrt, arith.addf, arith.mulf, arith.divf} → ActivationOp("gelu")
- Fused QKV 拆分: 虚拟权重名 `:q/:k/:v` 自动切片 `query_key_value.weight` (1536, 512) → Q(512,512) + K(512,512) + V(512,512)
- 编译产出 5083 条指令（超 IRAM 4096 限制）

**Overlay 验证**:
- overlay_split_pass 切分为 bootstrap(4097) + overlay_0(987) 两段
- OVERLAY_LOAD 指令动态加载第二段
- 试运行 5871 cycles 成功 HALT
- 推理 ~5s/token（6 层，比 32 层的 360M 快很多）

**精度问题**: token 不匹配 (PLLU=430 "ort" vs CPU=13 ",")，因为 LayerNorm 被 _try_match_rms_norm 错误匹配为 RmsNorm（RmsNorm 没有 mean subtraction 步骤）。

### 3. SmolVLM-256M — 多模态模型映射分析

**结构**:
- 文本模型 = SmolLM2-135M (LlamaForCausalLM, h=576, 9/3 heads, 30L) — **已验证**
- 视觉模型 = SigLIP ViT (h=768, 12 heads MHA, 12L, GELU, LayerNorm)
- Connector = PixelShuffle(4×) + Linear(12288→576)

**PLLU 映射**:
- Patch Embedding = Conv2d(3, 768, 16×16) → 展开为 MatMul → GemmOp ✅
- ViT Attention = 标准 MHA 12 heads → 12/64 不整除 ⚠️
- ViT FFN = Linear(768→3072) + GELU + Linear(3072→768) → GemmOp + GELU ✅
- ViT Norm = LayerNorm → **需要新 pattern** (P1)
- GELU 激活 → **已实现** ✅
- Connector = reshape + Linear → CPU reshape + GemmOp ✅

**结论**: 硬件零改动可支持多模态。编译器需要:
1. LayerNorm pattern matcher（同时解决 Pythia 精度）
2. Head remap 修复（12 heads / 64 PLLUs）
3. ViT 特化前端（Patch embedding 展开 + 位置编码处理）

## 架构兼容性总结

| 架构 | 模型 | 编译 | Rotary | Norm | Activation | 关键差异 |
|------|------|------|--------|------|------------|---------|
| LlamaForCausalLM | Qwen/SmolLM/TinyLlama | ✅ | ✅ RoPE | RMSNorm | SiLU | 基线架构 |
| GPTNeoXForCausalLM | Pythia | ✅ | ✅ RoPE | LayerNorm❌ | GELU✅ | Fused QKV, parallel attn |
| PhiForCausalLM | Phi-1/2 | 未测 | partial RoPE | LayerNorm | GELU | parallel attn |
| OPTForCausalLM | OPT-125m | 不支持 | ❌ 无 RoPE | LayerNorm | ReLU | Learned pos embed |
| GPT2LMHeadModel | GPT-2 | 不支持 | ❌ 无 RoPE | LayerNorm | GELU | Learned pos embed |
| BloomForCausalLM | BLOOM | 不支持 | ❌ ALiBi | LayerNorm | GELU | ALiBi attention |
| SigLIP (ViT) | SmolVLM vision | 未测 | ❌ 无 RoPE | LayerNorm | GELU | 无 KV cache |

## Overlay 动态加载机制验证

首次在真实模型上验证 overlay 机制:
- 切分点: 第一个 HALT 位置（功能边界）
- Bootstrap 4097 条（超限 1 条，overlay_split 的 off-by-one bug）
- Overlay 段 987 条
- 运行时: sequencer 遇到 OVERLAY_LOAD → callback 加载新指令到 IRAM → PC=0 继续执行
- 寄存器和 L1 状态跨 overlay 保持
