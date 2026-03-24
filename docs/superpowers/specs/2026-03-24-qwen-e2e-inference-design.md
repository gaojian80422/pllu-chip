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
  ▼ RISC-V: DRAM 查表 embedding → L2[INPUT_BASE]
  │
  ▼ 24 层 Transformer Decode:
  │   RMSNorm(+γ) → QKV(分布式matmul) → RoPE → KV cache store(L2)
  │   → Attention score(Q@K^T, BRANCH_IF 动态循环) → Softmax
  │   → Attention apply(S@V) → O_proj(分布式matmul) → 残差
  │   → RMSNorm(+γ) → SwiGLU FFN(gate/up/down 分布式matmul) → 残差
  │   → BARRIER (层间同步)
  │
  ▼ RISC-V: 各 PLLU L1 → 拼接 → lm_head(RISC-V FP16 matmul) → logits → 采样
  │
  ▼ tokenizer.decode() → print(实时, flush)
  │
  └─ 循环直到 EOS 或 max_tokens
```

注: embedding 查表和 lm_head matmul 由 RISC-V 在 DRAM/L2 上执行。
lm_head (896×151936) 在功能仿真器上性能不佳但正确。

## L2 地址空间（对齐 hardware_spec.md §4.6）

```
0x000000 - 0x0FFFFF  输入广播区 (1MB)
0x100000 - 0x6FFFFF  KV Cache (6MB, Qwen 0.5B 全量)
0x700000 - 0x77FFFF  RoPE cos/sin 表 (512KB)
0x780000 - 0x7EFFFF  输出/临时汇聚区 (448KB, per-PLLU 分段)
0x7F0000 - 0x7FFFFF  Logits 缓冲 (64KB, RISC-V 采样, 保留)
```

KV cache 策略: Qwen 0.5B (6MB) 放 L2。更大模型 KV 超 6MB 时须移至 DRAM（通过 DMA 流式访问），但本设计不处理。

## 指令预算估算

目标: 单层 < 256 条 IRAM。

| 组件 | 指令数估算 | 说明 |
|------|-----------|------|
| Init (R4/R6/R8/R9) | 4 | 一次性 |
| RMSNorm×2 (+γ) | 2×9 = 18 | 7(norm) + 2(γ load+mul) |
| Q/K/V/O 投影×4 | 4×12 = 48 | K-prologue + DMA + L2 load + MAC |
| RoPE | 6 | L2 load cos/sin + VEC |
| KV cache store | 4 | DMA(L1→L2) × 2 (K+V) |
| Attention score | 15 | BRANCH_IF 动态循环 + L2 load + MAC |
| Softmax | 7 | reduce + LUT + VEC |
| Attention apply | 15 | BRANCH_IF 动态循环 + L2 load + MAC |
| SwiGLU FFN (gate+up+down) | 3×12 + 3 = 39 | 3 个分布式 matmul + SiLU + MUL |
| 残差×2 | 2 | VEC ADD |
| M-loop 开销 | ~20 | per projection: LOAD_IMM + LOOP + DMA store |
| Barrier + swap | 2 | 层间同步 |
| **总计** | **~180** | **< 256 ✓** |

余量 ~76 条，足够应对循环展开和 L2 加载开销。Q/K/V 共享 K 维度可合并 K-loop 进一步节省。

## Section 1: 分布式 MatMul — L2 广播 + K-tile 流式

### 问题

每个 PLLU 只有 local_dim (896/64=14) 个输入元素。MatMul 需要全部 hidden_dim=896 个输入。

### 方案

RISC-V 每 token 每层将完整输入向量写到 L2 共享区。每个 PLLU 在 K-loop 中从 L2 流式读取。

### 数据流

```
RISC-V → L2[INPUT_BASE]: 写 hidden_dim FP16 (一次/token/层)

每个 PLLU 的 K-loop:
  K_tile_0: DMA(L2→L1, 输入块) + DMA(DRAM→L1, 权重块) → MAC 累加
  K_tile_1: DMA(L2→L1, 下一块) + DMA(DRAM→L1, 下一块) → MAC 续累加
  ...
  K_tile_N: → MAC dequant → 输出
