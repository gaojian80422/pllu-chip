# VEC ALU + LUT FP32 计算模式设计

## 背景

PLLU-T1 当前 VEC ALU 和 LUT 全链路 FP16 计算，导致 RMSNorm、Softmax、Attention Value 加权和 的中间结果反复截断，24 层累积后输出乱码（"床前明" → "普西" 而非 "月光"）。

PyTorch 对 RMSNorm 和 Softmax 强制 upcast 到 FP32，这是行业标准。MAC 和 Reduce 已升级 FP32 累加器，但 VEC（占全部计算指令 62%）和 LUT 仍是 FP16，是精度瓶颈。

## 设计目标

VEC ALU 和 LUT 增加 FP32 计算模式，使 RMSNorm/Softmax/Attention Value 链路全程 FP32，仅在层边界截断回 FP16。实现标准混合精度架构：**存储传输 FP16，计算 FP32**。

## 架构概览

### FP32 向量在 L1 中的存储

FP32 向量（8×FP32 = 256 bit）使用 **2 个连续 L1 slot** 存储：

```
FP16 向量 (1 slot = 128 bit):  [fp16_0][fp16_1]...[fp16_7]
FP32 向量 (2 slots = 256 bit): [fp32_0][fp32_1][fp32_2][fp32_3] | [fp32_4][fp32_5][fp32_6][fp32_7]
                                 slot N (低 4 lanes)               slot N+1 (高 4 lanes)
```

FP32 模式下地址寄存器仍指向第一个 slot，硬件自动访问 slot 和 slot+1。

FP32 临时空间约 256 bytes（L1 的 0.4%），不影响现有布局。

### VEC ALU FP32 模式

**控制方式**：VEC_OP 指令 imm 高位增加 fp32 标志位。

```
VEC_OP imm 编码:
  imm[3:0]  = op_code (不变: ADD/SUB/MUL/SCALE 等)
  imm[11:4] = lane_mask (不变)
  imm[12]   = fp32_mode (新增: 0=FP16, 1=FP32)
  imm[13]   = 保留
```

**FP32 模式行为**：
- 读取: 从 L1[addr] 和 L1[addr+1] 读取 8×FP32（两次 128-bit 读取）
- 计算: 8-lane FP32 运算（add/sub/mul/scale 全部 FP32 精度）
- 写回: 结果 8×FP32 写到 L1[dst] 和 L1[dst+1]（两次 128-bit 写入）
- 周期: 2 cycle（vs FP16 的 1 cycle，因为 2 次 L1 访问）

**支持的 FP32 操作**（和 FP16 相同操作码）：
- ADD, SUB, MUL, SCALE — RMSNorm/Softmax/Attention 核心操作
- ABS, NEG, SQUARE — RMSNorm 需要
- 其他操作（CMP_GT, SELECT, CAST 等）FP32 模式下行为未定义，编译器不生成

### 新增转换指令

复用 VEC_OP 操作码空间新增两个操作：

```
VEC_OP op_code:
  现有 0-15 操作码中，13 (CAST_F16_I4) 之后有空间
  新增:
    op=16 (0x10): CVTF16F32  L1[dst,dst+1] = expand(L1[src1])     8×FP16 → 8×FP32
    op=17 (0x11): CVTF32F16  L1[dst] = truncate(L1[src1,src1+1])  8×FP32 → 8×FP16
```

注意: 这需要 op_code 从 4-bit 扩展到 5-bit，或者复用 imm[12]=1 时的操作码空间。推荐后者——当 fp32_mode=1 时，op=0 表示 CVTF16F32，op=1 表示 CVTF32F16，op=2+ 为 FP32 版的 ADD/SUB/MUL 等。

**简化方案**：不新增操作码，转换通过编译器用 VEC SCALE ×1.0 实现（FP16→FP32: 读 FP16 写 FP32；FP32→FP16: 读 FP32 写 FP16），用 fp32 标志组合控制读写格式。

实际推荐：用 2-bit 控制输入输出格式：

