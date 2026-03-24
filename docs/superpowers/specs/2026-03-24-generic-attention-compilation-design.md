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

**入口 2: torch-mlir (组件化 trace)** — 不把整层一次性送入 torch-mlir。而是分组件 trace，每个组件用最合适的工具：

| 组件 | 工具 | 原因 |
|------|------|------|
| Linear 投影 (q/k/v/o/gate/up/down) | torch-mlir | 干净的 linalg.matmul → GemmOp |
| RMSNorm | torch-mlir | 已有完整 pattern matching |
| SiLU / 激活函数 | torch-mlir | 已有 matcher |
| Attention 控制流 (KV cache 读写、Q@K^T、softmax、scores@V) | **frontend 直接生成** | torch-mlir 会碎片化 SDPA，无法保留语义 |

Frontend 根据 model config（num_heads, head_dim, max_seq_len 等）将各组件的 PlluHigh IR 拼装为完整层 IR。Attention 控制流部分直接生成 GemmOp(m_symbolic/k_symbolic) + SoftmaxOp(length_symbolic) + 数据搬运 Op，零 pattern matching。

**探测结论**: torch-mlir `export_and_import(output_type="linalg-on-tensors")` 无论是否传 decomposition_table，都自动将 SDPA 分解为 linalg 原语。SDPA 无法在 linalg 层级保留（详见 `devlog/findings/sdpa-probe-findings.md`）。

两条路径的 model config 来源：
- ONNX: 从模型 metadata 提取
- torch-mlir: 从 HuggingFace model.config 提取（已有机制）

## PlluHigh IR 变化

### GemmOp 新增 `m_symbolic` 和 `k_symbolic` 属性

Attention 中两种 matmul 的动态维度不同：

| 操作 | M | K | N | 动态维度 |
|------|---|---|---|---------|
| Q @ K_cache^T | seq_len (动态) | head_dim (静态) | 1 | M |
| scores @ V_cache | 1 | seq_len (动态) | head_dim (静态) | K |

因此 GemmOp 需要两个独立的符号化属性：

```python
GemmOp.build(m=512, k=64, n=1, precision=2, m_symbolic=2)
# Q @ K_cache^T: M=max_seq_len(上界), K=head_dim, m_symbolic=2 (R2=position)
# tile_expansion 对 M-loop 生成 BRANCH_IF 动态循环

GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2)
# scores @ V_cache: K=max_seq_len(上界), N=head_dim, k_symbolic=2 (R2=position)
# tile_expansion 对 K-loop 生成 BRANCH_IF 动态循环
```

- `m_symbolic=0, k_symbolic=0`（默认）：所有维度编译时常量 → LOOP_START
- `m_symbolic=N`（N>0）：M 维上界在寄存器 RN → M-loop 用 BRANCH_IF
- `k_symbolic=N`（N>0）：K 维上界在寄存器 RN → K-loop 用 BRANCH_IF

通用能力，不限于 attention——任何运行时可变维度的 matmul 都可使用。

### SoftmaxOp 新增 `length_symbolic` 属性

现有 SoftmaxOp 无属性，硬编码 reduce 8 个 lane。Attention 中 softmax 作用于 seq_len 个 scores，长度运行时变化。

```python
SoftmaxOp.build(length_symbolic=2)
# length_symbolic=0 (默认): 静态长度，用现有 reduce 逻辑
# length_symbolic=N (N>0): 长度在寄存器 RN → 动态 reduce 循环
```

lowering 中 `_lower_softmax` 检测 `length_symbolic`：非零时生成 CMP_R + BRANCH_IF 循环包裹 reduce_max / reduce_sum 操作。

### 不新增 Op

现有 Op 覆盖所有 attention 场景：

