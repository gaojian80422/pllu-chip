# K 维硬件循环 + 参数表投影基地址 设计

## 概述

修改 lowering pipeline 的 K 维代码生成：从全展开改为硬件循环（prologue + hw_loop + epilogue），DMA 地址通过参数表加载 + 循环内递增。解决 IRAM 溢出（816→~226 条）和立即数范围溢出两个 P0 问题。

## 背景

新 lowering pipeline 首次编译 Qwen2.5-0.5B 暴露：
- 816 条指令/层（IRAM 上限 256）：K 维全展开，10 个 GemmOp × K_tiles × DMA 指令膨胀
- load_imm 立即数超 14-bit：DMA 地址偏移过大

Qwen 层的 10 个 GemmOp 均为 FP16，M=1（decode 单 token），K 从 1 到 4864 不等。7 个投影 K=896（K_tiles=8），down_proj K=4864（K_tiles=39）。

## K 维硬件循环结构

每个需要 K 分块的 GemmOp 生成 prologue + hw_loop + epilogue 三段：

```
// === Prologue: 冷启动第一个 K tile ===
load_l1 R7, R15, proj_idx   // 从参数表读投影权重 DRAM 偏移（32-bit）
load_imm R12, step           // step = K_tile × weight_bytes_per_k / 16（<= 1016，在 14-bit 内）
load_imm R3, 0               // DMA src = 初始偏移（相对 R7）
load_imm R4, weight_addr>>4  // DMA dst = L1 权重区
dma_req R3, R4, {len|base_sel|dir}
dma_wait
mac_config(no_accum, no_dequant)
mac_start(R8, R9, K_tile)

// === K 循环体 (K_tiles - 2 次，仅 K_tiles ≥ 3) ===
loop_start(K_tiles - 2)
  add_r R7, R7, R12          // DMA 偏移递增
  dma_prefetch(R7)           // 异步预取到另一半区
  mac_config(accum, no_dequant)
  mac_start(R8, R9, K_tile)
  dma_wait
  swap_buffer
loop_end

// === Epilogue: 最后一个 K tile ===
add_r R7, R7, R12            // 仅 K_tiles ≥ 2
dma_prefetch/load(R7)        // 仅 K_tiles ≥ 2
dma_wait                     // 仅 K_tiles ≥ 2
swap_buffer                  // 仅 K_tiles ≥ 2
mac_config(accum + dequant)  // K_tiles=1 时 accum=0
mac_set_scale
mac_start(R8, R9, K_remainder)
```

### 三种退化

| K_tiles | 生成结构 | 指令数 |
|---------|---------|--------|
| 1 | 只有 epilogue（no_accum + dequant，无 DMA 偏移递增） | ~6 |
| 2 | prologue(冷启动+mac) + epilogue(dma+mac+dequant) | ~14 |
| ≥3 | prologue + loop_start(K_tiles-2) + body + loop_end + epilogue | ~17 |

### IRAM 预算（Qwen FP16）

```
7 gemm(K=896, K_tiles=8)  × ~17  = 119
1 gemm(K=4864, K_tiles=39) × ~17 = 17
2 gemm(K≤64, K_tiles=1)   × ~6   = 12
16 elementwise             × 1    = 16
2 rms_norm                 × 5    = 10
1 softmax                  × 7    = 7
1 activation               × 2    = 2
misc (halt, barrier, swap)        = ~5
─────────────────────────────────
总计                              ≈ 188 / 256（余量 68 条，27%）
```

## 参数表扩展

层参数表（L1 0x7E00-0x7FFF, 256B）扩展为包含投影权重偏移：

```
偏移    内容                          大小    说明
0x00    weight_dram_offset[0..9]      40B     10 个投影的 DRAM 权重偏移（4B each, 32-bit）
0x28    k_tile[0..9]                  20B     每投影 K_tile 值（2B each）
0x3C    k_tiles_count[0..9]           20B     每投影 K_tiles 数（2B each）
0x50    k_remainder[0..9]             20B     每投影最后块 K（2B each）
0x64    step_units[0..9]              20B     每投影 DMA step（2B each, = K_tile × wbpk / 16）
0x78    reserved                      136B    预留
```

