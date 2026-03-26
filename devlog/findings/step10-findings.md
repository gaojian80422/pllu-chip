# Step 10 发现

## P0 已修: 普通 `InputLoadOp` 与 KV dynamic gemm 的基础地址/激活语义已明确化

### 这一步修了什么

1. 普通 `InputLoadOp`
   - 现在显式编码为 `base_sel=3 (L2_DIRECT)`
   - `l2_offset` 语义固定为**绝对 L2 偏移**
   - 不再偷用 `base_sel=0` 的隐式 DMA_BASE 状态
2. KV dynamic gemm
   - `MAC_START` 现在从 `R5/output` 取 activation
   - 不再固定从 `R9/activation` 取值

### 为什么这是必须的

attention 里的两条 dynamic gemm（`qk` 和 `scores@V`）语义上都应该把“当前算好的张量”放在当前工作缓冲：

- `qk`：当前输入应是 `Q`
- `scores@V`：当前输入应是 `softmax(scores)`

这两者都天然更接近 `R5/output`，而不是 `R9` 里某个前序 DMA 留下的激活缓冲。

### 证据

- 新增/更新回归后：
  - `test_op_lowering.py`
  - `test_dma_insertion.py`
  - `test_tile_analysis.py`
  - `test_tile_expansion.py`
  共 `133` 项通过
- ISA 已验证两条 dynamic gemm 都变成：
  - `MAC_START ..., src2=5`

## P0 新结论: 当前 blocker 已不是 tail 内部的小修补，而是 attention 入口前的数据本体就不对

### high IR 现状

最新 `linalg_to_pllu_high` 产出的 attention 前半段仍是：

- `q gemm + bias`
- `k gemm + bias`
- `v gemm + bias`
- `8` 条 generic `elementwise`
- `kv_store(K/V) + dynamic qk/value tail`

也就是说：

- `Q/K` 的 RoPE DAG **没有**被识别为 `RopeOp`
- 它们只是按普通 `mul/neg/add` 逐条落成了 elementwise op

### 这意味着什么

因为 `q/k/v` 是顺序写同一个当前工作缓冲的：

1. `q_proj` 结果会被 `k_proj/v_proj` 覆盖
2. 后面的 `Q/K` raw RoPE generic 又继续覆盖同一个缓冲
3. 进入 attention tail 时，当前 `R5` 里已经不是一个明确的 `Q`

单步探针也证实了这一点：

- `pc168`（第一个 dynamic `qk` gemm 前）读取到的 `R5/L1[0x0000]`
- 与真实 `Q[:14]` cosine 只有 `~0.34`
- 与真实 `K[:14]` cosine 甚至接近 `0`

所以当前问题已经不再是：

- “KV DMA 有没有读对”
- “`o_proj` 输入是不是又被断链”

而是 attention tail 开始之前，**输入就已经不是对的张量了**。

## 下一步

下一步应直接做 broad matcher 重排，而不是继续在 tail 上补丁：

1. 吞掉 `q/k/v + raw RoPE DAG + qk-softmax-value` 整段
2. 在 high IR 中重排成：
   - `K gemm+bias+rope -> kv_store(K)`
   - `V gemm+bias -> kv_store(V)`
   - `Q gemm+bias+rope -> dynamic qk`
   - `softmax -> dynamic value`
3. 这样 `Q` 和 `scores` 都可以自然留在 `R5/output`，无需再用错误的 explicit `kv_read` 覆盖当前缓冲
