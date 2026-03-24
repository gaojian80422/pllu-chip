# Qwen 0.5B E2E 首次运行 — 数值溢出分析

## 日期: 2026-03-24

## 现象

编译成功（77 条指令/层），仿真执行正常（1848 cycles/层 × 24 层），但输出为重复的同一 token（78137 = `});`）。

## 警告信息

```
sim/mac.py:123: overflow encountered in multiply  (w * a 逐元素乘法)
sim/mac.py:115: invalid value encountered in matmul  (np.matmul NaN)
sim/mac.py:116: overflow encountered in cast  (float32→float16 溢出)
sim/vec.py:55: overflow encountered in multiply  (VEC MUL)
sim/lut.py:54: invalid value encountered in cast  (LUT 查表 NaN)
sim/lut.py:48: invalid value encountered in multiply  (LUT 归一化 NaN)
```

## 根本原因分析（待验证）

### 方向 1: 权重格式/分片

`_pack_pllu_dram_weights` 按 sorted state_dict key 排列，MAC 格式 `(k_count, 8, 8)`。新 lowering 的参数表 `WEIGHT_OFFSET_BASE` 指向 DRAM 中每个投影的起始偏移。需要验证：
- DRAM 中投影权重的排列是否与参数表偏移一致
- MAC 格式的 `(k_count, 8, 8)` 转换是否正确（特别是 Qwen 的 GQA: kv_dim=128 != hidden_dim=896）

### 方向 2: RMSNorm gamma

新增的 gamma DMA + VEC MUL（Task 2.2）：
- gamma DRAM offset 是否正确（`_export_weights_fp16` 的 sorted key 中 gamma 的实际位置）
- DMA 目标地址（R4 = scratch 区）是否在 VEC MUL 时仍有效
- gamma 的 DMA 大小是否正确（hidden_dim=896 × 2B = 1792B）

### 方向 3: 新 lowering init 序列

`_emit_init_sequence` 设置 R4/R5/R6/R8/R9 等寄存器。需确认：
- R5=0 (output_start) 是否匹配 `prepare_pllu_l1` 写入 embedding 的地址
- MAC_CONFIG imm=2 (FP16) 是否正确
- 第一条 MAC_START 之前是否有正确的权重 DMA

### 方向 4: DMA 地址

新增的 KV cache DMA：
- `DMA_BASE[1]` 是否被正确设置为 `l2.kv_cache_base`
- KV store/load 的 base_sel=1 在 L1→L2/L2→L1 方向是否正确应用
- R10/R11 的 per-token 值是否正确

## 调试计划

1. **单 PLLU 单层**：只跑 1 个 PLLU、1 层，打印每条指令后的关键寄存器和 L1 数据
2. **对比 numpy**：用相同输入跑 numpy 参考实现（HuggingFace model.layers[0]），逐步对比
3. **隔离 RMSNorm**：先验证 RMSNorm 输出是否正确（去掉 attention 部分）
4. **验证权重**：打印 DRAM 中第一个投影的权重 vs state_dict 中的权重，确认格式一致

## 编译产物位置

```
/tmp/qwen_test/
├── model.pllu     (524857 bytes, 77 指令)
├── weights.bin    (715794432 bytes, ~682MB)
├── embed.npy      (151936, 896) float16
├── lm_head.npy    (151936, 896) float16
├── layer_params.bin (256 bytes)
└── metadata.json
```
