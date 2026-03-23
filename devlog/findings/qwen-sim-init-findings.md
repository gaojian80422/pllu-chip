# Qwen2.5-0.5B 仿真器初始化修复

## 发现的问题

### 1. R9 寄存器复用导致 LUT 数据被 MAC 覆盖 (P0 → 已绕过)

**根因**: 编译器生成的微程序中, R9 同时用于:
- MAC_START 的激活输入地址 (R9=16 → L1[0x100])
- SET_LUT 的 LUT 表数据地址 (R9=16 → L1[0x100])

MAC_START 执行后将 8xFP16 结果写回 `input_addr = R9*16 = 0x100`, 覆盖了 LUT 头部数据 (range_min/range_max)。后续 SET_LUT 读到全零 → `range_max - range_min = 0` → ZeroDivisionError。

**Qwen 程序中 5 个 SET_LUT 的用途**:
- [8] rsqrt (RMSNorm 1)
- [38] exp (softmax)
- [43] reciprocal (softmax 归一化)
- [57] rsqrt (RMSNorm 2)
- [67] silu (FFN 激活)

**解决方案**: 在 PLLU 中增加预加载 LUT 表机制。每个 PLLU 持有按序排列的 LUT 表列表, `_on_set_lut` 检测 L1 头部无效时自动从预加载表中循环取用。

### 2. MAC k_count 超出 L1 容量 (P2 → OOB 安全处理)

Qwen 模型 hidden_dim=896, MAC_START k_count=896, FP16 权重 896*128=114KB 远超 L1 32KB。

L1 read_block/write_block 改为越界安全: 超出部分读零/写丢弃。功能仿真可以继续执行, 但计算结果不正确。

### 3. MAC FP16 性能瓶颈 (P3 → 已优化)

FP16 MAC 的逐元素循环 (k*8 次 Python 调用) 导致 k=896 时极慢。

优化: k>16 时使用 numpy 批量矩阵乘 (float32 累加后截回 FP16), 速度提升约 100x。

## 技术决策

- L1 OOB 改为安全处理而非 assert, 因为编译器尚未生成 DMA 流式加载指令, 大模型的 MAC 操作必然超出 L1
- 预加载 LUT 表是临时方案, 正确方案是编译器为 LUT 和 MAC 分配不同的 L1 地址 slot
- MAC 批量优化对小 k (≤16) 保持逐步模式以维持硬件精度一致性
