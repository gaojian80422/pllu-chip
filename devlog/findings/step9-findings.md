# Step 9 发现

## P0 已修: dynamic attention 的基础 DMA/tiling/寄存器链路不再把 `attention -> o_proj` 直接打成全零

### 这一步修掉了什么

1. `tile_analysis` 在 `num_pllus > 0` 时不再把 `n < num_pllus` 算成 `m_local=0`
   - attention score 这种 `n=1` 的 gemm 以前会得到 `tile.m_tiles=0`
2. `tile_expansion` 的 `m_symbolic` 单 tile 现在用真实 `m_remainder`
   - 不再把单标量输出硬塞成 `m_size=8`
3. `dma_insertion_pass` 不再给 symbolic gemm 额外包一层 generic：
   - `InputLoadOp`
   - `DmaLoadWeightOp`
   - `DmaWaitHighOp + SwapBufferHighOp`
4. `op_lowering` 的数据搬运不再依赖脆弱的共享寄存器假设
   - 普通 `InputLoadOp` 改为显式 `load_imm R12, l2_offset`
   - `kv_store` 改为用 `R2 * KV_WRITE_SIZE` 推 `pos_write_offset`
   - `kv_read` 改用 `R12` scratch，不再覆盖 `R10`
   - KV dynamic gemm 改读：
     - `KV_K_HEAD_OFFSET / KV_V_HEAD_OFFSET`
     - `KV_WRITE_SIZE`
     而不是误读投影 `weight_offset/step`

### 证据

- 相关回归：
  - `test_dma_insertion.py`
  - `test_op_lowering.py`
  - `test_tile_analysis.py`
  - `test_tile_expansion.py`
  共 `132` 项通过
- 重新编译 Qwen 后：
  - `barrier 201` 后 gathered attention output 已不再全零
  - `o_proj` 前的输入重新可见
  - `pc223` 的 `o_proj pre-bias` 已非零

### 结论

这一步说明前面已经不是“DMA 完全没通”或“寄存器踩坏导致后段全零”的问题了。attention 数值仍不对，但 blocker 已经从**链路断掉**收敛到**attention 语义本身不保真**。

## P0 新聚焦: 当前 attention 仍然是 tail-only lowering，`Q` live-range 仍然丢失

### 现象

最新 ISA 中，attention 段仍是下面这个结构：

- `kv_read(K)` → 把 `K` 读到 `R9/L1[0x0000]`
- dynamic `qk` gemm → 再把 `K-cache` 读到 `R8`
- `softmax`
- `kv_read(V)` → 把 `V` 读到 `R9/L1[0x0000]`
- dynamic value gemm → 再把 `V-cache` 读到 `R8`

对应指令片段（`qwen_func_check14`）：

- `pc159-161`: `LOAD_L1 slot98` + `DMA_REQ ... src1=12, src2=9`  (explicit `kv_read(K)`)
- `pc162-166`: `LOAD_L1 slot98/100` + `DMA_REQ ... src1=7, src2=8` (dynamic qk gemm 内部 DMA)
- `pc184-186`: `LOAD_L1 slot99` + explicit `kv_read(V)`
- `pc187-191`: `LOAD_L1 slot99/100` + dynamic value gemm 内部 DMA

### 根因

`linalg_to_pllu_high` 现在仍只从 `qk-softmax-value` 的 tail 开始匹配 attention。

结果是：

- `Q` 在更早的 `q rope` 之后没有独立物化位置
- 到 tail 开始时，当前 `R5/L1[0x0000]` 已不是 `Q`
- explicit `kv_read` 又在 dynamic gemm 前把当前工作缓冲直接覆盖成 `K/V`

也就是说，现在的 attention 虽然“不再全零”，但本质上仍不是：

- `Q @ K^T`
- `softmax(scores) @ V`

而是把错误的当前缓冲参与了两次 dynamic gemm。

### 证据

- `attention` cosine 仍仅约 `0.10`
- `o_proj pre-bias` cosine 仍仅约 `0.50`
- `attention output` 虽已非零，但量级明显偏大：
  - sim: `[0.55, -0.05066, 0.08704, ...]`
  - ref: `[-0.00055, 0.01006, -0.03397, ...]`

## 下一步

优先级已经非常明确：

1. 把 attention composite 往前扩到 `q/k/v + rope + qk-softmax-value` 整段
2. 显式保住 `Q` 的物化位置，再决定 `K/V` 是 cache store 还是临时搬运
3. 只有在 `Q` live-range 修通后，`softmax` / `o_proj` / `FFN` 的数值分析才有意义
