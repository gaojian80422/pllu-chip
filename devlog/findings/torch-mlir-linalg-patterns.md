# torch-mlir linalg IR 实际 pattern 分析

日期: 2026-03-23

## 背景

Task 8 首先研究了 torch-mlir 实际产出的 linalg-on-tensors IR，发现与手工构造 IR 有显著差异。

## 关键发现

### 1. torch-mlir 使用 batch_matmul 而非 matmul

3D tensor（如 `[1, 4, 64]`）的矩阵乘法使用 `linalg.batch_matmul`，不是 `linalg.matmul`。

### 2. 权重处理引入额外 op

- `linalg.transpose permutation=[1,0]` — 权重转置（PyTorch 的 Linear 权重是转置存储的）
- `linalg.fill` — 零初始化输出 tensor（matmul/reduce 的 outs）
- identity `linalg.generic`（body 只有 yield）— 广播权重维度（如 [64,64] → [1,64,64]）

### 3. RMSNorm 多出 divf 步骤

手工 IR 的 RMSNorm 是 3 op（x*x → reduce → rsqrt），torch-mlir 是 6 op：
```
mulf(x*x) → fill → reduce(addf) → divf(sum/hidden_dim) → rsqrt → mulf(x*rsqrt) → mulf(gamma)
```
多了除以 hidden_dim 求均值（divf）和 gamma 缩放（mulf）。

### 4. Softmax max reduce 含 argmax 追踪

torch-mlir 的 softmax max reduce body 包含 `linalg.index`, `arith.index_cast`, `arith.cmpf`, `arith.select`
（用于追踪 argmax 位置），产生 2 个输出。之后还有 `tensor.expand_shape` 做维度恢复。

### 5. SiLU 拆分为 2 个 op

手工 IR 将 SiLU 放在单个 generic 中（5 body op），torch-mlir 拆分为：
- sigmoid generic（body: negf + exp + addf + divf，无 mulf）
- mulf generic（sigmoid * x）

### 6. RoPE pattern 明确可识别

torch-mlir RoPE 输出：
```
extract_slice × 2 → mulf × 4 → subf × 1 → addf × 1 → concat
```
特征明确：4 个 non-reduction mulf + 1 个 subf + 1 个 non-reduction addf。

### 7. 多头注意力使用 reshape/transpose 密集

attention 部分大量使用 `tensor.expand_shape`/`tensor.collapse_shape`/`linalg.transpose`
来实现 view/transpose 操作。这些不需要匹配为 PlluHigh op，作为 passthrough 处理。

## 完整 Transformer 层的未处理 op

对于完整的 MiniTransformerLayer（含 attention + FFN），剩余未处理的 Transformer 层
全部是已支持 pattern 的组合（gemm + rms_norm + softmax + silu + elementwise）加上
passthrough ops。完整 Transformer 层转换在 venv311 中已验证可行。
