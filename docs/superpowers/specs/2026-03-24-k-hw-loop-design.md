# K 维硬件循环 + 参数表投影基地址 设计

## 概述

修改 lowering pipeline 的 K 维代码生成：从全展开改为硬件循环（prologue + hw_loop + epilogue），DMA 地址通过参数表加载 + 循环内递增。解决 IRAM 溢出（816→~244 条）和立即数范围溢出两个 P0 问题。

## 背景

新 lowering pipeline 首次编译 Qwen2.5-0.5B 暴露：
- 816 条指令/层（IRAM 上限 256）：K 维全展开，10 个 GemmOp × K_tiles × DMA 指令膨胀
- load_imm 立即数超 14-bit：DMA 地址偏移过大

Qwen 层的 10 个 GemmOp 均为 FP16，M=1（decode 单 token），K 从 1 到 4864 不等。7 个投影 K=896（K_tiles=8），down_proj K=4864（K_tiles=39）。

## 寄存器分配

```
R0  = 0 (硬件)
R1  = pllu_id (启动时写入)
R2  = current_position (RISC-V 每 token 更新)
R3  = 参数表基地址 (程序开头 load_imm R3, 0x7E00/2 = 0x3F00)
R4  = L1 权重目标地址 (prologue 设定, 复用)
R5  = VEC dst
R6  = 临时 (reduce/norm)
R7  = DMA 源偏移 (从参数表加载, 循环内递增)
R8  = MAC 权重 L1 地址
R9  = MAC 激活 L1 地址
R10 = LUT 输出
R11 = 临时 (softmax/norm)
R12 = DMA step 值 (prologue 设定; epilogue 中复用为 mac_set_scale 地址)
R13 = 循环计数器 LC0 (K 循环)
R14 = 循环计数器 LC1 (M 循环, 未来)
R15 = 循环计数器 LC2 (层循环)
```

**注意**: R12 在 K 循环期间存 DMA step，epilogue 中被覆盖为 mac_set_scale 地址——两个用途不冲突（时间分离）。

## K 维硬件循环结构

每个需要 K 分块的 GemmOp 生成 prologue + hw_loop + epilogue 三段：

```
// === Prologue: 冷启动第一个 K tile ===
load_l1 R7, R3, proj_idx*2       // 从参数表读投影权重 DRAM 偏移 (16-bit, ×16 单位)
load_l1 R12, R3, step_tbl_offset // 从参数表读 DMA step 值
load_imm R4, weight_addr>>4      // L1 权重目标地址 (仅首个投影需要，后续复用)
load_imm R8, weight_addr>>4      // MAC 权重地址
load_imm R9, act_addr>>4         // MAC 激活地址
dma_req R7, R4, {len|base_sel|dir}  // 同步加载第一块
dma_wait
mac_config(no_accum, no_dequant)
mac_start R8, R9, K_tile
                                  // 共 9 条 (R4/R8/R9 设定后续投影可省略 → ~6 条)

// === K 循环体 (K_tiles - 2 次，仅 K_tiles ≥ 3) ===
loop_start(K_tiles - 2)          // 自动选 LC0(R13)
  add_r R7, R7, R12              // DMA 偏移递增
  dma_req R7, R4, {len|base_sel|dir}  // 异步预取到另一半区
  mac_config(accum, no_dequant)
  mac_start R8, R9, K_tile       // MAC 计算当前半区 (与 DMA 并行)
  dma_wait                       // 等预取完成
  swap_buffer                    // 切换半区
loop_end                         // 共 8 条 (loop_start + 6 body + loop_end)

// === Epilogue: 最后一个 K tile ===
add_r R7, R7, R12                // 仅 K_tiles ≥ 2
dma_req R7, R4, {len|base_sel|dir}  // 仅 K_tiles ≥ 2
dma_wait                         // 仅 K_tiles ≥ 2
swap_buffer                      // 仅 K_tiles ≥ 2
mac_config(accum + dequant)      // K_tiles=1 时 accum=0
load_imm R12, scale_addr         // 覆盖 R12 为 scale 地址
mac_set_scale R12
mac_start R8, R9, K_remainder    // 共 8 条 (K_tiles≥2) 或 4 条 (K_tiles=1)
```

### MAC-DMA 流水时序

