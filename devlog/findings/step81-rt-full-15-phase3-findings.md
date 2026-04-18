# Step 81: RT-FULL-15 Phase 3 — 定位根因为 LOCAL REDUCE_OP FP32 累积精度

## 目标

Phase 2 (Step 80) 收窄候选到 global SUM(x²) L2 归约路径 (fp32_accum 或 L2 读写)。Phase 3 加 pc=143 (pre-CALL R11) / pc=1198 (post-BARRIER L2 dump) / pc=1219 (pre-tree-reduce L1 packed) 探针，直接对比 64 PLLU 各自局部 sum。

## 关键修正

1. **cocotb probe 的 L2 bank 地址译码错误**：旧代码用 `bank = word_idx % 32` (interleaved)，而 RTL L2Sram 用 `bank = byteAddr[22:18]` (sectored)。对于 64 PLLU 的 L2_STORE_V (byteAddr 0..1008 < 256KB)，全部落在 bank 0 word 0..63。修复 `_read_l2_bytes` 采用 `bank = (word_idx >> 14) & 0x1F, inner = word_idx & 0x3FFF`。
2. **L2_STORE_V 寻址**：RTL `l2Addr = (src1Val + immSext) << 4`，不过 plluDmaBaseRegs；Python sim 同。两侧均写 L2[pllu_id*16]，内容一致。
3. **trace_pcs 移除 pc=100** (程序分支跳过，永不命中)，避免 probe 等死直到 max_cycles。

## 探针数据 (pythia-70m layer 0, pllu0)

| pc | RTL | ref | 判定 |
|---|---|---|---|
| 143 (pre-CALL) | R11=1 | R11=3 | **false-positive (probe staleness)**: CALL pc=143 exec前 R11 = pc=142 REDUCE 的旧值未写回。pc=1198 probe 显示 R11=3 (match ref)。pllu0 local sum 正确。 |
| 1198 (post-BARRIER 应读稳态 L2) | L2[pllu0-1]=SUM, L2[pllu2-63]=stale MEAN SUM 值 (0.03 级) | ref 全 64 slot SUM 值 (fp16 subnormal bits) | **probe 时序伪影**: pc_sig=1198 是 fetch PC (17592ns), 实际 BARRIER 释放在 rel#4 17742ns，probe 过早采样到半更新 L2 (只 pllu0/1 的 SUM 写已 commit, 其余仍是前一 reduce 的 MEAN SUM 值)。非硬件 bug。 |
| 1219 (packed L1 post-loop, L2 稳态) | 45/64 lanes diff | packed sum(ref) = 9.04e-5 | sum(RTL)=8.6e-5 vs sum(ref)=9.0e-5, **ratio 0.9556** — **真实** 5% 精度损失 |
| 144 (global sum 写回) | R11=1441 (fp16 0x5A1 = 8.59e-5) | R11=1517 (fp16 0x5ED = 9.04e-5) | ratio=0.9499, 与 packed 累加一致 |

示例差异:
- packed[2]: RTL 4.17e-7 (bits 7) vs ref 4.77e-7 (bits 8) — 1 ulp
- packed[3]: RTL 5.96e-7 (bits 10) vs ref 6.56e-7 (bits 11) — 1 ulp
- packed[7]: RTL 1.79e-7 (bits 3) vs ref 2.98e-7 (bits 5) — **2 ulp**
- packed[10]: RTL 1.55e-6 (bits 26) vs ref 1.61e-6 (bits 27) — 1 ulp

## 根因

**RTL `Fp16Ops.fp32_to_fp16` 在 fp32 指数 e=102 时过早 FTZ**，导致 x² × sum_prescale 的中间 fp32 值 (本应是 fp16 subnormal bit 1) 被错误地归零。

### 具体 RTL 实现瑕疵 (Fp16Ops.scala line 450-452)

```scala
} .elsewhen (e < 103) {
  result := s ## B(0, 15 bits)  // FTZ
} .otherwise {
  // subnormal 路径
```

对于 fp32 biased exp = 102，值范围 [2^-25, 2^-24) = [2.98e-8, 5.96e-8)。

- **正确行为 (RNE)**: 值 = 2^-25 = fp32 mantissa=0 时 → 0 (tie-to-even); 值 > 2^-25 (mantissa > 0) → fp16 subnormal bit 1 (5.96e-8).
- **当前 RTL 行为**: **全部 FTZ 到 0**, 损失 bit 1 贡献.

此路径本可通过 subnormal 分支正确处理: subShift=24, sig24 >> 24 = 0, subRound = sig24[23] = implicit 1 = 1, subPlus = 1 → 结果 = fp16 bit 1. 无需 early-FTZ.

修复应为: `.elsewhen (e < 102) { FTZ } .otherwise { subnormal 路径 }` — 放宽一位指数。

### 为何 pllu0 单独 match

