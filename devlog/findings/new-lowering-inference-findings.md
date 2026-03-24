# 新 Lowering Pipeline 推理适配发现

## 概述

将新 lowering pipeline 编译产出接入仿真器推理驱动。tiny 模型 E2E 可运行。

## 关键发现

### 1. 参数表 "look-ahead" 设计

新 lowering 的参数表 `weight_offset[i]` 不是投影 i 的 DRAM 偏移，而是投影 i+1 的偏移。
因为 `LOAD_L1 R7` 在投影 i 的 DMA 完成后执行，读出的值被下一次 DMA 使用。

序列: DMA(R7=旧值) → LOAD_L1 R7 = weight_offset[i] → ... → DMA(R7=新值)

第一个投影的 DMA 固定使用 R7=0（寄存器默认值），不需要参数表。

### 2. 两个 P1 数据流问题

**问题 A: MAC 激活地址断裂**
- RMSNorm 输出写到 L1[R5*16] = L1[0] (R5 默认 0)
- MAC 从 L1[R9*16] = L1[0x1000] 读激活 (R9=256, 由 init 设定)
- 两者不同，缺少数据搬运指令
- 旧 lowering 也有同样问题（MAC 读 L1[0x100], 数据在 L1[0x50]）

**问题 B: R3 寄存器冲突**
- R3 = 0x3F00 (参数表基地址) 用于 `LOAD_L1 R7, R3, imm`
- R3 同时被 `VEC_OP R5, R3, R4` (elementwise add) 用作 L1 源地址
- VEC_OP 尝试读 L1[0x3F00*16] = L1[0x3F000]，远超 L1 半区 32KB
- 仿真器不崩溃（地址 mod 64KB + 读零填充），但数据是垃圾

两个问题都需要在编译器 op_lowering.py 中修复（非推理驱动问题）。

### 3. MAC 数据格式

MAC 8x8 阵列每 K 步消耗:
- 权重: (8, 8) FP16 = 128 字节
- 激活: (8,) FP16 = 16 字节

k_count=K 步后: 权重 K*128 字节, 激活 K*16 字节。

对于 gate_proj K=64: 权重 8192 字节 (4096 FP16)，激活 1024 字节 (512 FP16)。
但实际 per-PLLU 权重切片只有 local_out*K FP16 值，远小于 MAC 需求。
需要将权重重排为 (K, 8, 8) MAC 格式。当前用零填充。

### 4. 旧路径同样的数据流不完整

旧 lowering 路径也有 MAC 读取位置与数据写入位置不匹配的问题。
两条路径对 tiny 模型都能"运行"（执行到 HALT + 生成 token），
但产出的 token 值是由未初始化/错误格式数据决定的，不具有语义意义。

## 修改清单

1. `scripts/compile_model.py`: 添加 `--new-lowering` CLI 参数
   - `_compile_single_layer()` 传递 `use_new_lowering`
   - `_generate_new_param_table()` 生成 ParamTableLayout 格式参数表
   - `_get_projections_for_model()` 返回投影 (K, M) 列表
   - `_build_metadata()` 添加 `"lowering": "new"` 标记

2. `scripts/run_inference.py`: 自动检测新 lowering (metadata)
   - `setup_tile()`: per-PLLU 权重分片写 DRAM + 设 DMA base_regs
   - `prepare_pllu_l1()`: R3=0x3F00 + 跳过权重预加载 + 写参数表到双 buffer
   - `dry_run()`: 新 lowering 寄存器设置
   - `run_single_token()`: 从 L1[0] 读输出（新）vs L1[0x50]（旧）
