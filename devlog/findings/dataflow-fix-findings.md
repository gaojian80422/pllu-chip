# P0 数据流修复发现

## 概述

修复了三个阻塞推理的问题: MAC 权重格式、残差连接、RMSNorm 正确性。
修复后 tiny 模型 E2E 推理产出非零 token。

## 问题 1: MAC 权重格式 (P0)

### 根因

`_WEIGHT_BYTES_PER_K` 定义为 MAC 每步字节数 (FP16=128B)，但编译器 K 维度是原始输入维度。
导致: DMA 传输 8× 过多数据, MAC k_count 为原始 K 而非 K/8。

权重在 DRAM 以 flat (local_out, in_dim) 存储，MAC 按 (k_count, 8, 8) reshape 读取。
flat 布局: 行 0 全部列 → 行 1 全部列 ...
MAC 布局: K步0 全部行的前8列 → K步1 全部行的下8列 ...
两种布局完全不同，导致矩阵乘结果错误。

### 修复

1. `_WEIGHT_BYTES_PER_K` 改为 per-raw-K-element: {0:4, 1:4, 2:16}
2. op_lowering: MAC_START k_count = k_size // MAC_K_WIDTH (K/8)
3. run_inference: 权重重排为 MAC 格式 (K/8, 8, 8):
   ```
   padded.reshape(8, k_count, 8).transpose(1, 0, 2)
   ```

### 影响

- k_tile_max 从 127 (FP16) 增加到 1016，K 分块效率大幅提升
- DMA 传输量与实际权重大小匹配 (不再有无用零填充)

## 问题 2: 残差连接 (P0)

### 根因

Transformer 残差: x = sublayer(x) + x_residual。
elementwise add 使用 `VEC_OP R5, R5, R6, ADD`，R6 应指向残差数据。
但 R6 从未初始化，默认 0 → 读 L1[0] = 当前数据而非保存的残差。

### 修复

1. init 序列添加: R6 = activation_start / 16 (残差缓冲地址)
2. RMSNorm 开头用 `VEC_OP R6, R5, R5, MAX` (max(x,x)=x) 拷贝到残差区
3. elementwise add 自然从 L1[R6*16] 读取正确残差

## 问题 3: RMSNorm 正确性 (附带发现)

### 根因 A: x² 覆盖原始 x

原序列: `VEC_OP R7, R5, R5, MUL` — 但 R7=0=R5，x² 覆盖了 L1[0] 的原始 x。
后续 `VEC_OP R5, R5, R10, MUL` 变成 x² × rsqrt 而非 x × rsqrt。

### 根因 B: reduce 标量用作 L1 地址

REDUCE_SUM 结果存入寄存器 R6 (FP16 bit pattern)。
LUT_EXEC 读 L1[R6*16] — 把 FP16 位模式当作 L1 地址，读取垃圾数据。

### 修复

新 RMSNorm 7 步序列:
```
VEC_OP  R6, R5, R5, MAX      # 残差拷贝 (max=identity)
VEC_OP  R4, R5, R5, MUL      # x² → scratch (R4 ≠ R5, 不覆盖)
REDUCE  R11, R4, SUM          # 标量 → 寄存器 R11
STORE_L1 R11, R4, imm         # 标量写回 L1 (STORE_L1 地址转换)
SET_LUT + LUT_EXEC R4, R4, 1  # rsqrt (读/写 scratch 区)
VEC_OP  R5, R6, R4, SCALE     # out = x × rsqrt (SCALE 广播乘)
```

关键技巧:
- STORE_L1 imm = R4 * 7 桥接 VEC 地址空间 (×16B) 和 STORE_L1 地址空间 (×2B)
- VEC SCALE (opcode 14): out[i] = A[i] × B[0]，自动广播标量

## 附带修复: _ELEM_OP_CODE 偏移

op_lowering.py 的 VEC 操作码映射从 MAX 开始偏移 -1 (跳过了保留的 opcode 3/DIV)。
修正为与 hardware_spec.md §3.3 和 sim/vec.py 一致。

## 寄存器约定更新

| 寄存器 | 旧约定 | 新约定 |
|--------|--------|--------|
| R4 | L1 权重目标 (未用) | VEC scratch 地址 |
| R6 | 未初始化 | 残差缓冲地址 |
| R7 | 默认 0 (有冲突) | DMA 源偏移 (不再用于 VEC) |
| R11 | softmax 临时 | reduce 标量暂存 / softmax 临时 |
