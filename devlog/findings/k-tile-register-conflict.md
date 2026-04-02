# K-tile 寄存器冲突: InputLoad R12 覆盖 DmaPrefetch step

## 日期: 2026-04-02

## 现象

SmolLM2-135M Layer 0 cosine=0.94（vs CPU FP32），但 numpy FP16 全链模拟 cosine=1.0。
误差不是 FP16 固有限制，而是编译器 lowering 的寄存器冲突导致错误的 DRAM 权重加载。

## 诊断过程

1. **逐 barrier 精度对比**: Q/K/V/O projection + RMSNorm + silu(gate)*up 全部 cos≥0.999993
2. **误差来源**: down projection（cos=0.941）— 唯一有 K_tiles=2 的投影
3. **MAC trace**: MAC 计算本身正确（accum vs ref cos=1.0），但权重与原始不匹配
4. **权重来源识别**: K-tile 0 权重正确（exact match），K-tile 1 权重完全错误

## 根因

`_lower_input_load`（epilogue）用 R12 存放 L2 偏移，覆盖了 `_lower_tiled_gemm`（prologue）
存入的 step 值。`_lower_dma_prefetch` 依赖 R12 保持 step 来计算下一个 K-tile 的 DRAM 地址。

指令序列:
```
[prologue] LOAD_L1 R12, R3, step_slot   # R12 = 1016 (step)
[prologue] MAC_START                     # 用 K-tile 0 权重计算
[epilogue] LOAD_IMM R12, 127            # R12 = 127 (L2 offset) ← 覆盖 step!
[epilogue] ADD_R R7, R7, R12            # R7 += 127 (应为 += 1016)
[epilogue] DMA_REQ R7, R8, imm          # 从错误地址加载 K-tile 1 权重
```

## 影响范围

仅影响 K_tiles≥2 的投影（in_dim > k_tile_max=1016 for FP16）。SmolLM2 的 down_proj
(K=1536) 是第一个触发此条件的投影。Qwen2.5-0.5B 所有投影 K=576 (K_tiles=1) 不受影响。

## 修复

`_lower_input_load`: 非零 l2_offset（epilogue）使用 R4 代替 R12，保护 step 值。
零 l2_offset（prologue）继续用 R12（安全，因为 TiledGemm prologue 会立即重载 R12=step）。

## 效果

- SmolLM2 Layer 0: cosine 0.94 → 0.999996
- Qwen2.5-0.5B 回归: top token 100% 一致
- 2977 测试全通过