```
imm[12] = input_fp32  (0=输入从1 slot读FP16, 1=输入从2 slots读FP32)
imm[13] = output_fp32 (0=输出写1 slot FP16, 1=输出写2 slots FP32)

组合:
  00: 纯 FP16（向后兼容，现有行为）
  01: FP16 输入 → FP32 计算 → FP32 输出（upcast 入口）
  10: FP32 输入 → FP32 计算 → FP16 输出（downcast 出口）
  11: FP32 输入 → FP32 计算 → FP32 输出（中间链路）
```

这样不需要新操作码，现有 16 种 VEC 操作全部自动支持 FP32。

### LUT FP32 模式

```
LUT_EXEC imm 编码:
  imm[7:0]  = count (不变)
  imm[8]    = input_fp32  (0=FP16输入, 1=FP32输入从2 slots读取)
  imm[9]    = output_fp32 (0=FP16输出, 1=FP32输出写2 slots)
```

**LUT 内部计算**：
- 查表: 表条目保持 FP16（256 条 × 16-bit，硬件不变）
- 插值: **FP32 精度**（线性插值在 FP32 域计算）
- 输入归一化: FP32（range_min, range_max, inv_range 已是 FP32）
- 输出: 根据 output_fp32 标志决定 FP16 或 FP32

这样 exp() 和 rsqrt() 的查表结果保持 FP32 精度流入后续 VEC 计算，不会被截断。

### 典型数据流（RMSNorm）

```
L1 FP16 → [VEC SQUARE, in=FP16 out=FP32] → L1 FP32
         → [REDUCE SUM FP32] → R11 (FP16 标量)
         → [LUT rsqrt, in=FP16 out=FP32] → L1 FP32 (rsqrt 值)
         → [VEC SCALE, in=FP32 out=FP32] → L1 FP32 (x * rsqrt)
         → [VEC MUL, in=FP32 out=FP16] → L1 FP16 (× gamma, 截断回 FP16)
```

### 典型数据流（Softmax）

```
L1 FP16 scores → [REDUCE MAX] → max (FP16 标量)
               → [VEC SUB, in=FP16 out=FP32] → L1 FP32 (scores - max)
               → [LUT exp, in=FP32 out=FP32] → L1 FP32 (exp 值)
               → [REDUCE SUM FP32] → sum (FP16 标量)
               → [LUT reciprocal, in=FP16 out=FP32] → L1 FP32 (1/sum)
               → [VEC SCALE, in=FP32 out=FP16] → L1 FP16 (softmax 概率)
```

### 典型数据流（Attention Value 加权和）

```
for each token:
  L1 FP16 V[token] → [VEC SCALE score, in=FP16 out=FP32] → FP32 临时
  FP32 output      → [VEC ADD, in=FP32 out=FP32] → FP32 累积
最后:
  FP32 output      → [VEC SCALE ×1, in=FP32 out=FP16] → L1 FP16
```

## 硬件改动摘要

| 模块 | 改动 | 面积影响 |
|------|------|---------|
| VEC ALU | 8×FP32 加法器 + 8×FP32 乘法器，与 FP16 路径 mux | ~3× VEC 面积 |
| VEC L1 接口 | 支持 2-slot 连续读写（2 cycle） | 控制逻辑少量增加 |
| LUT | 插值用 FP32，输出路径加 FP32 选项 | FP32 乘法器 1 个 |
| Sequencer | 解码 imm[12:13] 传递 fp32 标志 | 极少 |
| L1 SRAM | 不变 | 无 |
| 总芯片 | VEC 面积占芯片 ~5%，3× VEC ≈ 芯片 +10% | 可接受 |

## ISA 编码

```
VEC_OP:  [31:26]=opcode(0x0A), [25:22]=dst, [21:18]=src1, [17:14]=src2
         [13]=output_fp32, [12]=input_fp32, [11:4]=lane_mask, [3:0]=vec_op_code

LUT_EXEC: [31:26]=opcode(0x0B), [25:22]=dst, [21:18]=src1
          [9]=output_fp32, [8]=input_fp32, [7:0]=count
```

## 验收标准

1. 仿真器 + 编译器全链路：Qwen2.5-0.5B "床前明" → "月光"（与 CPU FP16 参考一致）
2. 全量 pytest 通过（更新精度相关测试）
3. RTL 编译通过
4. hardware_spec.md 同步更新