```

### 微程序变化

K prologue 前新增 L2→L1 输入加载：

```
DMA_REQ(L2→L1, 输入块)     # 新增: direction=2, src=L2 地址寄存器
DMA_REQ(DRAM→L1, 权重块)   # 已有: direction=0
DMA_WAIT
MAC_START                    # 已有
```

L2→L1 DMA: direction=2 (L2→L1)。L2 地址通过 src 寄存器直接指定（L2 方向下 base_sel 被忽略，由 sim/dma.py 直接使用 read_offset）。

### L1 布局调整

MAC 激活从 activation 区 (0x1000) 读取。L2 输入加载目标 = activation 区。R9 改为 activation_start/16。

### 实现点

| 文件 | 改动 |
|------|------|
| pllu_high.py | 新增 `InputLoadOp` (L2→L1 per K-tile) |
| dma_insertion.py | K prologue 前插入 InputLoadOp |
| op_lowering.py | InputLoadOp → DMA_REQ(direction=2); R9 改为 activation 区 |
| run_inference.py | prepare_pllu_l1: embedding 写 L2（非各 PLLU L1）|
| l1_layout.py | MAC 激活地址 = activation_start |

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
  K-loop: {
    DMA(L2→L1, 输入块)                  # 每个 M-tile 重新加载同一份输入
    DMA(DRAM→L1, 权重块)                # 不同 M-tile 的权重行 (R11 偏移)
    MAC_START → 8 个输出值
  }
  DMA(L1→L2): 存 8 个结果到 L2 输出汇聚区  # 按 M-tile 偏移
  R11 += m_tile_stride                  # 推进权重偏移
M_LOOP_END
DMA(L2→L1): 读回完整输出                # local_out 个值从 L2 回到 L1 output 区
```

### 输出汇聚区

L2[0x780000] 起，per-PLLU 分段: 448KB / 64 = 7KB/PLLU。最大 FFN 输出 76 × 2B = 152B，充裕。

### 实现点

| 文件 | 改动 |
|------|------|
| tile_expansion.py | 生成 per-PLLU M-loop (基于 local_out，非 IR M=seq_len) |
| op_lowering.py | M-loop 内: MAC 后 DMA store，loop 后 L2 read back |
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

RISC-V 每 token 更新 R2=pos。微程序用 R2 + 编译时常量计算 L2 偏移，DMA(L1→L2) 写 head_dim 个 FP16。

**AttentionScoreOp** (Q @ K_cache^T) — 动态 seq_len 循环

seq_len 随 token 增长，不能用 LOOP_START（imm 编译时固定）。
使用 **CMP_R + BRANCH_IF** 实现动态循环：

```
LOAD_IMM R_counter, 0
SCORE_LOOP:                             # label (PC 地址)
  L2→L1: 加载 8 个 K 向量 (8 × head_dim FP16)
  MAC: (8, head_dim) @ Q_h → 8 个 score
  DMA(L1→L2): 存 8 个 score 到临时区
  ADD_R R_counter, R_counter, 8
  CMP_R R_counter, R2                   # R2 = current_pos (seq_len)
  BRANCH_IF LT, SCORE_LOOP             # if counter < seq_len, loop
```

每次迭代 ~7 条指令。循环次数 = ceil(seq_len/8)，运行时确定。

**AttentionApplyOp** (score @ V_cache) — 同样动态循环

```
对每组 8 个历史 token:
  L2→L1: 加载 8 个 V 向量 + 对应 8 个 score
  MAC: 以 score 为"激活"，V 转置为"权重"
  累加到输出 (head_dim,)
```

### Head 分配与空闲 PLLU 处理

Qwen 0.5B: 14 个 Q head, 2 个 KV head, head_dim=64, 64 PLLUs。

**投影阶段** (Q/K/V/O): 全部 64 PLLU 参与分布式 matmul → BARRIER 同步。

**Attention 阶段**: 14 head 分配给 14 个 PLLU (每 PLLU 1 head)。
- 剩余 50 个 PLLU 空闲（22% 利用率，decode 场景可接受）。
- 空闲 PLLU 用 `CMP_R R1(pllu_id), threshold + BRANCH_IF` 跳过 attention 代码块，直接到 BARRIER。
- attention 结束后所有 PLLU 在 BARRIER 汇合，进入 O_proj。

**Attention → O_proj 数据搬运**: 14 个活跃 PLLU 将 attention 输出写到 L2 输出汇聚区，O_proj 从 L2 读取（复用 Section 1 的 L2 广播机制）。

GQA 共享: 7 个 Q head 共享 1 个 KV head。KV cache 按 KV head (2 个) 存储。每个 PLLU 知道自己对应哪个 KV head（编译时写入参数表）。

### KV Cache L2 布局

