# Step 25: L1 布局修复 + Fused QKV 支持 + 部分 RoPE

## F1: SmolLM2-360M FFN residual 覆盖根因与修复

### 根因
`_lower_activation` (SiLU/GELU) 将原始 x 保存到 `_RESIDUAL_VEC_BASE`（activation 区 0x1000），
LUT 后在同一位置存放 x*gate(x) 结果。但 RMSNorm2 也将残差存在 `_RESIDUAL_VEC_BASE`。

当 gate_proj 的 SWAP 总次数为偶数时（360M: m_tiles=5 + readback_swap=1 = 6 次），
SiLU 和 RMSNorm2 写入同一物理 buffer half，SiLU 直接覆盖残差。
后续 elementwise add 读取的是 SiLU 临时数据，不是 RMSNorm 保存的 skip connection。

135M 恰好正常是因为 gate_proj m_tiles=3（奇数），SWAP 使两者落在不同物理 half。

### 修复
- `_lower_activation`: 临时存储改用 `_SCRATCH_VEC_BASE`（scratch 区 0x1100），不再触碰残差区
- `_lower_elementwise`: 通过 `_ctx.activation_result_in_scratch` 标志，SiLU*up 乘法从 scratch 读，残差加法仍从 `_RESIDUAL_VEC_BASE` 读
- `src2_future_half` 机制对两个地址同样适用（均在 activation 半区，XOR 0x800 行为一致）

### 验证
- 2846 核心测试全部通过
- `_RESIDUAL_VEC_BASE` 现在仅由 RMSNorm/LayerNorm 写入，用途单一

## F2: Pythia-70m GPT-NeoX fused QKV pattern 支持

### 根因
`_try_match_attention` 只支持 3 个独立 batch_matmul（n=q_dim, kv_dim, kv_dim），
GPT-NeoX 的 `query_key_value` 在 torch-mlir 降到 linalg 后是 1 个 batch_matmul（n=q_dim+2*kv_dim），
tensor.extract_slice 被 passthrough 消掉。匹配器第一步就失败。

### 修复
- `_try_match_attention`: 添加 fused QKV 路径（n = q_dim + 2*kv_dim），共享 RoPE + tail 匹配逻辑
- `_match_raw_qk_rope_identity_block`: 
  - 放宽 tail dim 检查（接受 0 < dim ≤ head_dim，支持部分 RoPE）
  - 尾部广播改为可选（MHA 无需 K/V broadcast）
- RoPE identity block 匹配改为可选（无法匹配时直接尝试 attention tail）

## F3: 部分 RoPE (rotary_pct) 支持

### 根因
GPT-NeoX 的 `rotary_pct=0.25`（Pythia-70m: rotary_dim=16, head_dim=64），
但 `compile_hf` 硬编码 `rope_dim=head_dim`，`_lower_rope` 也用 `head_dim` 控制循环范围。

### 修复
- `compile_model.py`: 从 HF config 读取 `rotary_pct`，计算 `rope_dim = int(head_dim * rotary_pct)`
- `model_config` 透传 `rope_dim` 到 pattern matcher 和 `attention_full` 参数
- `_lower_rope`: 用 `rope_dim`（而非 `head_dim`）控制旋转范围
- RoPE 预计算表使用正确的 `rope_dim`

## F4: Pythia-70m E2E 验证结果

### 编译进展 (显著改善)
- 指令数: **1564 → 1107** (减少 457 条)
- Attention remap barriers 出现: Q(0x1E01) + K(0x1E02) + V(0x1E03) + concat(0x1E04)
- 确认 fused QKV pattern matcher + attention_full 路径生效

### 推理问题 (P1)
- 所有 position 输出 token=32 ('?')
- CPU 参考: "the capital of" (ids=253,5347,273)

### 根因: SET_LUT 预加载序列不对齐
- 程序中只有 **4 个 SET_LUT**，预加载序列有 **5 个 LUT** (rsqrt, exp, recip, rsqrt, gelu_gate)
- **LayerNorm1 的 rsqrt SET_LUT 缺失** — 0~36 指令只有 init + Q projection，无 norm
- 导致 fused attention 的 SET_LUT 消费了错误的预加载 LUT:
  - SET_LUT[353] 得到 rsqrt (应该是 exp) → softmax 用 rsqrt 做指数 → 垃圾
  - 后续所有 LUT 全部错位

### 推测根因
LayerNorm1 可能未被 pattern matcher 识别为 LayerNorm。
GPT-NeoX 的 LayerNorm 在 torch-mlir trace 中的 IR 结构可能与 Llama 的 RMSNorm 不同，
导致 `_try_match_layer_norm` 失败。LayerNorm 相关 ops 被当作独立 elementwise 编译，
丢失了 SET_LUT (rsqrt) 发出。

### 修复方向
1. 确认 LayerNorm1 pattern matching 是否工作 (加 debug prints)
2. 如果 LayerNorm1 未识别，修复 pattern matcher
3. 或者修改 LUT 预加载机制使其与实际 SET_LUT 数量对齐
