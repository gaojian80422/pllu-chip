# Chunk 2-3: Attention 图模式匹配 + FFN 完整化 + E2E

## 目标

完成 Qwen 0.5B E2E 推理所需的编译器剩余工作：attention 图模式匹配（Chunk 2）、RMSNorm gamma / SwiGLU / Tokenizer / KV cache / E2E 集成（Chunk 3）。

## 前置依赖

- Chunk 1 已完成：GemmOp m_symbolic/k_symbolic、SoftmaxOp length_symbolic、tile_expansion + op_lowering 动态循环（2091 tests passing）
- Qwen 7 投影配置已完成
- 后端设计详见：`2026-03-24-generic-attention-compilation-design.md`

## 不做什么

- 不新增 PlluHigh Op
- 不修改已有后端 pass（tile_expansion / op_lowering）的通用性
- 不引入算法特定的 lowering 逻辑

---

## 1. Attention 图模式匹配

### 背景

torch-mlir 将 SDPA 分解为 linalg 原语（batch_matmul + scale + softmax + batch_matmul）。需要在 `linalg_to_pllu_high` pattern matcher 中识别此模式并重建 attention 语义。这是 AI 编译器的标准做法（TVM/XLA/torch.compile 均采用）。

### 匹配策略：三重验证

| 验证层 | 依据 | 排除什么 |
|--------|------|---------|
| Op 类型 | `linalg.batch_matmul`（3D）vs `linalg.matmul`（2D） | 排除 Linear 投影（2D matmul） |
| 结构模式 | `batch_matmul → scale → softmax_pattern → batch_matmul` | 排除非 attention 的 batch_matmul |
| model_config 形状验证 | B=num_heads, 内维=head_dim | 排除碰巧形状匹配的其他 op |

### 接口变化

```python
# 变更前
def linalg_to_pllu_high(linalg_module: ir.Module) -> ir.Module:

# 变更后
def linalg_to_pllu_high(linalg_module: ir.Module,
                         model_config: dict | None = None) -> ir.Module:
```

- `model_config=None`：跳过 attention 匹配，行为完全不变（向后兼容）
- `model_config` 包含：`num_heads`, `num_kv_heads`, `head_dim`, `max_seq_len`, `hidden_dim`

### _match_matmul 改动

返回值增加 `"batched": True/False`：

```python
# linalg.matmul → {"m": M, "k": K, "n": N, "batched": False}
# linalg.batch_matmul → {"m": M, "k": K, "n": N, "batched": True, "batch_dim": B}
```

主循环中 `batched=False` 的 matmul 照常输出 GemmOp；`batched=True` 的 matmul 进入 attention composite matcher。

### Attention composite matcher

```python
def _match_attention(features, start, model_config):
    """匹配 batch_matmul → scale → softmax → batch_matmul 模式。

    返回: (consumed_ops, attention_info) 或 None
    """
```

**匹配流程**：
1. `features[start]` 是 `batch_matmul` 且 `batch_dim == num_heads`
2. 跳过中间的 passthrough ops（tensor reshape 等）
3. 找到 scale op（divf 或 mulf，值接近 1/√head_dim）
4. 找到 softmax pattern（已有 `_match_softmax_window` 可复用）
5. 找到第二个 `batch_matmul`，`batch_dim == num_heads`
6. 形状验证：第一个 bmm 的 K 维 = head_dim，第二个 bmm 的 N 维 = head_dim

**匹配输出**（PlluHigh ops 序列）：

```python
DmaStoreResultOp(src_addr=0, dst_offset=0, size=kv_dim*2, base_sel=1)  # K→L2
DmaStoreResultOp(src_addr=0, dst_offset=0, size=kv_dim*2, base_sel=1)  # V→L2
InputLoadOp(l2_offset=0, size=8*head_dim*2)                            # K_cache L2→L1
GemmOp(m=max_seq, k=head_dim, n=1, precision=2, m_symbolic=2)          # Q@K^T
SoftmaxOp(length_symbolic=2)                                            # softmax
InputLoadOp(l2_offset=0, size=8*head_dim*2)                            # V_cache L2→L1
GemmOp(m=1, k=max_seq, n=head_dim, precision=2, k_symbolic=2)          # scores@V
```

数据搬运 Op 使用占位地址（offset=0），具体 L2 地址由推理驱动根据 L2Layout 填充。

### 与现有 matcher 的集成