```
时间 →
Prologue:  [DMA tile0→A] [wait] [MAC tile0 on A]
Loop i=0:  [DMA tile1→B] [MAC tile0 on A...完成] [wait DMA] [swap→B]
Loop i=1:  [DMA tile2→A] [MAC tile1 on B...完成] [wait DMA] [swap→A]
...
Epilogue:  [DMA tileN→X] [wait DMA] [swap→X] [MAC tileN on X (dequant)]
```

关键：loop body 中 `mac_start` 操作的是**当前活跃半区**的数据（上一次 DMA 加载的），`dma_req` 预取到**非活跃半区**。两者并行不冲突。

### 三种退化

| K_tiles | 生成结构 | IRAM 指令数 |
|---------|---------|------------|
| 1 | 只有 epilogue: mac_config + load_imm(scale) + mac_set_scale + mac_start | 4 |
| 2 | prologue(9) + epilogue(8) | 17 |
| ≥3 | prologue(9) + loop(8) + epilogue(8) | 25 |

注：首个投影需设 R4/R8/R9（3 条 load_imm），后续投影复用可省 → 实际约 22 条/投影。

### IRAM 预算（Qwen FP16）

```
首个 gemm(K=896, K_tiles=8)         = 25
后续 6 gemm(K=896, K_tiles=8) × 22  = 132
1 gemm(K=4864, K_tiles=39) × 22     = 22
2 gemm(K≤64, K_tiles=1) × 4         = 8
16 elementwise × 1                   = 16
2 rms_norm × 5                      = 10
1 softmax × 7                       = 7
1 activation × 2                    = 2
R3 初始化 (load_imm R3, 0x3F00)     = 1
───────────────────────────────────
总计                                 ≈ 223 / 256（余量 33 条，13%）
```

## 参数表格式

层参数表位于 L1 0x7E00-0x7FFF（512B）。寄存器是 16-bit，load_l1 读取 16-bit 值。

参数表存储 16-bit 值（DRAM 偏移以 ×16B 为单位，最大 65535×16 = 1MB，足够覆盖单 PLLU 单层权重）。

```
偏移(字节) 内容                            大小     说明
0x00       weight_dram_offset[0..15]       32B      16 个投影的 DRAM 偏移 (2B each, ×16B 单位)
0x20       k_tile[0..15]                   32B      每投影 K_tile 值 (2B each)
0x40       k_tiles_count[0..15]            32B      每投影 K_tiles 数 (2B each)
0x60       k_remainder[0..15]              32B      每投影最后块 K (2B each)
0x80       step_units[0..15]               32B      每投影 DMA step (2B each)
0xA0       reserved                        96B      预留
```

最多支持 16 个投影/层（Qwen 用 10 个），总计 160B + 96B 预留 = 256B。

与现有参数表的关系：现有参数表（由 program_assembler 生成的 per-layer DMA offsets）被替换为此 per-projection 格式。层间权重偏移的差异通过 RISC-V 在层循环前更新 DMA 基址寄存器（base_sel=WEIGHT）来处理——每层的投影偏移相对于该层权重基址，值相同。

## TileExpansion 变更

当前：K 维全展开为 K_tiles 个独立 TiledGemmOp。
改为：prologue + loop + epilogue 结构。

```
// K_tiles ≥ 3 时:
TiledGemmOp {k_size=K_tile, is_first_k=1, is_last_k=0, proj_idx=N}  // prologue
TileLoopOp {dim="k", count=K_tiles-2}
  TiledGemmOp {k_size=K_tile, is_first_k=0, is_last_k=0, proj_idx=N}  // loop body
TileLoopEndOp {dim="k"}
TiledGemmOp {k_size=K_remainder, is_first_k=0, is_last_k=1, proj_idx=N}  // epilogue

// K_tiles = 2:
TiledGemmOp {k_size=K_tile, is_first_k=1, is_last_k=0, proj_idx=N}  // prologue
TiledGemmOp {k_size=K_remainder, is_first_k=0, is_last_k=1, proj_idx=N}  // epilogue

// K_tiles = 1:
TiledGemmOp {k_size=K_remainder, is_first_k=1, is_last_k=1, proj_idx=N}
```

TiledGemmOp 新增 `proj_idx` 属性（编译器按 GemmOp 出现顺序分配 0, 1, 2, ...）。

## DmaInsertion 变更

当前：按 TiledGemmOp 分组插入 DMA。
改为：DMA 插入逻辑与 K 循环结构绑定。

对每个 is_first_k=1 的 TiledGemmOp（prologue）：
- 前插 DmaLoadWeightOp + DmaWaitHighOp

