# Step 4 发现

## P0 已修: `q_proj/k_proj/v_proj` 的 bias add 之前一直在加错数据

### 根因

Qwen 单层 linalg IR 中，`q/k/v` 投影后的 `add` 不是 residual add，而是典型的 1D bias 广播：

- `tensor<1x1x896xf16> + tensor<896xf16> -> tensor<1x1x896xf16>`
- `tensor<1x1x128xf16> + tensor<128xf16> -> tensor<1x1x128xf16>`

旧实现把所有 `pllu_high.elementwise "add"` 都统一降为：

- `VEC_OP R5 = R5 + R6`

其中 `R6` 指向 residual buffer，不是 bias DMA 缓冲，所以 `q/k/v` 三处都在加错数据。

### 修复

1. `linalg_to_pllu_high.py`
   - 新增 bias broadcast matcher
   - 对 `tensor + 1D bias` 广播 add 生成显式 `pllu_high.bias_add`
2. `scripts/run_inference.py`
   - per-PLLU packed layer 改为 `gamma 前缀 + q/k/v bias 前缀 + projection tiles`
3. `scripts/compile_model.py`
   - 参数表新增 `BIAS_OFFSET_BASE`
   - 生成 q/k/v bias 的 per-PLLU packed offset
4. `op_lowering.py`
   - `BiasAddOp` 降为 `LOAD_L1 bias_offset + DMA_REQ + chunked VEC_ADD`
   - 尾块通过 `lane_mask` 覆盖（Qwen q_proj tail mask = `0x3F`）

### 证据

- 定向 linalg 测试中，broadcast bias add 已输出 `pllu_high.bias_add`
- 真实 Qwen 单层高层 IR 已变为：
  - `pllu_high.bias_add 896, 64`
  - `pllu_high.bias_add 128, 64`
- 低层 IR 中，首个 q bias 路径已变为：
  - `LOAD_L1 slot=BIAS_OFFSET_BASE`
  - `DMA_REQ imm=2`
  - 第二个 chunk 的 `VEC_OP imm=1008`（`lane_mask=0x3F`, add）

## P1: 真实 compile 路径里 wrapper 若不透传 `config`，高层会静默退化

### 现象

单测都通过后，直接对真实 Qwen 单层做 compile 抽查，发现高层 IR 仍然是：

- `pllu_high.bias_add 896, 1`

而不是预期的 `896, 64`。

### 根因

真实 compile 路径不是直接把 HuggingFace 模型传给 `TorchMlirImporter`，而是先包了一层：

- `QwenLayerWrapper(decoder_layer, rotary_emb)`

这个 wrapper 没把外层 `hf_model.config` 透传进去，导致 importer 的 `_build_model_config()` 返回 `None`，`BiasAddOp` 的 `num_pllus` 回退成了默认值 1。

### 修复

- 在 `scripts/compile_model.py` 的 `QwenLayerWrapper` 上挂载 `self.config = hf_model.config`
- 同步更新 `test_real_model_e2e.py` 里的 Qwen wrapper，保持测试与真实 compile 路径一致

### 证据

修复后真实 Qwen 单层高层 IR 已恢复为：

- `pllu_high.bias_add 896, 64`
- `pllu_high.bias_add 128, 64`

## P1: naive bias lowering 一度重新触发 IRAM overflow

### 现象

最初实现 bias DMA + chunked add 后，Qwen 单层指令数从 `242` 增加到 `263`，重新超过 256 条 IRAM 上限，`debug_e2e` 直接在加载微程序阶段崩掉。

### 根因

初版 bias lowering 为每个 chunk 都显式生成：

- `load_imm output_slot`
- `load_imm bias_slot`
- `vec_op`

同时 `store_tile_result` / `tile_loop_end` 继续反复占用 `R4`，导致 bias add 还要额外重装 scratch 基址。

### 修复

- `store_tile_result` 与 `tile_loop_end` 改用 `R12` 作为临时 slot/length 寄存器
- 保持 `R4` 长时间固定指向 bias/gamma scratch 基址
- bias add 第一个 chunk 直接复用：
  - `R5 = output slot 0`
  - `R4 = scratch slot 0`

### 证据

- Qwen 单层指令数已从 `263` 压回 `254`
- 重新能装入 IRAM 并完成 `debug_e2e`

## 仍未闭环的 P0

1. **non-GEMM 路径的 local_dim=14 覆盖**

`debug_e2e` 新产物已能跑完 layer 0，但输出仍明显偏离 `ref_rms_normed`。当前最大嫌疑仍是：

- `RMSNorm`
- 普通 `elementwise`
- `LUT_EXEC`
- `REDUCE_OP`

这些路径大多还是按单个 8-lane chunk 设计，而 Qwen 每个 PLLU 的本地维度是 14。

2. **深层 FP16 overflow**

本轮 `debug_e2e` 仍能捕获：

- `vec.py: overflow encountered in multiply`
- `mac.py: invalid value encountered in matmul`

这些警告还没有单独分层处理。
