# Qwen 0.5B 端到端推理设计

## 目标

在 PLLU-T1 功能仿真器上运行 Qwen2.5-0.5B 真实模型推理，输入文本 prompt，实时输出生成的文本。

## 不做什么

- prefill 优化（seq_len>1 并行）—— decode-only
- KV cache 分页/压缩 —— 固定 max_seq_len 连续存储
- 量化（W4A4/W4A8）—— FP16 全精度
- 多芯片 —— 单芯片 64 PLLU
- RTL 仿真 —— 纯 Python 功能仿真器

## 架构概览

```
用户: "Hello, how are you?"
  │
  ▼ tokenizer.encode()
  │
  ▼ RISC-V: embedding → L2[INPUT_BASE]
  │
  ▼ 24 层 Transformer Decode:
  │   RMSNorm(+γ) → QKV(分布式matmul) → RoPE → KV cache store
  │   → Attention score(Q@K^T) → Softmax → Attention apply(S@V)
  │   → O_proj(分布式matmul) → 残差
  │   → RMSNorm(+γ) → SwiGLU FFN(gate/up/down 分布式matmul) → 残差
  │
  ▼ RISC-V: 各 PLLU L1 → 拼接 → lm_head → logits → 采样
  │
  ▼ tokenizer.decode() → print(实时, flush)
  │
  └─ 循环直到 EOS 或 max_tokens
```

## Section 1: 分布式 MatMul — L2 广播 + K-tile 流式

### 问题

每个 PLLU 只有 local_dim (896/64=14) 个输入元素。MatMul 需要全部 hidden_dim=896 个输入。

### 方案

RISC-V 每 token 将完整输入向量写到 L2 共享区。每个 PLLU 在 K-loop 中从 L2 流式读取输入。

### 数据流

```
RISC-V → L2[INPUT_BASE]: 写 hidden_dim FP16 (一次/token/层)

每个 PLLU 的 K-loop:
  K_tile_0: L2→L1(输入块) + DRAM→L1(权重块) → MAC 累加
  K_tile_1: L2→L1(下一块) + DRAM→L1(下一块) → MAC 续累加
  ...
  K_tile_N: → MAC dequant → 输出
```

### 微程序变化

K prologue 前新增 L2→L1 输入加载：

```
DMA_REQ(L2→L1, 输入块)     # 新增
DMA_REQ(DRAM→L1, 权重块)   # 已有
DMA_WAIT
MAC_START                    # 已有
```

使用 DMA_REQ direction=2 (L2→L1), base_sel=1 (L2 base)。每次加载 K_tile × 2 字节。

### L1 布局调整

MAC 激活从 activation 区 (0x1000) 读取，不再从 output 区 (0x0000)。输入加载目标改为 activation 区。

### 实现点

| 文件 | 改动 |
|------|------|
| pllu_high.py | 新增 `InputLoadOp` (L2→L1 per K-tile) |
| dma_insertion.py | K prologue 前插入 InputLoadOp |
| op_lowering.py | InputLoadOp → DMA_REQ(L2→L1) |
| run_inference.py | prepare_pllu_l1 改为写 embedding 到 L2，不再写各 PLLU L1 |
| l1_layout.py | MAC 激活地址改为 activation_start |

### 可扩展性

K-tile 流式读取确保任意 hidden_dim 都能工作。L1 每次只需 K_tile × 2B (~1-2KB)，不受 hidden_dim 限制。

---

## Section 2: Per-PLLU Output Tiling

### 问题

MAC 每次产 8 行输出。Qwen local_out=14 (attention) 或 76 (FFN)，需多次 MAC。

### 方案

编译器在 op_lowering 层生成 M-tile 微循环，包裹完整 K-loop。

### 微程序结构

```
LOAD_IMM R11, 0                        # M-tile DRAM 偏移归零
M_LOOP_START(m_tiles)                   # m_tiles = ceil(local_out/8)
  L2→L1: 加载输入块 (K_tile)            # 每个 M-tile 重新加载同一份输入
  DRAM→L1: 加载权重块                   # 不同 M-tile 的权重行
  MAC_START → 8 个输出值
  DMA(L1→L2): 存 8 个结果到 L2 输出区   # 按 M-tile 偏移
  R11 += m_tile_stride                  # 推进权重偏移
M_LOOP_END
L2→L1: 读回完整输出                     # local_out 个值从 L2 回到 L1
```

### L2 地址空间

```
0x000000 - 0x5FFFFF  权重 DMA 中转 (6MB)
0x600000 - 0x6FFFFF  输入广播区 (1MB)
0x700000 - 0x77FFFF  RoPE cos/sin 表 (512KB)
0x780000 - 0x7FFFFF  输出汇聚区 (512KB, per-PLLU 分段)
```

输出汇聚区 per-PLLU: 512KB / 64 = 8KB，足够存最大投影的输出 (76 × 2B = 152B)。

### 实现点

| 文件 | 改动 |
|------|------|
| tile_expansion.py | 生成 per-PLLU M-loop (基于 local_out，非 IR M=seq_len) |
| op_lowering.py | M-loop 内: MAC 后 DMA store，loop 结束后 L2 read back |
| compile_model.py | 参数表增加 m_tiles_count per projection |

---

## Section 3: Attention 路径

### 分解为标准原语

所有 Transformer attention 变体 (MHA/GQA/MQA) 使用相同 5 组件：

| 步骤 | Op | 硬件映射 |
|------|-----|---------|
| Q/K/V/O 投影 | GemmOp (已有) | 分布式 matmul (Section 1+2) |
| RoPE | RopeOp (已有) | VEC MUL + L2 cos/sin |
| KV cache 写 | KvCacheStoreOp (新) | DMA(L1→L2) |
| Q @ K_cache^T | AttentionScoreOp (新) | MAC + L2 流式读 K cache |
| score @ V_cache | AttentionApplyOp (新) | MAC + L2 流式读 V cache |
| Softmax | SoftmaxOp (已有) | reduce + LUT + VEC |