对 TileLoopOp(dim="k") 体内的 TiledGemmOp（loop body）：
- 前插 DmaPrefetchHighOp（含 add_r 语义）
- 后插 DmaWaitHighOp + SwapBufferHighOp

对 is_last_k=1 且 K_tiles≥2 的 TiledGemmOp（epilogue）：
- 前插 DmaPrefetchHighOp + DmaWaitHighOp + SwapBufferHighOp

DMA 地址信息（proj_idx, step）作为 attributes 传递，实际寄存器操作在 OpLowering 中生成。

## OpLowering 变更

TiledGemmOp 映射根据 is_first_k/is_last_k 生成不同指令：

**is_first_k=1（prologue）**:
```
load_l1 R7, R3, proj_idx * 2        // 参数表: DRAM 偏移
load_l1 R12, R3, step_table_offset  // 参数表: step 值
[load_imm R4/R8/R9 如果是首个投影]
dma_req R7, R4, {len|base_sel|dir}
dma_wait
mac_config(no_accum, no_dequant)
mac_start R8, R9, K_tile
```

**is_first_k=0, is_last_k=0（loop body）**:
```
add_r R7, R7, R12
dma_req R7, R4, {len|base_sel|dir}
mac_config(accum, no_dequant)
mac_start R8, R9, K_tile
dma_wait
swap_buffer
```

**is_last_k=1（epilogue）**:
```
[add_r + dma_req + dma_wait + swap_buffer 如果 K_tiles≥2]
mac_config(accum + dequant)     // K_tiles=1 时 no_accum
load_imm R12, scale_addr        // 覆盖 R12
mac_set_scale R12
mac_start R8, R9, K_remainder
```

其他修正：
- halt 由 program_assembler 直接插入为 PlluLow op，不经 PlluHigh lowering（现状）

## 立即数安全性

| 值 | 来源 | 范围 | 在 14-bit 内? |
|----|------|------|--------------|
| step_units | K_tile × wbpk / 16 | FP16 max: 127×128/16=1016 | 是 |
| weight_addr>>4 | L1Layout.weight_start / 16 | 0x2000/16=512 | 是 |
| act_addr>>4 | L1Layout.activation_start / 16 | 0x1000/16=256 | 是 |
| DMA length_units | K_tile × wbpk / 16 | 同 step, ≤1016 | 是 |
| 参数表基地址 | 0x7E00 / 2 = 0x3F00 | 16128 | **超范围** → 用 load_imm 0x3F00 需特殊处理 |

**参数表基地址**：0x3F00 > 8191，超出 14-bit signed。解决：`load_imm R3, 0x1F80` + `shl_r R3, R3, 1`（2 条指令，仅程序开头执行一次）。或重新定义参数表基地址单位。

## M 维循环嵌套

Qwen decode 模式 M=1（M_tiles=1），不需要 M 循环。

当 M_tiles > 1 时（prefill 或更大 batch），M 循环（LC1）包裹 K 循环（LC0）：
```
loop_start M_tiles     // LC1
  [K 循环全套: prologue + loop(LC0) + epilogue]
  store_tile_result
loop_end               // LC1
```
三级嵌套：层循环(LC2) → M循环(LC1) → K循环(LC0)，恰好用满硬件 3 级。

## 影响的文件

| 文件 | 修改 |
|------|------|
| `pllu/dialects/pllu_high.py` | TiledGemmOp 新增 `proj_idx` 属性 |
| `pllu_compiler/passes/tile_expansion.py` | K 维改为 prologue+loop+epilogue 结构 |
| `pllu_compiler/passes/dma_insertion.py` | 重写 DMA 插入逻辑（按 K 结构） |
| `pllu_compiler/passes/op_lowering.py` | TiledGemmOp 生成 load_l1/add_r；R12 复用 |
| `pllu_compiler/core/l1_layout.py` | 参数表格式常量 |
| `scripts/compile_model.py` | 生成新格式参数表 |
| `sim/inference/program_assembler.py` | 参数表生成器更新 |
| 对应测试文件 | 更新测试用例 |

## 测试策略

- 单元：K_tiles=1/2/3/8/39 各生成正确的 prologue/loop/epilogue IR 结构
- 单元：OpLowering 为三种 TiledGemmOp（first/middle/last）生成正确指令序列
- 集成：新 pipeline 编译 Qwen，指令数 < 256，无立即数溢出
- 集成：参数表内容正确（投影偏移、step、K_tile 值）
- 回归：现有 pipeline 测试 + 旧 lowering 测试
