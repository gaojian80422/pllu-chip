# 通用 Attention 编译路径设计

## 目标

让 PLLU-T1 编译器通过通用机制支持所有 Transformer attention 变体（MHA/GQA/MQA），不在编译器后端引入算法特定逻辑。

## 不做什么

- 不创建算法命名的专用 Op（如 ~~AttentionScoreOp~~）
- 不在后端做 attention pattern matching
- 不新增配置格式（用现有 model metadata）
- 不修改现有后端 pass 的通用性

## 设计原则

| 层 | 职责 | 允许 | 禁止 |
|----|------|------|------|
| PlluHigh Op | 纯数学语义 | M/K/N/precision | 数据位置、硬件寄存器 |
| 数据搬运 Op | 显式内存操作 | 通用 L2Load/L2Store | 算法命名的搬运 |
| Lowering Pass | 硬件决策 | 按 op 参数决定策略 | 按算法类型分支 |
| Frontend | 语义知识 | 模型结构、标注生成 | 生成硬件指令 |

## 双入口架构

两种前端长期并存，产出相同 PlluHigh IR：

**入口 1: ONNX** — `Attention` / `RotaryEmbedding` 等 opset 23+ 高级算子天然带语义，frontend 直接展开为通用 PlluHigh ops。

**入口 2: torch-mlir** — 修改 decomposition table，不分解 `scaled_dot_product_attention`（SDPA）。importer 遇到 SDPA 时根据 model config 自行展开。其余算子（matmul、softmax、elementwise 等）继续走现有 linalg pattern matching。

两条路径的 model config 来源：
- ONNX: 从模型 metadata 提取
- torch-mlir: 从 HuggingFace model.config 提取（已有机制）

## PlluHigh IR 变化

### GemmOp 新增 `k_symbolic` 属性

```python
GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2)
#                                              ^^^^^^^^^^
# k_symbolic=0 (默认): K 维编译时常量 → LOOP_START
# k_symbolic=N (N>0): K 维上界在寄存器 RN → BRANCH_IF 动态循环
```

这是唯一的 IR 变化。通用能力，不限于 attention——任何运行时可变维度的 matmul 都可使用。

### 不新增 Op

现有 Op 覆盖所有 attention 场景：

| Attention 步骤 | 使用的现有 Op |
|----------------|--------------|
| Q/K/V/O 投影 | GemmOp (data_source=DRAM，已有路径) |
| RoPE | RopeOp (已有) |
| KV cache 写 L2 | DmaStoreResultOp (通用 L1→L2) |
| K_cache L2→L1 加载 | InputLoadOp (通用 L2→L1) |
| Q @ K_cache^T | GemmOp(k_symbolic=R2) |
| Softmax | SoftmaxOp (已有) |
| scores @ V_cache | GemmOp(k_symbolic=R2) |
| 残差连接 | ElementwiseOp("add") (已有) |

## Frontend 展开逻辑

torch-mlir importer 遇到 SDPA op 时，根据 model config 生成以下 PlluHigh IR 序列：

```
# 1. Q/K/V 投影 (标准 GemmOp，权重从 DRAM)
GemmOp(m=1, k=hidden_dim, n=hidden_dim, precision=2)    # q_proj
GemmOp(m=1, k=hidden_dim, n=kv_dim, precision=2)        # k_proj
GemmOp(m=1, k=hidden_dim, n=kv_dim, precision=2)        # v_proj

# 2. RoPE
RopeOp(head_dim=head_dim, rope_dim=head_dim)

# 3. KV cache 写入 (通用 L1→L2 store)
DmaStoreResultOp(src_addr=output_start, dst_offset=0,
                 size=kv_dim*2, base_sel=1)              # K → L2
DmaStoreResultOp(src_addr=output_start, dst_offset=0,
                 size=kv_dim*2, base_sel=1)              # V → L2

# 4. Attention score: Q @ K_cache^T
InputLoadOp(l2_offset=0, size=8*head_dim*2)              # K_cache L2→L1
GemmOp(m=1, k=max_seq_len, n=1, precision=2,
       k_symbolic=2)                                     # R2=position

# 5. Softmax
SoftmaxOp()

# 6. Attention apply: scores @ V_cache
InputLoadOp(l2_offset=0, size=8*head_dim*2)              # V_cache L2→L1
GemmOp(m=1, k=max_seq_len, n=head_dim, precision=2,
       k_symbolic=2)                                     # R2=position

# 7. O 投影 + 残差
GemmOp(m=1, k=hidden_dim, n=hidden_dim, precision=2)    # o_proj
ElementwiseOp("add")                                     # 残差连接
```

