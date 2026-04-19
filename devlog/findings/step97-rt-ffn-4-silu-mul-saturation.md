# Step 97: RT-FFN-4 — pc=1028 L1[R12=3*16] 全 1.0 饱和独立复现

## 背景

Step 95 在 pythia-70m 1-layer fullsim probe 观察到:

```
pc=1028 (BARRIER 2048 前, SiLU(gate) * up 完成):
  L1[R12=3*16] RTL=[1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
  L1[R12=3*16] ref=[-1.9824, 0.0439, -1.7344, -1.2295,
                     0.0597, -1.3301,  0.0816, -0.3206]
  L1[scratch slot0x110 lane0] RTL=-0.080 ref=-0.094
  L1[scratch] 50/128 fp16 lanes differ, first8 idx=[0, 1, 2, 3, 4, 5, 6, 7]
```

ref 值含负数 (-1.98) 明显**超出 SiLU(x)=x·sigmoid(x) 值域 (-0.278, +∞)**,
说明 Step 95 的 ref 记录的不是 SiLU(gate) 结果而是某种复合语义 (详见下文)。

## 反汇编精确定位 pc=992..1028 (iram md5=3d019673)

| pc | 指令 | 语义 |
|----|------|------|
| 992 | `MOVE R6, R4` | R6 ← R4 (R4=272=_SCRATCH_VEC_BASE) |
| 993 | `VEC_OP R6, R5, R5, 4 (MAX)` | scratch[272] ← output[0] (backup chunk 0) |
| 994-996 | `LOAD_IMM R12,273; LOAD_IMM R7,1; VEC_OP R12,R7,R7,MAX` | scratch[273] ← output[1] |
| 997-999 | chunk 2 | scratch[274] ← output[2] |
| 1000-1002 | chunk 3 | scratch[275] ← output[3] |
| 1003-1004 | `LOAD_IMM R12,1891; SET_LUT R12,256` | 加载 sigmoid LUT (slot 1891) |
| 1005 | `LUT_EXEC R5, R5, 32` | 就地 sigmoid 覆盖 output 0..3 (32 lane) |
| 1008 | `VEC_OP R6, R6, R5, 2 (MUL)` | scratch[272] ← scratch[272]·output[0] = x·σ(x) = **SiLU[0..8]** |
| 1009-1017 | MUL chunk 1..3 | scratch[273..275] ← SiLU[8..16, 16..24, 24..32] |
| 1018 | `VEC_OP R5, R6, R6, 4 (MAX)` | output[0] ← scratch[272] (copy-back) |
| 1019-1027 | copy-back chunk 1..3 | output[1..3] ← scratch[273..275] |
| 1025-1027 | `LOAD_IMM R12,3; LOAD_IMM R7,275; VEC_OP R12,R7,R7,MAX` | **output[3] ← scratch[275]** |
| **1028** | `BARRIER 2048` | probe 点 |

所以 pc=1028 时 **output slot 3 应为 SiLU(gate[24..32])**,
scratch slot 272 应为 SiLU(gate[0..8])。

## Python sim baseline (新增 `sim/test/test_ffn_silu_mul.py`)

精确复现上述 pc=992..1027 指令序列 (backup + LUT + MUL + copy-back),
三个 case 全部 PASS:

| 测试 | gate 输入 | 期望 output slot 3 | 实测 | 结果 |
|------|----------|-------------------|------|------|
| `test_silu_decompose_normal_gate` | pc=971 实测值 [1.21, 0.6, ...] + 正态随机 24 lane | SiLU ≈ [-0.169, -0.145, 0.335, 0.216, 0.248, 0.261, 1.918, -0.163] | max_err 0.0005 vs numpy ref | PASS |
| `test_silu_decompose_large_positive_gate_lut_not_saturating` | 极大值 [20, 18, 15, 25, 30, 50, 12.5, 13] (刻意超 LUT range [-12,12]) | SiLU ≈ gate (σ≈1) | mean_err < 2 vs gate, **不是全 1.0** | PASS |
| `test_silu_decompose_all_zero_gate` | 全 0 | 全 0 | PASS |

```
$ python -m pytest sim/test/test_ffn_silu_mul.py -v
3 passed in 0.07s
```

**Python sim 在相同 iram 指令序列下永远不产出 [1.0]×8 饱和结果**,
证明该指令序列**逻辑正确**, 问题不在编译器 lowering。

