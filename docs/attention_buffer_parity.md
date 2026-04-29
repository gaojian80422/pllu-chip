# Attention Dual-Buffer Parity 协议

> 本文档规范化 attention lowering 中 V/K/Q 三条 KV-cache 写入路径的 SwapBuffer
> 配对规则。修改 attention lowering 之前必读，以避免重蹈 RT-SIM-1 P0 阻塞 (Step
> 132–141, ~17h debug)。

## 1. PLLU dual-buffer 协议简介

每个 PLLU 的 L1 SRAM 是双端口、双缓冲：

- **物理布局**: 64KB 单端口 SRAM, 8 banks × 8KB. 物理地址 bit15 区分 "低 32KB / 高
  32KB" 两个半区。
- **active_buf XOR 地址 bit15**: 每次访存的最终物理地址 = `addr ^ (active_buf << 15)`。
- **Port A vs Port B 反相**: 计算端口 (A) 和 DMA 端口 (B) 在同一周期看到的 active_buf
  位**互为相反**：
  - `active_buf=0`: A 访问低 32KB (计算半区), B 访问高 32KB (DMA 半区)。
  - `active_buf=1`: A 访问高 32KB, B 访问低 32KB。
  - 计算和 DMA 永远访问**不同的物理半区**，零冲突。
- **`SWAP_BUFFER` 指令** (opcode `011010`): 翻转 `active_buf` bit。计算半区 ⇄ DMA
  半区角色对调，相当于 "上一次 DMA 写完的数据现在变成计算可读的输入"。

### 1.1 编程约束

| 操作 | 写入半区 | 读取半区 |
|---|---|---|
| `InputLoadOp` (DMA in) | DMA 半区 (Port B 写) | — |
| `DmaStoreResultOp` (DMA out) | — (内部含 `SWAP+DMA+SWAP`) | 计算半区 (Port B 读, 当 active_buf=1 时低 32KB) |
| GEMM / VEC / RoPE 等计算 op | 计算半区 (Port A) | 计算半区 (Port A) |

**关键不变量**: 一个 op 写入数据后，下一个使用该数据的 op 必须看到对的 active_buf 极性。
不一致会导致读到 "对面半区" 的旧数据 (上一轮残留) — 仿真表现为 cos 突然垮掉。

### 1.2 `DmaStoreResultOp` 内部展开

KV-cache 路径中 `DmaStoreResultOp` 是复合宏，展开为 `SWAP_BUFFER → DMA_REQ →
SWAP_BUFFER`：

1. 第 1 个 SWAP: 把"刚被计算写好的数据"翻到 DMA 半区，让 DMA 可读。
2. DMA_REQ: Port B 读 L1 → 写 L2 (KV cache 区)。
3. 第 2 个 SWAP: 翻回原 parity，保持后续 op 的 active_buf 不变。

**因此**: 在 `DmaStoreResult` 之前，被它消费的数据必须位于**计算半区**。

## 2. V / K / Q 三条路径的 SwapBuffer 配对规则

### 2.1 K path (有 RoPE)

```
GemmOp (K_proj)                       # 写到计算半区
BarrierHighOp(ATTN_K_HEAD_REMAP)
InputLoadOp(K_h_buf, base_sel=3)      # 从 L2 attention head buffer DMA 进来 → DMA 半区
SwapBufferHighOp                      # 翻 → K_h 在计算半区, RoPE 可读
RopeOp                                # 计算半区原地修改
                                      # !!! 这里不要再 Swap !!!
DmaStoreResultOp(kv_store=1)          # 内部 SWAP+DMA+SWAP, 读计算半区 K_h_rot 写 KV cache
```

**陷阱 (Step 141 修复)**: 在 RoPE 之后插一个额外 SwapBuffer 会让 `DmaStoreResult`
内部第一个 SWAP 翻到错误半区, DMA 读到 K_proj 残值 (仅 `kv_dim/num_pllus` 个有效
元素), 后续 token 的 attention 全错。

### 2.2 V path (无 RoPE)

```
GemmOp (V_proj)
BarrierHighOp(ATTN_V_HEAD_REMAP)
InputLoadOp(V_h_buf, base_sel=3)      # → DMA 半区
SwapBufferHighOp                      # !!! 必须有 !!! 把 V_h 翻到计算半区
DmaStoreResultOp(kv_store=2)          # 内部 SWAP+DMA+SWAP, 读计算半区 V_h
```

**陷阱 (Step 136 / Step 140 修复)**: 缺少这条 SwapBuffer 时，`InputLoad` 写在 DMA
半区, `DmaStoreResult` 内部第一个 SWAP 把那块翻到 DMA 角色再读, 但读到的是 **V_proj
原值的残留**, 不是 head-buffer 重映射后的 `V_h`。结果 KV cache V 大部分被旧 L1
残值覆盖, multi-token attention 输出垮掉。

V 与 K 的差异: K path 末尾有 RoPE (相当于一次"额外的内部 swap"), V path 没有 RoPE,
必须**显式补一个 Swap** 才能对齐 `DmaStoreResult` 的内部展开。

### 2.3 Q path (有 RoPE, 不写 KV)

```
GemmOp (Q_proj)
BarrierHighOp(ATTN_Q_HEAD_REMAP)
InputLoadOp(Q_h_buf, base_sel=3)
SwapBufferHighOp                      # 翻 → Q_h 在计算半区
RopeOp
SwapBufferHighOp                      # 再翻一次, 让 attention LOOP 进入时 parity 对
GemmOp (Q × K^T, attention loop)
SoftmaxOp
GemmOp (S × V, attention loop)
```

