# Step 2 发现

## P0: 新 lowering 运行时 DRAM 权重打包顺序与参数表不一致

### 根因

`scripts/run_inference.py` 的 `_pack_pllu_dram_weights()` 之前按导出后的 `state_dict sorted key` 顺序遍历 2D 权重：

- tiny: `down_proj -> gate_proj`
- qwen: `down_proj -> gate_proj -> up_proj -> k_proj -> o_proj -> q_proj -> v_proj`

但 `layer_params.bin` 中 `weight_offset[i]` 的顺序来自编译器 `GemmOp` 序列：

- tiny: `gate_proj -> down_proj`
- qwen: `q_proj -> k_proj -> v_proj -> o_proj -> gate_proj -> up_proj -> down_proj`

结果是微程序的第一个 DMA 并没有把第一个投影需要的权重搬到 L1，而是搬错成了别的矩阵。

### 证据

对旧编译产物 `/tmp/qwen_test_new` 重新跑 `scripts/debug_e2e.py`：

- 修复前，PLLU0 `L1[0x2000]` 的首 8 个 FP16 值等于 `down_proj.weight`
- 修复后，同一位置的首 8 个 FP16 值变为 `q_proj.weight`

说明运行时打包顺序问题确实存在，且已修正。

### 修复

在 `scripts/run_inference.py` 中新增投影顺序表，按编译器实际 DMA/参数表顺序打包 per-PLLU DRAM 权重，而不是按导出顺序盲目过滤 2D tensor。

## P0: attention 逐层执行时始终使用 layer 0 权重

### 根因

新 lowering 的 attention 路径由 RISC-V 在 `_run_single_token_attention()` 中逐层调用 `tile.run()`。

但原实现中：

- `setup_tile()` 只把 `layer0_weights` 打到 DRAM
- `_run_single_token_attention()` 只更新 `DMA_BASE_KV`
- `DMA_BASE_WEIGHT` 从未按层推进

因此 24 层执行时实际一直在重复使用 layer 0 权重。

### 修复

- `setup_tile()` 改为把所有层按 `per-PLLU × per-layer` 连续写入 DRAM
- 在 tile 对象上记录 `weight_base_per_pllu` 和 `weight_layer_stride`
- `_run_single_token_attention()` 每层执行前同步更新 `DMA_BASE_WEIGHT`

## P1: 当前仍有两个未闭环点

1. 旧 `/tmp/qwen_test_new` 编译产物的首个 `DMA_REQ/MAC_START` 仍表现为 `16B / imm=0`，说明还需要用当前工作区代码重新编译后再验证 compile 侧路径。
2. 非 GEMM 路径 (`RMSNorm/VEC/LUT/REDUCE`) 仍是固定 8-lane 实现，而 qwen 每个 PLLU 的本地维度是 14，后续需要明确做 vector-side M-tiling 或等价覆盖方案。