ONNX 入口：`Attention` op → 相同展开逻辑。

注意：上述 IR 中的 l2_offset、base_sel 等数据搬运参数由 frontend 根据 model config 计算，**不是硬编码**。例如 KV cache 的 L2 地址由 `L2Layout.kv_cache_base + layer_idx * stride` 算出。

## 后端变化

### tile_expansion: 支持 k_symbolic

现有逻辑：

```python
if k_tiles >= 3:
    TileLoopOp.build(dim="k", count=k_tiles-2, ...)  # LOOP_START
    ...
    TileLoopEndOp.build(dim="k")                       # LOOP_END
```

新增分支：

```python
if k_symbolic > 0:
    # 动态循环: CMP_R + BRANCH_IF
    # 不生成 TileLoopOp/TileLoopEndOp
    # 改为生成: LOAD_IMM R_counter + NOP(loop_top) + ... + CMP_R + BRANCH_IF
```

具体指令序列：

```
LOAD_IMM R_counter, 0
LOOP_TOP:                              # NOP 标记
  InputLoadOp(...)                     # L2→L1 加载一块数据
  DmaLoadWeightOp(...)                 # 如需要，加载权重
  MAC_CONFIG + MAC_START               # 计算
  ADD_R R_counter, R_counter, tile_size
  CMP_R R_counter, R_{k_symbolic}      # 比较计数器 vs 运行时上界
  BRANCH_IF LT, LOOP_TOP              # 未完成则继续
```

这段逻辑不含任何 attention 特定代码——它是"GemmOp 的 K 维是动态的"的通用处理。

### 其余 pass 不变

- **tile_analysis**: 对 k_symbolic > 0 的 GemmOp，用 `k`（max_seq_len）做上界计算 K-tiling 参数
- **l1_allocation**: 不变（按 k_tile 大小分配 L1 空间）
- **dma_insertion**: 不变（在 GemmOp 前插 InputLoadOp、DmaLoadWeightOp）
- **op_lowering**: 不变（机械翻译每个 op）

## Head 分配与 PLLU 调度

Attention 阶段只有 num_heads 个 PLLU 活跃（Qwen: 14/64）。

这是**推理驱动的调度决策**，不是编译器的：
- 推理驱动设置每个 PLLU 的 R1=pllu_id
- 微程序用 CMP_R R1 + BRANCH_IF 跳过非活跃 PLLU 的 attention 代码
- 这段 CMP/BRANCH 由 frontend 在 IR 中生成（CondBranchOp 已有）

## 验证计划

1. GemmOp k_symbolic roundtrip 测试
2. tile_expansion 动态循环生成测试
3. tiny 模型回归（不受影响，无 k_symbolic）
4. 单独的 attention GemmOp 编译测试（k_symbolic=2，验证 BRANCH_IF 生成）
5. Qwen 单层 E2E 编译测试

## 实现点总览

| 文件 | 改动 |
|------|------|
| `pllu_high.py` | GemmOp 新增 k_symbolic 属性（默认 0） |
| `torch_mlir_importer.py` | SDPA 不分解，新增 SDPA → PlluHigh 展开逻辑 |
| `tile_expansion.py` | k_symbolic > 0 时生成 BRANCH_IF 动态循环 |
| `test_tile_expansion.py` | 动态循环测试 |
| `test_dialect_bindings.py` | k_symbolic roundtrip 测试 |