| Attention 步骤 | 使用的现有 Op | 说明 |
|----------------|--------------|------|
| Q/K/V/O 投影 | GemmOp | 标准 matmul，权重由 dma_insertion 从 DRAM 加载 |
| RoPE | RopeOp | 已有 |
| KV cache 写 L2 | DmaStoreResultOp | 通用 L1→L2，frontend 计算 L2 地址 |
| K_cache L2→L1 加载 | InputLoadOp | 通用 L2→L1 |
| Q @ K_cache^T | GemmOp(m_symbolic=R2) | 动态 M 维 |
| Softmax | SoftmaxOp(length_symbolic=R2) | 动态长度 |
| scores @ V_cache | GemmOp(k_symbolic=R2) | 动态 K 维 |
| 残差连接 | ElementwiseOp("add") | 已有 |

### 现有 AttentionOp 处置

`pllu_high.py` 中原有的 `AttentionOp`（高层复合 Op）保留不动。它设计为被前端分解为原语，不经过后端 lowering，与本设计不冲突。

## Frontend 展开逻辑

Frontend 采用**组件化 trace + 拼装**策略。各 Linear 投影和 norm 通过 torch-mlir 独立 trace 得到 GemmOp/RmsNormOp；attention 控制流（KV cache 读写、动态 matmul、softmax）由 frontend 根据 model config 直接生成 PlluHigh ops。最终将所有组件的 IR 按层结构拼装。

注意：数据搬运 Op（InputLoadOp、DmaStoreResultOp）由 frontend 在 attention 序列中显式插入，因为 attention 的数据流（L2 KV cache）不同于标准 GemmOp（DRAM 权重），dma_insertion pass 无法自动推导。这是 frontend 的合法职责。

```
# 1. Q/K/V 投影 (标准 GemmOp，dma_insertion 自动插入 DRAM→L1 权重 DMA)
GemmOp(m=1, k=hidden_dim, n=hidden_dim, precision=2)    # q_proj
GemmOp(m=1, k=hidden_dim, n=kv_dim, precision=2)        # k_proj
GemmOp(m=1, k=hidden_dim, n=kv_dim, precision=2)        # v_proj

# 2. RoPE
RopeOp(head_dim=head_dim, rope_dim=head_dim)

# 3. KV cache 写入 (通用 L1→L2 store，地址由 frontend 从 L2Layout 计算)
DmaStoreResultOp(src_addr=..., dst_offset=..., size=kv_dim*2, base_sel=1)  # K → L2
DmaStoreResultOp(src_addr=..., dst_offset=..., size=kv_dim*2, base_sel=1)  # V → L2

# 4. Attention score: Q @ K_cache^T (动态 M)
InputLoadOp(l2_offset=..., size=8*head_dim*2)            # K_cache 块 L2→L1
GemmOp(m=max_seq_len, k=head_dim, n=1, precision=2,
       m_symbolic=2)                                     # R2=position

# 5. Softmax (动态长度)
SoftmaxOp(length_symbolic=2)                             # R2=position

# 6. Attention apply: scores @ V_cache (动态 K)
InputLoadOp(l2_offset=..., size=8*head_dim*2)            # V_cache 块 L2→L1
GemmOp(m=1, k=max_seq_len, n=head_dim, precision=2,
       k_symbolic=2)                                     # R2=position

# 7. O 投影 + 残差
GemmOp(m=1, k=hidden_dim, n=hidden_dim, precision=2)    # o_proj
ElementwiseOp("add")                                     # 残差连接
```

ONNX 入口：`Attention` op → 相同展开逻辑。

## 后端变化

### tile_expansion: 支持 m_symbolic / k_symbolic

**静态维度**（现有逻辑不变）：

```python
if k_tiles >= 3:
    TileLoopOp.build(dim="k", count=k_tiles-2, ...)  # → LOOP_START
    TiledGemmOp.build(...)
    TileLoopEndOp.build(dim="k")                       # → LOOP_END
```

**动态维度**（新增分支）：

tile_expansion 检测 `k_symbolic` 或 `m_symbolic` 非零时，对应维度的循环不生成 TileLoopOp/TileLoopEndOp，改为标记 TiledGemmOp 携带 `symbolic_reg` 属性。op_lowering 看到该属性后生成动态循环。

op_lowering 生成的指令序列（以 K 维动态为例）：