```
KV_BASE (0x100000) + layer * layer_stride
  layer_stride = 2(K+V) × max_seq × num_kv_heads × head_dim × 2B
               = 2 × 512 × 2 × 64 × 2 = 256KB/层
  24 层 × 256KB = 6MB ✓
```

### RoPE 地址计算

L2 RoPE 表在 0x700000。每个 position 的 cos/sin = 2 × head_dim × 2B = 256B。
使用寄存器计算: L2 地址 = RoPE_BASE_REG + R2 × stride。
RoPE_BASE_REG 在 init 序列加载（LOAD_IMM 14-bit 足够编码 0x700000/16 = 0x70000... 超出 14-bit）。
解决: 由 RISC-V 启动时写入专用寄存器（同 R3 param base 机制），或用两条 LOAD_IMM + SHL 组合。

---

## Section 4: FFN 完整化

### SwiGLU

Qwen 用 SwiGLU: gate + up + down，当前 tiny 只有 gate + down。

```
gate = silu(gate_proj(x_norm))    # 分布式 matmul + SiLU
up   = up_proj(x_norm)            # 分布式 matmul
h    = gate * up                  # VEC MUL
out  = down_proj(h)               # 分布式 matmul
```

gate 和 up 串行执行（共享输入，权重不同）。

**中间结果存放**: gate_proj 经 M-tiling 后完整结果在 L2 输出汇聚区，DMA 读回 L1[output_start]。然后对 L1 中的 gate 结果逐向量执行 SiLU（LUT），结果仍在 L1[output_start]。接着 up_proj M-tiling 完成后结果读回 L1[activation_start]。最后 VEC MUL 逐 8 元素: L1[output] * L1[activation] → L1[output]。需要 ceil(local_out/8) 次 VEC_OP。

### RMSNorm gamma 修复

当前 RMSNorm 缺少 γ (norm.weight) 乘法。

修复: RMSNorm SCALE 输出后，加载 per-PLLU γ 切片，VEC MUL 逐元素乘。

γ 切片由编译器在权重打包时按 PLLU 分片，存入 per-PLLU DRAM 权重区。地址由参数表新增 `gamma_offset` 字段提供。γ 只有 local_dim 个 FP16 (Qwen: 14×2B = 28B)，DMA 开销极小。

### linalg_to_pllu_high 扩展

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

### Embedding 和 LM Head

- **Embedding**: vocab=151936 × hidden=896 × 2B ≈ 260MB。RISC-V 从 DRAM 按 token_id 查表，写 896 FP16 到 L2[INPUT_BASE]。
- **LM head**: 896 × 151936 ≈ 260MB。RISC-V 执行 FP16 matmul（功能仿真器上慢但正确）。后续可优化为 PLLU 分布式 matmul。

---

## Section 6: 验收标准

| 指标 | 目标 |
|------|------|
| 编译 | Qwen 0.5B 单层 → .pllu，指令数 < 256 (预算 ~180) |
| 执行 | 24 层跑通到 HALT |
| 精度 | 单层 cos_sim > 0.99 vs HuggingFace FP16 |
| 文本 | 输入英文 prompt，输出语义连贯续写 |
| CLI | 实时逐 token 打印 |

## 实现步骤

| Step | 内容 | 依赖 | 可独立测试 |
|------|------|------|-----------|
| 1 | 分布式 matmul: L2 广播 + K-tile 流式 | 无 | tiny 模型全局 matmul 精度 |
| 2 | Per-PLLU M-tiling: MAC 循环 + L2 汇聚 | Step 1 | FFN local_out>8 正确输出 |
| 3 | Attention: 3 新 Op + KV cache + head 分配 + 动态循环 | Step 1,2 | 单头 attention 精度 |
| 4 | FFN 完整化: SwiGLU + RMSNorm gamma | Step 1,2 | Qwen FFN 精度 |
| 5 | Tokenizer + CLI + Qwen E2E | Step 1-4 | 文本生成质量 |

## 风险

| 风险 | 缓解 |
|------|------|
| 指令数超 256 | 预算 ~180，余量 76。Q/K/V 可合并 K-loop |
| Attention 动态循环性能 | CMP+BRANCH 每迭代 +2 条指令，可接受 |
| L2 带宽争用 (64 PLLU 同读) | L2 32-bank，输入数据分散在多 bank |
| LM head RISC-V 慢 | 功能验证优先，后续可移至 PLLU |
| KV cache 超 L2 (大 seq_len) | max_seq_len=512 时 6MB，本设计范围内可控 |
