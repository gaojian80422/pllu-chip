# Step 38: TinyLlama 主根因链分解 — 权重窗口 + residual half 已修，首个偏差前移到 layer2

## 背景

在补齐 `TinyLlama/TinyLlama-1.1B-Chat-v1.0` 的本地权重后，
首次严格 E2E 结果为：

- CPU: `[1576, 6593, 310]`
- PLLU: `[588, 588, 588]`

短 prompt `"Hello"` 的首 token 也完全错误：

- CPU: `","`
- PLLU: `"Generation"`

因此问题不是下载/缓存阻塞，而是当前 Llama 大模型路径的真实回退。

## 发现

### F1: 最初错误并不在 Q/K/V / attention core，而在 FFN 后半段

对 `prompt="Hello"`、当前 token（pos=1）做 layer0 barrier 对比：

- `RMSNorm1 / q_proj / k_proj / v_proj`：全部几乎完全一致
- `attn_output_concat`（pre-O context）：`cos ≈ 0.9896`
- `hidden_after_attn`：`cos ≈ 0.9996`
- `normed2`：`cos ≈ 0.9990`
- `ffn_mid`：`cos ≈ 0.9994`

这说明：

- layer0 的 attention 和前半 FFN 都是对的
- 首个真正错误点落在 **`down_proj` 之后的最终输出路径**

### F2: 第一个根因 — residual 向量跨奇数次 `SWAP_BUFFER` 后落到另一半

在最终 `vec_add`（`down_proj + hidden_after_attn`）处抓到：

- `src2`（residual）在计算半区几乎全 0
- 但同一逻辑地址在 DMA half 中与 CPU `hidden_after_attn` 高度一致

这说明 residual 本身没丢，而是：

> **LayerNorm/RMSNorm 保存的 residual 只写了一个 buffer half，后续奇数次
> `SWAP_BUFFER` 后，最终 residual add 读到了错误 half。**

修复：

- 在 `op_lowering.py` 中，`RmsNormOp` / `LayerNormOp` 保存 residual 时，
  同时镜像写到两个 buffer half。

效果：

- `TinyLlama "Hello"` 首 token 从 `"Generation"` 变成 `"rör"`
- layer0 最终输出 `cos` 从接近 `0` 提升到约 `0.697`

### F3: 第二个根因 — 单层 per-PLLU packed 权重超过 16-bit DMA offset 窗口

读取 `TinyLlama` layer0 参数表后发现：

- `down_proj` 的 `weight_offset` 发生回绕
- 原值和 `q_proj` 指向同一窗口

对应现象：

- `down_proj` 实际读到的首个权重块与 CPU `q_proj` 权重块完全同型
- 不是数值误差，而是**直接读错权重**

根因：

- `ParamTableLayout.WEIGHT_OFFSET_BASE` 只能存 16-bit `offset × 16B`
- `TinyLlama` 单层单 PLLU packed 权重约 `1.8MB`
- 最后一个投影 `down_proj` 的起始偏移已经超出 1MB 窗口

### F4: 双 weight window 方案已打通，并且确实生效

为避免 16-bit offset 回绕，新增通用方案：

1. 编译期为静态投影规划两个 weight window（`base_sel=0/2`）
2. 参数表中的 offset 改为“相对所属 window 的偏移”
3. 运行时对 `base0/base2` 分别设置到对应窗口起点
4. 为了释放 `base2`，attention head buffer 从高地址 output 区迁移到
   低地址 L2 scratch 区，并改用 `L2_DIRECT + per-PLLU shard offset`

验证：

- `TinyLlama` metadata:
  - `projection_dma_base_sel = [0,0,0,0,0,0,2]`
  - `weight_window_starts = [0,0,1048672]`
- `down_proj` 参数表相对偏移不再回绕到 `q_proj`
- 实际 `down_proj` MAC 读到的首个权重块已与 runtime packed `down_proj` 权重块一致

效果：

- `TinyLlama "Hello"` 首 token 从 `"rör"` 进一步恢复为 `","`
- 原始长 chat E2E (`What is the meaning of life?`) 仍待在最新修复上重跑确认

### F5: 但 TinyLlama 仍未完全修完，首个明显偏差已前移到 layer2

在最新修复基础上重新做 `Hello` 当前 token 的逐层输出对比：

- layer0: `cos ≈ 0.9994`
- layer1: `cos ≈ 0.9545`
- layer2: `cos ≈ 0.1601`  ← 首个明显失真层

说明：

1. 之前的两条主根因（residual half / weight window）都是真的，而且已被修掉
2. `TinyLlama` 仍然还有**后续问题**
3. 但调试面已经从“第一层就错”收缩到“layer2 开始失真”

## 已落地修复

### 1. residual 镜像到两个 half

修改：

- `compiler/python/pllu_compiler/passes/op_lowering.py`

### 2. 双 weight window 规划与 metadata

修改：

- `scripts/compile_model.py`
  - `_compute_projection_offsets`
  - `_plan_projection_weight_windows`
  - `_annotate_projection_dma_bases`
  - `_generate_new_param_table` 支持 window-relative offset

### 3. attention head buffer 从 output 区迁移到低地址 L2 scratch 区

修改：

- `compiler/python/pllu_compiler/core/l2_layout.py`
- `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`
- `compiler/python/pllu_compiler/passes/op_lowering.py`
- `scripts/run_inference.py`
- `sim/tile.py`

### 4. helper 回归测试

新增/扩展：

- `compiler/tests/pytest/test_compile_model_helpers.py`

覆盖：

- RoPE base 传递
- TinyLlama weight window 规划
- TinyLlama 参数表中 `down_proj` 的 window-relative offset

## 当前结论

`TinyLlama` 这条线已经从“完全坏”推进到：

1. `TinyLlama` 本地权重可用
2. `Hello` 首 token 已与 CPU 对齐
3. 但在逐层 hidden 对比下，**首个明显偏差仍出现在 layer2**
4. 长 chat 原始 E2E 需在最新修复基础上再次确认

也就是说：

> 大的结构性编译/runtime bug 已经拆掉两条，但 TinyLlama 还存在更细的后续误差源，
> 当前最小问题面是 **layer2 当前 token**。