Q 不进 KV cache, 直接喂 attention loop, 两个 SwapBuffer 包夹 RoPE 是为了保证
进入下游 GEMM 时和原始 active_buf 极性一致。

### 2.4 SwapBuffer 计数公式

| 路径 | InputLoad 后 Swap | RoPE 后 Swap | 内部 DMA 路径 SWAP |
|---|---|---|---|
| K (RoPE + KV-store) | 1 | **0** | 2 (在 `DmaStoreResult` 中) |
| V (KV-store, no RoPE) | **1** | n/a | 2 (在 `DmaStoreResult` 中) |
| Q (RoPE, no KV-store) | 1 | 1 | 0 |

**总规则**: KV-store 路径，从 GemmOp 输出到 `DmaStoreResult` 之间，奇数次 Swap +
RopeOp 计为一次"中性变换"。这样 `DmaStoreResult` 内部第一次 SWAP 看到的是计算半区
最新数据。

## 3. Helper 与 Inline 双路径同步

attention lowering 在两处实现同一序列:

| 路径 | 位置 | 适用模型 |
|---|---|---|
| Helper `_emit_attention_full_ops` | `linalg_to_pllu_high.py:93-183` | parallel residual (Pythia / GPT-NeoX) |
| Inline `if op_type == "attention_full"` | `linalg_to_pllu_high.py:1755-1842` | sequential residual / GQA (Llama / Qwen / SmolLM2) |

**约束**: 两条路径对 V/K/Q 三段 SwapBuffer 序列必须**完全对称**。任何一边修改都
必须同步另一边, 否则一个架构 PASS 而另一个 FAIL (Step 136 修了 helper 但漏了
inline, 导致 SmolLM2 残留 bug 直到 Step 140)。

**重构建议 (P3)**: 长期应抽出共享 helper, 由两处调用同一个函数。当前因 helper
里只覆盖 parallel-residual 的算子图差异，临时保留双路径，但每次改动**必须**两处
对照修改。

## 4. 历史 bug + 修复 commits

| Step | Commit | 路径 | 问题 | 修复 |
|---|---|---|---|---|
| 131 | `35cb2035` | LUT 分配 | SoftmaxOp 只占 1 LUT slot, 与 RmsNorm 共用导致后续 -1 偏移, GeLU 加载到 rsqrt slot | LUT 分配 SoftmaxOp 占 2 slot (`exp + recip`) |
| 136 ★ | `942e7929` | V helper | V InputLoad 后缺 Swap, DmaStoreResult 读到 V_proj 残值 | helper 加 SwapBufferHighOp |
| 140 ★ | `9d2feb06` | V inline | 同 Step 136 fix 应用到 sequential residual 路径 | inline 加 SwapBufferHighOp |
| 141 ★ | `6eaa5fb8` | K helper + inline | K RoPE 后多余 Swap, multi-token KV cache 错位 | 删除 K RoPE 后 Swap (双路径) |

## 5. 调试 checklist (修改 attention lowering 之前/之后必须做)

修改本文档涉及的 SwapBuffer 序列时, 严格按此清单验证:

1. **不要只看 single-token cos** — fused attention seq_len=1 时 softmax weight=1,
   K/V cache 错也不显性 (Step 139 教训)。
2. **5-token prefill final logits cos** vs HF fp32 必须 ≥ 0.99。
3. **Strict argmax match** vs HF top-1 (5-token) — 通过才算闭环。
4. **多架构验证** (至少跑 1 个 parallel-residual + 1 个 sequential-residual):
   - Pythia-70m (gpt_neox parallel, MHA 8H)
   - SmolLM2-135M (llama sequential, GQA 9:3)
   - 推荐再跑 1 个: Qwen2.5-0.5B / TinyLlama-1.1B
5. **`sim/test/` regression**: `python -m pytest sim/test/ -v` 必须 0 fail。
6. **active_buf trace** (如果 cos 仍然差): 用 `_run_single_token_attention(...,
   capture_per_layer=True)` + cycle-tick L1 dump 看半区物理写读位置。

参考调研脚本 (保留供回归调试):

- `/tmp/claude-0/step136b_inputload_dma.py` — V InputLoad DMA 写位置抓取
- `/tmp/claude-0/step139_layer_drift.py` — 多 layer + final logits 对比 HF
- `/tmp/step145_drift.py` — 同模板, 支持 `--model/--dir` 任意模型

## 6. 验收基线 (Step 141 闭环)

| 模型 | 架构 | layer 0 cos | final logits cos (5-token) | strict argmax |
|---|---|---|---|---|
| Pythia-70m | gpt_neox parallel MHA, 6L | 0.999 | 1.0000 | True |
| SmolLM2-135M | llama sequential GQA, 30L | 1.0 | 0.9936 | True |

## 7. 相关 findings

- `devlog/findings/step131-rt-sim-1-fix-lut-allocation.md`
- `devlog/findings/step136-rt-sim-1-FIXED-v-swapbuffer.md`
- `devlog/findings/step140-rt-sim-1-llama-gqa-fix.md`
- `devlog/findings/step141-rt-sim-1-llama-multitoken.md`
- `devlog/findings/step142-rt-sim-1-closure-summary.md`