```
LOAD_IMM R15, 0               # R15 = 循环计数器
NOP                            # 循环顶部标记 (BRANCH_IF 目标)
  DMA_REQ (L2→L1)             # 加载一块数据
  DMA_WAIT
  MAC_CONFIG + MAC_START       # 计算一个 tile
  LOAD_IMM R4, tile_size
  ADD_R R15, R15, R4           # counter += tile_size
  CMP_R R4, R15, R2, 0        # R4 = (R15 < R2) ? 1 : 0
  BRANCH_IF R4, -7             # if R4 != 0, jump back to NOP
```

注意：BRANCH_IF 的 ISA 格式是 `BRANCH_IF src1, imm`（R[src1] != 0 则 PC += sign_extend(imm)），不支持条件码。需要 CMP_R 先将比较结果写入寄存器，再 BRANCH_IF 测试该寄存器。

**寄存器分配**：动态循环计数器使用 R15。R15 在现有代码中用于 LOOP_START/END 的硬件循环计数器。当 symbolic 循环存在时，不使用硬件循环（不生成 LOOP_START），R15 空闲可用。如果 symbolic 循环与 M-loop（LOOP_START）嵌套，M-loop 使用硬件循环计数器（不占 GPR），不冲突。

### tile_analysis

对 `k_symbolic > 0` 的 GemmOp：
- 仍用 `k`（max_seq_len）计算 K-tiling 上界参数（k_tile_size 用于 L1 分配）
- `k_tiles` 标记为"运行时确定"，tile_expansion 据此生成动态循环而非固定展开
- 对 `m_symbolic > 0` 同理

### l1_allocation / dma_insertion / op_lowering

不变。按 op 类型机械处理。dynamic 循环的生成完全在 tile_expansion + op_lowering 中完成。

## Head 分配与 PLLU 调度

Attention 阶段只有 num_heads 个 PLLU 活跃（Qwen: 14/64）。

这是**推理驱动的调度决策**，不是编译器的：
- 推理驱动设置每个 PLLU 的 R1=pllu_id
- 微程序用 CMP_R R1 + BRANCH_IF 跳过非活跃 PLLU 的 attention 代码
- 这段 CMP/BRANCH 由 frontend 在 IR 中生成（CondBranchOp 已有）

## 验证计划

1. **IR roundtrip**: GemmOp m_symbolic/k_symbolic、SoftmaxOp length_symbolic 属性读写
2. **tile_expansion 动态循环**: k_symbolic > 0 时不生成 TileLoopOp，生成带 symbolic_reg 的 TiledGemmOp
3. **op_lowering 动态循环**: symbolic_reg 存在时生成 CMP_R + BRANCH_IF 序列（验证指令数和偏移量）
4. **SoftmaxOp 动态长度**: length_symbolic > 0 时生成循环 reduce
5. **tiny 模型回归**: 不受影响（所有 symbolic 属性默认 0）
6. **数值精度**: 动态循环 GemmOp 输出 vs numpy 参考值 cos_sim > 0.99（用仿真器验证）
7. **Qwen 单层 E2E**: 完整层编译 + 仿真器执行

## 实现点总览

| 文件 | 改动 |
|------|------|
| `compiler/python/pllu/dialects/pllu_high.py` | GemmOp +m_symbolic/k_symbolic, SoftmaxOp +length_symbolic |
| `compiler/python/pllu_compiler/frontend/torch_mlir_importer.py` | SDPA 不分解或检测分解后子图，展开为 PlluHigh |
| `compiler/python/pllu_compiler/passes/tile_expansion.py` | symbolic > 0 时生成动态循环标记 |
| `compiler/python/pllu_compiler/passes/op_lowering.py` | 动态循环 → CMP_R + BRANCH_IF 指令生成 |
| `compiler/tests/pytest/test_dialect_bindings.py` | symbolic 属性 roundtrip 测试 |
| `compiler/tests/pytest/test_tile_expansion.py` | 动态循环生成测试 |
| `compiler/tests/pytest/test_op_lowering.py` | CMP_R + BRANCH_IF 指令验证 |