### 3 个新 Op 设计

**KvCacheStoreOp**

将当前 token 的 K/V 向量写入 L2 KV cache。

```
地址 = KV_BASE + layer_idx * layer_stride + pos * head_dim * 2
```

RISC-V 每 token 更新 R2=pos。微程序用 R2 计算 L2 偏移，DMA(L1→L2) 写 head_dim 个 FP16。

**AttentionScoreOp** (Q @ K_cache^T)

对每组 8 个历史 token (M-tile)：
1. L2→L1: 加载 8 个 K 向量 (8 × head_dim FP16)
2. MAC: (8, head_dim) @ Q_h(head_dim,) → 8 个 score
3. 存 score 到 L1 临时区

M-tile 循环 seq_len/8 次。Score 结果 (seq_len 个 FP16) 写回 L2 临时区（L1 可能装不下长序列）。

**AttentionApplyOp** (score @ V_cache)

对每组 8 个历史 token (K-tile)：
1. L2→L1: 加载 8 个 V 向量 + 对应 8 个 score
2. MAC: 以 score 为"权重"，V 为"激活"
3. 累加到输出 (head_dim,)

### Head 分配

Qwen 0.5B: 14 个 Q head, 2 个 KV head, head_dim=64, 64 PLLUs。

编译时计算分配表，写入参数表：
- 投影阶段 (Q/K/V/O): 64 PLLU 全参与分布式 matmul
- Attention 阶段: 每 PLLU 处理 ceil(14/64) 个 head（部分 PLLU 空闲）
- GQA 共享: 7 个 Q head 共享 1 个 KV head，KV cache 按 KV head 存储

head 分配是参数化的，不同模型 (MHA/GQA/MQA) 只改参数不改微程序结构。

### KV Cache L2 布局

```
KV_BASE + layer * (2 * max_seq * num_kv_heads * head_dim * 2)
        + kv_head * (max_seq * head_dim * 2)
        + pos * (head_dim * 2)
```

Qwen 0.5B KV cache 总量: 24层 × 2(K+V) × 512seq × 2heads × 64dim × 2B = 6MB。L2 8MB 足够。

---

## Section 4: FFN 完整化

### SwiGLU

当前 tiny 模型只有 gate+down。Qwen 需要完整 SwiGLU: gate + up + down。

```
gate = silu(gate_proj(x_norm))    # 分布式 matmul + SiLU
up   = up_proj(x_norm)            # 分布式 matmul
h    = gate * up                  # VEC MUL (逐 8 元素循环)
out  = down_proj(h)               # 分布式 matmul
```

gate 和 up 用同一份输入，权重不同。串行执行（简单可靠）。gate 结果暂存 L1[output]，up 结果暂存 L1[activation]，VEC MUL 逐向量处理。

### RMSNorm gamma 修复

当前 RMSNorm 缺少 γ (norm.weight) 乘法。

修复: RMSNorm SCALE 输出后，DMA 加载 γ 到 L1 scratch 区，VEC MUL 逐元素乘。γ 只有 local_dim 个 FP16 (~28B)，DMA 开销极小。

γ 存储在 DRAM (权重的一部分)，地址由参数表提供。

### linalg_to_pllu_high 扩展

当前前端只匹配 FFN 中的 matmul + silu。需要扩展：
- 识别 SwiGLU pattern: gate_proj → silu → mul(up_proj) → down_proj
- 生成: GemmOp + ActivationOp("silu") + GemmOp + ElementwiseOp("mul") + GemmOp

---

## Section 5: Tokenizer + CLI

### Tokenizer

使用 `transformers.AutoTokenizer`，仅在推理驱动层：

```python
tokenizer = AutoTokenizer.from_pretrained("Qwen/Qwen2.5-0.5B")
input_ids = tokenizer.encode(prompt)
piece = tokenizer.decode([token_id])
```

无新依赖（transformers 已安装）。

### 实时输出

```python
for step in range(max_tokens):
    hidden = run_single_token(tile, model, embedding, position)
    logits = lm_head @ hidden
    next_token = sample(logits)
    print(tokenizer.decode([next_token]), end="", flush=True)
```

### CLI

```bash
python scripts/run_inference.py \
  --model-dir /path/to/qwen05b.pllu \
  --prompt "Once upon a time" \
  --max-tokens 100
```

---

## Section 6: 验收标准

| 指标 | 目标 |
|------|------|
| 编译 | Qwen 0.5B 单层 → .pllu，指令数 < 256 |
| 执行 | 24 层跑通到 HALT |
| 精度 | 单层 cos_sim > 0.99 vs HuggingFace FP16 |
| 文本 | 输入英文 prompt，输出语义连贯续写 |
| CLI | 实时逐 token 打印 |

## 实现步骤

| Step | 内容 | 依赖 | 可独立测试 |
|------|------|------|-----------|
| 1 | 分布式 matmul: L2 广播 + K-tile 流式 | 无 | tiny 模型全局 matmul 精度 |
| 2 | Per-PLLU M-tiling: MAC 循环 + L2 汇聚 | Step 1 | FFN local_out>8 正确输出 |
| 3 | Attention: 3 新 Op + KV cache + head 分配 | Step 1,2 | 单头 attention 精度 |
| 4 | FFN 完整化: SwiGLU + RMSNorm gamma | Step 1,2 | Qwen FFN 精度 |
| 5 | Tokenizer + CLI + Qwen E2E | Step 1-4 | 文本生成质量 |
