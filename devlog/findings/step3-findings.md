# Step 3 发现

## P0: 首个 `DMA_REQ=16B / MAC_START imm=0` 来自假 `batch_matmul`

### 根因

`linalg_to_pllu_high.py` 把一个退化的 `linalg.batch_matmul`：

- `tensor<1x32x1> × tensor<1x1x1> -> tensor<1x32x1>`

误识别成了普通 `GemmOp(m=32, k=1, n=1)`。这个 op 实际属于 RoPE/预计算链路里的标量扩展，不应该进入硬件 GEMM lowering。

### 证据

- 修复前，Qwen 高层 IR 开头是假的 `pllu_high.gemm(m=32,k=1,n=1)`，`rms_norm` 反而排在后面。
- 修复后，高层 IR 开头恢复为 `pllu_high.rms_norm -> pllu_high.gemm(q_proj)`。
- 重编译后，单层指令数从 `255 -> 244`，首个真正 GEMM 的参数恢复为：
  - `DMA_REQ imm=896`
  - `MAC_START imm=112`

### 修复

在 `linalg_to_pllu_high.py` 中新增退化 `matmul/batch_matmul` 识别：

- `[*, M, 1] × [*, 1, 1] -> [*, M, 1]`

这类 op 视为主机侧预计算 passthrough，不再降为硬件 GEMM。

## P1: RMSNorm gamma 路径此前有三处错位

### 1. matcher 没吞掉 `truncf -> gamma mul`

torch-mlir 的 RMSNorm 真实序列里，`x*rsqrt` 后面还会跟：

- `truncf`
- `mulf(gamma)`

旧 matcher 只消费到 `x*rsqrt`，导致高层 IR 里出现：

- `pllu_high.rms_norm`
- 紧跟一条额外 `pllu_high.elementwise "mul"`

而 lowering 自己又会在 `_lower_rms_norm()` 内部做一次 gamma 乘法，语义重复。

### 2. 参数表 gamma offset 沿用了旧 `weights.bin sorted key` 偏移

新 lowering 运行时实际消费的是 `scripts/run_inference.py` 重新打包后的 per-PLLU packed layout，但 `layer_params.bin` 的 `gamma_offset` 仍写的是原始 `weights.bin` 的全局偏移，结果 DMA 读到的不是 gamma。

### 3. gamma 放在 packed layer 尾部后，offset 超出 16-bit 有符号范围

Qwen 单个 PLLU/单层 packed layer 大小约 `528384B = 33024 units`。如果 gamma 放在尾部，`LOAD_L1` 读出的 offset 会超过 `32767`，进入寄存器后变成负数，DMA 读 DRAM 时再次错位。

### 修复

- `linalg_to_pllu_high.py`：
  - RMSNorm matcher 放宽窗口，并显式消费 `truncf/extf + mulf(gamma)` 尾巴
- `scripts/run_inference.py`：
  - per-PLLU packed layer 改成 `gamma 前缀 + projection tiles`
  - gamma 切片按 `local_dim` 分片，并按 16B 对齐
- `scripts/compile_model.py`：
  - `gamma_offset` 改写为 packed layer 前缀偏移（Qwen 现为 `0` / `32B`）
- `op_lowering.py`：
  - gamma DMA 大小改为 `local_dim * 2`
  - DMA 单位从 floor 改为 ceil 16B 对齐

### 证据

- 修复后，首个 gamma DMA 已变为 `DMA_REQ imm=2`
- 同步单步到指令 13 后，PLLU0 DMA-side `L1[0x1010]` 的前 14 个 FP16 值与 `input_layernorm.weight[:14]` 一致
- `test_run_inference_weight_packing.py` / `test_op_lowering.py` 新增的 gamma 回归测试全部通过

## 仍未闭环的两个 P0

1. **Q/K/V bias add 语义错误**

Qwen 高层 IR 中 `q_proj/k_proj/v_proj` 后面的 `elementwise add` 实际对应 bias 加法，但当前 lowering 统一把 `elementwise "add"` 降成：

- `VEC_OP R5 = R5 + R6`

这里的 `R6` 是 residual buffer，不是 bias DMA 缓冲。因此 layer 0 中：

- `q_proj` 之后的 add
- `k_proj` 之后的 add
- `v_proj` 之后的 add

都在加错数据。

2. **非 GEMM 路径仍只覆盖单个 8-lane chunk**

仿真器实现可确认：

- `VEC_OP` 固定只读 16B（8×FP16）
- `REDUCE_OP` 最多处理 8 个元素
- `LUT_EXEC` 只处理显式 `count`

而 Qwen 每个 PLLU 的本地维度是 14。也就是说当前 `RMSNorm/VEC/LUT/REDUCE` 仍缺少 `8 + 6` 的尾块覆盖。