在主循环的复合 pattern 扫描阶段（优先于单 op pattern），增加 attention 匹配：

```python
# 复合 pattern 优先级：
# 1. rms_norm
# 2. softmax
# 3. silu_2op
# 4. rope
# 5. attention (新增) — 仅当 model_config 提供且当前 op 是 batched matmul
```

attention pattern 消耗的 ops 内部已包含 softmax，不会与独立的 softmax matcher 冲突。

---

## 2. RMSNorm gamma 修复

### 问题

`op_lowering.py` 的 `_lower_rms_norm` 只做了 `x * rsqrt(mean(x²)+eps)`，缺少乘 gamma（可学习缩放参数）。完整公式：`output = x * rsqrt(mean(x²)+eps) * γ`

### 修复方案

**权重传递**：gamma 打包进每层权重的固定 slot，参数表中增加 gamma 的 DRAM offset。`dma_insertion` pass 按 RmsNormOp 自动插入 DRAM→L1 DMA（与 GemmOp 权重加载方式一致）。

**lowering 改动**：在 `_lower_rms_norm` 末尾追加 gamma 逐元素乘法：

```
现有末尾：VecOp R5 = x × rsqrt (SCALE broadcast mul)
新增：
  DMA_REQ (gamma DRAM→L1)
  DMA_WAIT
  VecOp R5 = R5 × gamma_vec (逐元素 MUL)
```

**RmsNormOp 无改动**：已有 `hidden_dim` 属性，lowering 据此知道 gamma 长度。

---

## 3. SwiGLU (Gated FFN)

### 公式

`output = down_proj(silu(gate_proj(x)) * up_proj(x))`

### torch-mlir 分解后的 linalg 序列

```
matmul (gate_proj) → silu_pattern → matmul (up_proj) → mulf (gate*up) → matmul (down_proj)
```

### 匹配策略

**不需要新增 composite pattern。** 现有 matcher 逐个识别：
- `matmul` → GemmOp（gate_proj）
- `silu_pattern` → ActivationOp("silu")
- `matmul` → GemmOp（up_proj）
- `mulf` → ElementwiseOp("mul")
- `matmul` → GemmOp（down_proj）

需确认 torch-mlir 对 gate/up 并行路径的序列化顺序。如果顺序不固定，在 FFN 匹配中增加顺序容错。

---

## 4. Tokenizer + KV cache + E2E 集成

### Tokenizer

`run_inference.py` 使用 `transformers.AutoTokenizer`：
- `tokenizer.encode(prompt)` → token_ids
- 每生成一个 token → `tokenizer.decode(token_id)` → 实时输出

### KV cache L2 管理

- **初始化**：`setup_tile` 中零初始化 L2 KV cache 区域（L2Layout 分配）
- **每 token**：RISC-V 写 `R2=current_position` 到各 PLLU（已有机制）
- **写入**：微程序中 DmaStoreResultOp 将当前 token 的 K/V 写入 L2 对应 position
- **读取**：InputLoadOp 按 position 范围从 L2 加载 K/V cache

### E2E 推理流程

```
token_ids = tokenizer.encode(prompt)
for pos in range(len(token_ids), max_gen):
    hidden = embedding[token_id]              # [hidden_dim] FP16
    for layer in range(num_layers):
        set R2 = pos for all PLLUs
        run_pllu_program(hidden, layer_weights)
    logits = lm_head @ hidden                 # [vocab_size]
    next_token = argmax(logits)
    print(tokenizer.decode(next_token), end="", flush=True)
```

### 精度验证

- 单层输出 vs HuggingFace reference：cos_sim > 0.99
- E2E 生成文本：人工检查语义连贯性

---

## 验证计划

1. **Attention pattern 匹配单元测试**：构造 batch_matmul + scale + softmax + batch_matmul 的 linalg IR，验证输出 GemmOp(m_symbolic) + SoftmaxOp(length_symbolic) + GemmOp(k_symbolic)
2. **非 attention batch_matmul 不误判**：batch_dim 不匹配 num_heads 时，fallback 到普通 GemmOp
3. **model_config=None 向后兼容**：tiny 模型（无 attention）不受影响
4. **RMSNorm gamma 精度**：单独 RMSNorm 输出 vs numpy 参考 bit-exact
5. **SwiGLU 端到端**：gate*up*down 三投影编译 + 仿真验证
6. **全量回归**：2091+ tests 全部通过
7. **Qwen E2E**：文本生成语义连贯