编译器生成参数表内容。RISC-V 启动时将参数表 DMA 到每个 PLLU 的 L1 0x7E00。层循环内参数不变（同一模型每层结构一样）。

投影索引由编译器按 IR 中 GemmOp 出现顺序分配（0=第一个 gemm, 1=第二个, ...）。非 gemm ops 不占索引。

## 立即数安全性

| 值 | 来源 | 范围 | 在 14-bit 内? |
|----|------|------|--------------|
| step_units | K_tile × wbpk / 16 | FP16 max: 127×128/16=1016 | 是 |
| weight_addr>>4 | L1Layout.weight_start / 16 | 0x2000/16=512 | 是 |
| DMA length_units | K_tile × wbpk / 16 | 同 step_units, ≤1016 | 是 |
| 投影 DRAM 偏移 | 参数表 32-bit 值 | 任意大 | load_l1 读取，不经 load_imm |

所有 load_imm 立即数均在 14-bit 范围内。大地址通过参数表（32-bit）传递。

## TileExpansion 变更

当前：K 维全展开为 K_tiles 个独立 TiledGemmOp。
改为：生成单个 TiledGemmOp 模板，由 TileLoopOp/TileLoopEndOp 包裹。

```
// K_tiles ≥ 3 时的展开结果
TiledGemmOp {k_size=K_tile, is_first_k=1, is_last_k=0, proj_idx=N}  // prologue
TileLoopOp {dim="k", count=K_tiles-2}
  TiledGemmOp {k_size=K_tile, is_first_k=0, is_last_k=0, proj_idx=N}  // loop body
TileLoopEndOp {dim="k"}
TiledGemmOp {k_size=K_remainder, is_first_k=0, is_last_k=1, proj_idx=N}  // epilogue
```

K_tiles=1: 只有一个 TiledGemmOp（is_first_k=1, is_last_k=1）。
K_tiles=2: prologue TiledGemmOp + epilogue TiledGemmOp（无 loop）。

TiledGemmOp 新增 `proj_idx` 属性，用于 OpLowering 生成 load_l1 时索引参数表。

## DmaInsertion 变更

当前：在 TiledGemmOp 序列前插入 DMA ops。
改为：按 K 循环结构插入：

- **prologue**: dma_load（同步） + dma_wait
- **loop body**: dma_prefetch（异步，写另一半区） 在 mac 前；dma_wait + swap 在 mac 后
- **epilogue**: dma_load/prefetch + dma_wait + swap（K_tiles≥2 时）

DMA 地址不再用 load_imm 设绝对偏移，改为：
- prologue: load_l1 从参数表读基地址到 R7
- loop body: add_r R7 += R12（step）

## OpLowering 变更

TiledGemmOp 映射扩展：
- 读 `proj_idx` 属性，生成 `load_l1 R7, R15, proj_idx` 读参数表
- 同时读 `step_units`：`load_l1 R12, R15, proj_idx + step_offset`
- K 循环体内生成 `add_r R7, R7, R12`

新增映射：
- `pllu_high.halt` → `pllu_low.halt`

## 影响的文件

| 文件 | 修改 |
|------|------|
| `pllu/dialects/pllu_high.py` | TiledGemmOp 新增 `proj_idx` 属性 |
| `pllu_compiler/passes/tile_expansion.py` | K 维改为 prologue+loop+epilogue 结构 |
| `pllu_compiler/passes/dma_insertion.py` | 重写 DMA 插入逻辑 |
| `pllu_compiler/passes/op_lowering.py` | TiledGemmOp 加 load_l1；循环体 add_r；halt 映射 |
| `pllu_compiler/core/l1_layout.py` | 参数表格式常量 |
| `scripts/compile_model.py` | 生成新格式参数表 |
| `sim/inference/program_assembler.py` | 参数表生成器更新 |
| 对应测试文件 | 更新测试用例 |

## 测试策略

- 单元：K_tiles=1/2/3/8/39 各生成正确的 prologue/loop/epilogue 结构
- 集成：新 pipeline 编译 Qwen，指令数 < 256，无立即数溢出
- 回归：现有 82 个新 pipeline 测试 + 旧 lowering 70 个测试