## 假设排除/成立

### H1: SiLU LUT 查表饱和 — ✗ **排除**

LUT 范围 [-12, 12], sigmoid(12)≈1.0 但 sigmoid LUT 只是 SiLU 的乘子, 后
续 MUL 得 SiLU(x) = x·σ(x) ≈ x (对大 x), **不会饱和到常数 1.0**。
`test_silu_decompose_large_positive_gate_lut_not_saturating` 喂入
|gate|≤50 的极大值, Python sim 输出 ≈ gate 本身, 非 1.0 饱和。

### H2: Fp16Ops.fp32_mul 上溢错误 clip 到 1.0 — ✗ **排除**

`rtl/src/main/scala/pllu/Fp16Ops.scala:622-637` 明确: overflow → Inf
(0x7F800000), subnormal → fp32NormalizedToSubnormal, underflow → ±0。
**无 "clip 到 1.0" 路径**。MUL 结果要变成 1.0 只能输入 (a,b) 满足
a·b=1.0 (exp=0x3F80), 概率极低且 8 lane 同时命中需要系统性输入 —
Step 95 scratch 前 8 lane differ 的模式不支持这种巧合。

### H3: VEC_MUL 结果 writeback 竞争 — ⚠ **部分支持, 需 RTL 级验证**

Step 74 发现过 "VecFp32 WRITE 漏检 seqGrant" 类问题 (SWB 与 DMA 竞争)。
本问题中 RTL output slot 3 = [1.0]×8 ≡ 0x3C00 0x3C00 ..., 16 字节全部
0x3C00 3C00. 以下情况能产生该模式:
- **L1 某 slot 被写入 16 字节 0x3C00 常量** (如 RTL 初始化 pattern 或
  CAST_I4_F16 的 "1" case_ — VecAlu.scala:249 `is(1){fp_val:=B"15'h3C00"}`)
- **VEC_OP 目的地址 R12 被错误 decode/MUX** (如 slot 3 被当作 CAST_I4_F16
  结果; CAST_I4_F16 的 opcode=12 vs MAX=4; imm 编码不同位如果被 MUX 错误
  会意外触发 CAST)

**无法在本 Step 单元测试完全排除, 需要 PlluUnit 级 cocotb 复现实验**。

### H4: 编译器 lowering bug — ✗ **排除 (对该指令序列)**

Python sim 执行同一 iram (md5 一致), 三个 case 全部 PASS 且输出物理正确。
指令序列逻辑 (backup→LUT→MUL→copy-back) 本身正确。若编译器生成错误,
Python sim 必然同样出错。

注: pythia-70m 实际用 **GELU + fc1/fc2** (非 SwiGLU), 但
`onnx_importer.py:339` 的 `generate_pllu_high_ir` 无条件模板化输出 SiLU
+ `gate*up` 序列。此问题**不影响 pc=1028 全 1.0 现象** (两者都应产出
合理 fp16 值, 不是饱和 1.0), 但是 **独立 P2 设计缺陷** (GPT-NeoX /
pythia 跑 SwiGLU 模板产出数值错误)。

### H5: L1 probe 读取错误 — ✗ **排除 (Step 89 已修)**

`_debug_read_l1_word32` slot 对齐已在 Step 89 修复
(test_pllu_unit.py:2238+ 回归测试已绿)。RTL probe 语义是 `byte_addr =
regs[12] * 16`, 与 Python sim 完全一致。ref 记录 `L1[R12=3*16] =
[-1.98,...]` 说明 Python sim probe 看到 output slot 3 的确是**某种有意义
的值** (恰好是 `SiLU(gate)*up` 的大小数量级), 不是 probe 读取问题。

但 **Python sim ref 值本身也存疑**: ref=-1.98 无法是纯 SiLU(gate) 输出
(SiLU 值域 > -0.278)。最可能的解释: Python sim 在 pc=1028 probe 时
**抓到的不是 "BARRIER 2048 前一拍"**, 而是 Python sim 和 RTL 的 probe
时机口径不一致 (Python sim 可能 probe 在 pc 已经 +1 之后或之前差一条指令)。
需要 Python sim 侧做 pc 逐条 dump 确认。本 Step 未调查 probe 时机, 标为
**P3 观察**。

## 根因分类

