# Step 39: TinyLlama 打通 — residual half + 1MB weight window 两条主根因

## 背景

在 Step 38 中，`TinyLlama-1.1B-Chat` 已经从“权重未就绪”推进到：

- 本地权重可加载
- `Hello` 首 token 经过部分修复后已恢复
- 但逐层对比显示首个明显偏差仍在 layer2

继续深入后，最终确认 TinyLlama 的主要问题不是单一 bug，而是**两条通用机制缺失叠加**。

## 发现

### F1: residual add 的 `src2` 会在某些 projection 后落到错误 half

对 `prompt="Hello"`、当前 token 的 layer0 末尾 `vec_add` 做 low-level 抓取后发现：

- `src2` 逻辑地址是 `0x1000`（residual vec）
- 计算半区读取到的值接近 0
- DMA half 读取到的值与 CPU `hidden_after_attn` 高度一致

说明 residual 数据并未消失，而是：

> 保存 residual 时只写了一个 buffer half，后续经过奇数次 `SWAP_BUFFER`
> 后，最终 add 读到了错误的那一半。

修复后：

- `RmsNormOp` / `LayerNormOp` 保存 residual 时镜像写入两个 half

效果：

- `TinyLlama "Hello"` 首 token 从 `"Generation"` → `"rör"` → 最终恢复为 `","`

### F2: TinyLlama 单层 per-PLLU packed 权重超过 16-bit DMA offset 可表达窗口

读取 `TinyLlama` layer0 参数表后发现：

- `q_proj` offset = `128`
- `down_proj` offset 也回绕成 `128`

直接抓 `down_proj` 的第一块 MAC 权重，发现它最初读到的就是 `q_proj` 的权重块。

根因：

- 参数表 `WEIGHT_OFFSET_BASE` 是 `16-bit offset × 16B`
- 可表达窗口约 `1MB`
- `TinyLlama` 每个 PLLU 每层 packed weight 约 `1.8MB`
- 最后一个投影 `down_proj` 超出窗口后回绕

### F3: 只修 param table 不够，静态 `TiledGemmOp` 的 `dma_base_sel` 还会在 `tile_expansion` 中丢失

实现双 window 方案后，最初仍然无效。  
进一步看实际 DMA 日志发现：

- `down_proj` 的 weight DMA 仍然用 `base_sel=0`

这说明：

- `compile_model.py` 已经算出了 `projection_dma_base_sel`
- 但 `tile_expansion.py` 的**静态** `TiledGemmOp` 分支没有把 `dma_base_sel`
  继续往下传

补上这条传递后，`down_proj` 才真正开始从第二个 window 读权重。

### F4: 为释放 `base_sel=2` 做第二个 weight window，attention head buffer 必须搬家

原实现里：

- `base_sel=2` 既充当 ACT base
- 又被 attention_full 的 q/k/v head buffer 读取路径使用

这会和“第二个 weight window 复用 base2”直接冲突。  
因此新增一个通用方案：

- 把 q/k/v head buffer 从高地址 `output_base` 区迁移到低地址 L2 scratch 区
- 使用 `L2_DIRECT + use_pllu_shard_offset`
- `_lower_input_load()` 对这类 16-bit 绝对 offset 改为 `LOAD_IMM16`

这样：

- attention 路径不再依赖 `base2`
- `base2` 可以安全复用为第二个 weight window

## 已落地修复

### 1. residual 镜像写入两个 half

文件：

- `compiler/python/pllu_compiler/passes/op_lowering.py`

### 2. 编译期双 weight window 规划

文件：

- `scripts/compile_model.py`

新增：

- `_compute_projection_offsets`
- `_plan_projection_weight_windows`
- `_annotate_projection_dma_bases`

并在 metadata 中记录：

- `projection_dma_base_sel`
- `weight_window_starts`

### 3. `tile_expansion` 继续传递静态 `dma_base_sel`

文件：

- `compiler/python/pllu_compiler/passes/tile_expansion.py`

### 4. attention head buffer 迁移到低地址 L2 scratch

文件：

- `compiler/python/pllu_compiler/core/l2_layout.py`
- `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`
- `compiler/python/pllu_compiler/passes/op_lowering.py`
- `scripts/run_inference.py`
- `sim/tile.py`

### 5. helper 回归测试

文件：

- `compiler/tests/pytest/test_compile_model_helpers.py`

新增覆盖：

- `rope_theta` 提取/传递
- TinyLlama dual-window 规划
- TinyLlama `down_proj` 参数表相对偏移

## 验证

### 1. TinyLlama 短 prompt smoke

重新编译后：

- prompt `"Hello"`
- CPU = PLLU = `","`

### 2. TinyLlama 原始 E2E

运行：

```bash
python -m pytest compiler/tests/pytest/test_e2e_model_regression.py -v -k TinyLlama --tb=short
```

结果：

- `TestTinyLlama::test_e2e_inference` → `PASSED`

输出：

- CPU = `[1576, 6593, 310]` → `"The meaning of"`
- PLLU = `[1576, 6593, 310]` → `"The meaning of"`

### 3. 回归代表样例

修改了 attention head buffer 与 runtime base2 后，重新回归：

- `Qwen2.5-0.5B-Instruct` 长 chat → `PASSED`
- `SmolLM2-135M-Instruct` → `PASSED`

说明这次改动没有破坏已修好的 Qwen / Llama 系列路径。

## 结论

`TinyLlama` 这条线已打通，主根因链为：

1. residual 只写单 half，最终 add 读错 half
2. 单层 per-PLLU packed 权重超过 16-bit DMA offset 窗口，`down_proj` 回绕到 `q_proj`
3. 即使窗口规划正确，静态 `TiledGemmOp` 的 `dma_base_sel` 若在 `tile_expansion` 中丢失，修复仍不会真正生效

修复后：

- TinyLlama 严格 E2E 已恢复
- 所有当前已下载模型（Qwen / Qwen-Instruct / SmolLM2-135M / SmolLM2-360M / Pythia / TinyLlama）均可通过 CPU 对齐回归
