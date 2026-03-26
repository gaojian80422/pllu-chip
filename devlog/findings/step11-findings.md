# Step 11 发现

## P0 已修: attention broad matcher 已落地，`Q` live-range 不再依赖 tail-only 假设

### 这一步修了什么

1. `linalg_to_pllu_high` 新增完整 attention matcher
   - 直接匹配：
     - `q_proj + bias`
     - `k_proj + bias`
     - `v_proj + bias`
     - raw `Q/K` RoPE DAG
     - `qk -> softmax -> value` tail
2. broad matcher 不再重排 `q/k/v` 的 Gemm 顺序
   - 因为投影顺序本身就是：
     - `proj_idx`
     - 参数表 slot
     - 运行时权重打包顺序
     的 ABI
3. 为了保住 `Q`，改成显式临时物化而不是改 Gemm 顺序
   - `q_proj + bias`
   - `dma_store_result(base_sel=2)` 把当前 `Q` shard 落到 per-PLLU ACT/L2 临时区
   - `k_proj + bias -> kv_store(K)`
   - `v_proj + bias -> kv_store(V)`
   - `input_load(base_sel=2)` 把 `Q` shard reload 回来
   - 再进入 dynamic `qk`

### 为这条路径补的基础设施

1. `InputLoadOp` 新增 `base_sel`
   - 普通加载默认仍是 `L2_DIRECT(base_sel=3)`
   - 现在也可以显式从 `DMA_BASE_ACT(base_sel=2)` 读回临时张量
2. `GemmOp/TiledGemmOp` 新增 `activation_source`
   - dynamic gemm 不再靠“这是 attention 所以猜它应该读 R5”
   - 而是显式区分：
     - `Q@K^T` 读 `R9`
     - `scores@V` 读 `R5`
3. 普通 `dma_store_result`
   - `base_sel=2/3` 时现在允许走 `L1 -> L2`
   - 不再只支持 `L1 -> DRAM`
4. 运行时
   - `setup_tile()` 现在给每个 PLLU 初始化 `DMA_BASE_ACT`
   - 指向各自的 `L2 output/temp` 区域

## 证据

- 基础回归：
  - `test_op_lowering.py`
  - `test_tile_expansion.py`
  - `test_dialect_bindings.py`
  共 `159` 项通过
- matcher 回归：
  - `test_linalg_to_pllu_high.py -k 'AttentionPattern or rope_model'`
  共 `5` 项通过
- 真实 Qwen slow gate：
  - `test_real_model_e2e.py::test_single_layer_linalg_to_pllu_high`
  - `test_real_model_e2e.py::test_single_layer_full_compile`
  共 `2` 项通过

### 真实 Qwen high IR 已变成什么样

现在 attention 前缀已不再是：

- `q gemm`
- `k gemm`
- `v gemm`
- 一串 generic elementwise
- tail-only attention

而是：

- `q gemm + bias`
- `dma_store_result base_sel=2 size=32`
- `k gemm + bias -> kv_store(K)`
- `v gemm + bias -> kv_store(V)`
- `input_load base_sel=2 size=32`
- dynamic `qk`
- `softmax`
- dynamic `value`

也就是说，`Q` 现在已经有了显式物化位置，不会再在进入 tail 前被 `k/v` 覆盖掉。

## 新结论

当前 blocker 已不再是“`linalg_to_pllu_high` 只能匹配 tail，`Q` live-range 丢失”。这条 compile 路径现在已经打通，且真实 Qwen 单层能编到 `.pllu`。

下一步应该回到**数值复测**：

1. 重新测 attention / `o_proj pre-bias` cosine
2. 如果误差仍大，优先检查：
   - KV cache 的 per-PLLU head/layout 语义
   - `RMSNorm` 的 global 统计缺失
3. broad matcher 本身在这一轮里已经不再是 P0 blocker