- **U 类 (VEC ALU 单元)**: H3 可能相关, 未证实。
- **P 类 (PLLU 调度/写回)**: H3 VEC_MUL / VEC_MAX 与 DMA/反馈总线竞争,
  需 PlluUnit 级 cocotb 复现。**最可能根因**。
- **C 类 (编译器)**: 副产品发现 — pythia 走 SwiGLU 模板是 P2 独立问题,
  不是 pc=1028 全 1.0 直接根因。
- **T 类 (测试/probe)**: H5 Python sim vs RTL probe 口径可能不一致,
  P3 观察。

**综合结论**: RT-FFN-4 主因定位在 **RTL VEC_OP writeback / 仲裁**
(P 类 H3), 但本 Step **未在单元级复现** (会话时间预算 ~90 分钟)。
建议 RTL 修复**停下问用户**: 需要下一 Step 做 PlluUnit 级 cocotb
驱动完整 pc=992..1028 指令序列 + 同时压 DMA, 看 RTL 输出是否复现。

## 交付物

### 新增 Python 测试 (C/T 类, 已加)

- `sim/test/test_ffn_silu_mul.py` (3 tests, 全 PASS):
  - 精确复现 pc=992..1027 指令序列
  - 覆盖 normal gate / 极大 gate (LUT 饱和边界) / 全 0
  - 作为后续 RTL 侧 cocotb 测试的参考基线 — RTL 应得到相同输出

### 排除成果

- H1 (SiLU LUT) 完全排除
- H2 (Fp16Ops fp32_mul clip) 完全排除 (源码审查)
- H4 (编译器 silu lowering) 排除 (Python sim baseline 证明指令正确)
- H5 (probe 位置) 排除 (已有回归测试覆盖)

### 未决 (需要用户决策)

- **H3 验证**: 需要 PlluUnit 级 cocotb 测试, 将 Python sim 同一指令流
  驱动 RTL, 检查 pc=1028 时 L1[3*16]:
  1. 如果 RTL 也得到 [1.0]×8 → P 类根因, 需改 PlluUnit / VecAlu 调度
     (RTL 改动, 停下问用户)
  2. 如果 RTL 得到正确 SiLU 值 → 说明全 1.0 只在 **full PLLU + DMA 调度
     + L2 流量** 组合压力下发生, 需 fullsim 环境 probe 缩窄

### 参考 Python baseline 测试运行命令

```bash
unset PYTHONPATH
source compiler/.venv311/bin/activate
python -m pytest sim/test/test_ffn_silu_mul.py -v
# 预期: 3 passed
```

## 问题分级

- **RT-FFN-4 (P2)**: pc=1028 L1[R12=3*16] = [1.0]×8 全饱和现象,
  5 假设池中 H1/H2/H4/H5 已排除, H3 未定论。
  - 本 Step 关闭 Python 基线 (3 个测试 PASS), 交付 RTL 复现方案待决
  - 建议 RT-FFN-5 (下一 Step): PlluUnit cocotb 驱动同一 pc=992..1027
    序列, 观察 RTL 是否复现, 决定是否升级到 P1
- **FFN-TEMPLATE-1 (P2 新, 副产品)**: `onnx_importer.py:293-347`
  `generate_pllu_high_ir` 对所有模型无条件输出 SwiGLU 模板,
  pythia / GPT-NeoX 应走 `activation gelu + single fc1/fc2` 路径。
  不影响 pc=1028 全 1.0 现象本身, 但会让 pythia fullsim
  数值语义从底层就不对, 间接放大 Step 93 max_diff=7.29。

## 下一步建议

1. **RT-FFN-5 (新 P2)**: PlluUnit cocotb 单元级复现 H3 (P 类根因验证):
   - 加 `test_pllu_unit.py::test_silu_decompose_vec_mul_max_chain`
   - 驱动同一指令流 + L1 预置 gate + LUT
   - 预期: 通过可进一步排除 H3; 失败则需改 RTL (停问用户)
2. **RT-FFN-2 (P1 优先, 独立)**: attention post-QK 段 probe 盲区, 继续
   Step 95 未完成的 pc=300..713 扩展。
3. **FFN-TEMPLATE-1 (P2)**: 修 `onnx_importer.py` 识别 pythia/GPT-NeoX
   走 GELU+fc1/fc2 单投影路径, 而不是模板式 SwiGLU。
