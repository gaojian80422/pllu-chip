# Step 24: 多模型深层诊断 — 360M/Pythia/TinyLlama

## SmolLM2-360M (heads=15, kv_heads=5, hidden=960)

### 诊断结果

Layer1 逐 barrier 对比:
- `normed1`: cos=0.992 ✅
- `attn_q/k/v remap`: 正常触发
- **`attn_concat`: cos=-0.070 ❌** — attention 输出完全错
- `after_attn` (residual add): cos=0.996 ✅ — residual 主导，attn 被淹没
- `normed2`: cos=0.985 ✅
- Layer output: cos=0.736 — 误差逐层累积

### 根因分析

Per-head attention 输出 norm 只有 CPU 的 26%，方向也完全不对。
对于 pos=0 单 token，attention output 应该等于 V 本身。

可能原因:
1. **非活跃 PLLU (15-63)** 在 fused attention 循环中写 KV cache (head 0)，覆盖了 PLLU 0-2 的正确数据
2. 15 heads 的 GQA group_size=3，某些 head 到 KV head 的映射可能在 fused attention 里不正确
3. fused attention 的 Q pre-scaling 对非活跃 PLLU 的零 Q head 产生异常行为

### 修复方向

在 fused attention 或 head-local attention 的 prologue 加 `CondBranchOp`，让 `pllu_id >= num_heads` 的 PLLU 跳过整个 attention 计算和 KV cache 写入。

## Pythia-70m (GPT-NeoX, heads=8, hidden=512)

### 诊断结果

微码结构异常:
- **4 个 barrier** (1 refresh + 3 RMS_GLOBAL_REDUCE)，**0 个 attention remap barrier**
- **18 个 SET_LUT** (正常应 5 个: rsqrt, exp, recip, rsqrt, gelu_gate)
- LayerNorm1 输出 cos=0.05 — 几乎不相关

### 根因

GPT-NeoX 的 attention 没有被前端 pattern matcher 识别为 attention block。原因:
- GPT-NeoX 使用 fused QKV (`query_key_value.weight`)，torch-mlir 降到 linalg 后的结构不匹配 `_try_match_attention` 的标准 Q/K/V → bmm → softmax → bmm 模式
- 整个 attention block 被当作一堆独立的 matmul + elementwise op 编译
- 每个独立 softmax/elementwise 分别触发 SET_LUT，导致 18 个 SET_LUT
- 预加载 LUT 序列 (5 个) 与实际 SET_LUT 序列 (18 个) 完全不匹配
- LUT fallback 错乱 → 所有 norm/softmax 结果错 → 输出垃圾

### 修复方向

需要在 `linalg_to_pllu_high.py` 的 `_try_match_attention` 中支持 GPT-NeoX 的 fused QKV pattern，或者在更上游的 torch-mlir export 阶段把 fused QKV 拆成独立 Q/K/V 投影。

## TinyLlama-1.1B (llama, hidden=2048)

### 诊断结果

模型权重未下载完成。`.cache/huggingface/hub/` 中只有 config.json 和 tokenizer，没有 model.safetensors。`from_pretrained` 在 120s 内无法完成下载。

### 根因

纯网络问题。即使设置了 HF_TOKEN，模型权重文件约 2.2GB（FP16 safetensors），当前网络环境下载极慢。

### 解决方案

手动下载模型权重到本地缓存，或使用国内镜像。