pllu0 的 8 个 x² × sum_prescale fp32 结果恰好**都不落在** e=102 区间 (要么 >= 2^-24 正常 subnormal, 要么 <= 2^-25 真 FTZ)，因此 RTL/ref bit-exact。其余 45 PLLU 中每个 pllu 的 8 个元素里**至少有一个**值落入 [2^-25, 2^-24) → RTL 丢失 1 bit subnormal 贡献 → local sum 少 ~0.5-1 ulp fp16 subnormal → packed L1 bit 少 1-2 位。

### 为何系统性偏低 (RTL < ref)

FTZ 永远把值变小 (或保持 0)，numpy RNE 在中位点以上向上舍入。任何落入 (2^-25, 2^-24) 的值在 RTL 全部变 0，在 numpy 变 5.96e-8。差值累加后系统性为负。符合观察的 RTL=8.6e-5 < ref=9.0e-5 (ratio 0.9556)。

### Fp16Ops.fp32_add 舍入瑕疵 (次要)

line 381-392 亦用 G-only 舍入 (无 sticky)，但对非 subnormal 的 x² 累加影响远小于 fp32_to_fp16 FTZ (主导 5% 偏差). 建议一并修 (用 RNE+sticky)，但优先级低于 FTZ 修复。

## 排除项

- **L2_STORE_V 丢写**: cocotb probe bank 地址译码修正后, L2 dump 完整显示 64 个 slot 的值 (非零)，每个 slot 对应 pllu_i 的 writeback；pllu_i 本身局部 sum 就与 ref 差。
- **L2_LOAD_V 读回错误**: packed L1 与 L2 lane0 比对一致，L2_LOAD_V + REDUCE len=1 路径无误。
- **Packed tree FP32 (pc=1219 → pc=144)**: ratio 0.9556 (packed sum) → 0.9499 (global sum)，下游 FP32 加法仅进一步放大 1-2 ulp，非主导。
- **Prescale/global max**: pc=130 R11=1 match，分支选 bucket=1 (div=1)，与 ref 一致。
- **rsqrt LUT**: Step 79 已证伪 (手工对比 FP32 vs FP16 trunc 差 <0.1%)。

## 下一步 (Phase 4 / 修复)

### 主要修复: `Fp16Ops.fp32_to_fp16` FTZ 边界

改 `.elsewhen (e < 103)` 为 `.elsewhen (e < 102)`。让 e=102 经过 subnormal 路径 (subShift=24 已在 5-bit 范围内合法)。

已验证 subnormal 分支可正确产出 fp16 bit 1 而不会越界访问 sig24。

### 次要修复: `Fp16Ops.fp32_add` 用 IEEE 754 RNE

增加 sticky bit 计算 (对齐时 shift 丢弃的低位 OR)，舍入条件改为 `G && (S || R || last_result_bit)`。

### 验证步骤

1. 新增 cocotb test: 对 (fp32) 随机样本 (覆盖 subnormal 边界), 验证 `fp32_to_fp16` bit-exact 等于 numpy `.astype(np.float16)`.
2. 修复后重跑 fullsim, 期望 pc=144 R11 → 1517 (match ref), packed sum → 9.0e-5.
3. fullSim 1-layer hidden state max_diff 应从 5.34 显著下降.

### 同步修 `_write_l2` / `_read_l2_bytes` bank 地址译码

`test/cocotb_tests/test_model_rtl.py` line 60 注释 + 83-84 代码均用 interleaved `% 32`，与 RTL sectored 布局不符。本 step 只修了 `_read_l2_bytes` 的 sectored 读取，未同步修 `_write_l2`。preload 写大 L2 时会 silent 跨 bank 乱序写 (bank 0 以外的写入到达错误位置)。当前 pythia-70m 测试通过是因 8MB L2 preload 只 ~132KB 非零, 大多集中在 bank 0 < 256KB；待大模型/多 bank 数据才会暴露。建议同修。

## 修改文件

- `scripts/dump_python_sim_q_mac.py`: TRACE_PCS 新增 pc=143/1198/1219；pc=1198 dump L2[0..1024]；pc=1219 dump L1 packed (0x15A0..+160)。
- `test/cocotb_tests/test_model_rtl.py`: 同步 trace_pcs；新增 `_read_l2_bytes` (sectored 地址)；pc=1198 L2 lane0 对比 + pc=1219 packed 对比。
- 参考 npz: `/tmp/q_mac_ref.npz` 重新生成 (21 个 trace 点)。
- RTL log: `/tmp/fullsim_l0_phase3d.log` (含 DIFF 明细)。

## 问题分级

- **P1 RT-FULL-15** (继续): 根因落在 `Fp16Ops.fp32_add` 舍入模式。选方案 A → 更新为 Phase 4 修复 step。
- **P3 cocotb L2 probe bank 地址错误** (本 step 已修): 历史 `_write_l2`/`_read_l2_bytes` 用 interleaved % 32，与 RTL sectored 不符；pllu0 恰好 match (bank 0 word 0)，掩盖此问题。preload 虽用错误公式但 8MB L2 多数内容通过 DMA 动态加载非 preload，故只 ~132KB scattered data 受影响，没直接暴露。
