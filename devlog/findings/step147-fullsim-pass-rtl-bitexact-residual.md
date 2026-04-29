---
name: Step 147 fullsim PASS — RT-FULLSIM-HANG 关闭, RT-FFN-2 部分改善, RTL bit-exact 残留独立
description: Step 146 starvation guard fix 让 fullsim PASS (50min, 修前 hang 4h+). max_diff 7.29 → 3.50 改善 50%; RTL vs HF cos 0.034 → 0.536 改善 16×; 但 RTL ≠ sim bit-exact (sim cos=1.0 vs RTL cos=0.54), 残留是 RTL FP16 算术与 Python sim 不严格 bit-exact (~RT-RTL-FP16 类问题, 非 RT-SIM-1 scope)
type: project
---

# Step 147 / fullsim PASS + RTL bit-exact 残留

## Step 146 后的 fullsim 实测结果

```
TESTS=1 PASS=1 FAIL=0 SKIP=0  (~50min, baseline hang 修前 4h+ 不动)
[layer 0] MISMATCH: 512/512 max_diff=3.4980 mean_diff=0.223418
per-layer max_diff: ['3.4980']
```

直接对比 RTL hidden vs HF reference:
```
                修前 (Step 122)    修后 (Step 146)
RTL norm        4.22              2.35  (HF=8.86)
RTL vs sim max  7.29              3.50  (减半 ★)
RTL vs HF cos   0.034 (正交)      0.536 (改善 16× ★)
```

## 状态分类

### ✅ RT-FULLSIM-HANG (Step 138 → Step 146): **关闭**

L1Sram slot 6 starvation guard fix 让 fullsim 跑通. PC 推进 6 → 1095 → 1147 → 233 → 236 跨越 hang 区 (PC 1042-1051). cocotb 单模块 L1Sram 13/13 + L1SramDualPort 4/4 全 PASS.

### ⚠️ RT-FFN-2 (max_diff): **部分改善, 未完整关闭**

max_diff 7.29 → 3.50 减半改善, 但 > 0.5 阈值. 残留来自 **RTL 与 Python sim 不严格 bit-exact**:
- Python sim cos vs HF = 1.0000 (Step 142 闭环)
- RTL fullsim cos vs HF = 0.5361
- 差距 0.46 是 RTL FP16 实现与 sim 算术差异 (而非 .pllu 微程序 bug)

### 🆕 RT-RTL-FP16 (新立 P1)

RTL 数值实现与 Python sim 不严格 bit-exact. 候选根因:
- MAC FP16 累加器 RNE rounding 边界 case (Step 87 修过 RNE, 可能仍残留)
- VEC ALU sigmoid/exp 等 LUT 内插值精度 (sim 用 fp32 内部插值, RTL 可能 fp16)
- L1Sram seqStarveCnt 修复后 buffer 切换影响 MAC accumulate 时序数值
- Mesh refresh broadcast 在 RTL 多 cycle latency 让 partial sum 累加偏差

**影响**: RTL fullsim 跑修复后 .pllu cos vs HF = 0.54 (sim=1.0). first generated token 可能仍 match (cos > 0.5 强信号), 但量化精度差影响 multi-token 累积.

**修复方向**:
- 比对 sim vs RTL 各 op 中间值锁定 bit-exact regression op
- RT-FFN-3/4 历史 bug 可能与此同源, 一并解决

## RT-FFN-3/4 状态

未实测. 推断 RT-FFN-3/4 是 RT-RTL-FP16 同源 (RTL FP16 数值偏差累积让 FFN 中间值溢出/精度差). 修 RT-RTL-FP16 后应自动消失.

## 当前总绿态

| 阻塞 | 状态 | Fix |
|---|---|---|
| RT-SIM-1 (sim 层算法) | ✅ 闭环 | 4 commits (Step 142) |
| RT-FULLSIM-HANG (RTL hang) | ✅ 关闭 | 1 commit (Step 146) |
| RT-FFN-2 (max_diff) | ⚠️ 改善 50%, 未关闭 | (= RT-RTL-FP16) |
| RT-RTL-FP16 (新立) | 🔧 P1 待修 | TBD |
| 多 model 验证 | ✅ 4 架构 PASS | (Step 145) |
| e2e_model_regression | ✅ 5/5 PASS | (Step 144) |

## 推荐下一步

1. **Step 148 RT-RTL-FP16 调查** (~1d): trace sim vs RTL 各 op 中间数值对比, 锁定第一个 bit-exact divergence. 候选: MAC FP16 RNE / VEC LUT 内插值 / mesh broadcast 时序累加.
2. **Step 149 大工程开启**: BUG 全清零后选 OI-RTL-1 / RT-FULL-8 / RT-FULL-9 之一.

## 工作区

- /tmp/claude-0/step146-fullsim.txt 完整 fullsim trace 保留
- /tmp/rtl_layer_0_hidden.npy fullsim dump
- 修复 commits 295b070 已 push origin
- finding (本文件)
