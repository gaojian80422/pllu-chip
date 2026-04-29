---
name: Step 131 RT-SIM-1 — 修复 LUT 分配偏移 bug, layer 0 cos 0.27→0.65
description: l1_allocation.py SoftmaxOp lut_index 只 +1 但实际用 2 slots 导致 LN2/GeLU LUT 错位; op_lowering.py exp/recip SET_LUT 共用同 slot. 修后 GeLU LUT 对齐, FFN/LN 全 PASS, 但 attention 暴露下一个 bug.
type: project
---

# Step 131 / RT-SIM-1 — 修复 LUT 分配偏移 bug

## 根因 (Step 130 + Step 131 反汇编精读)

`compiler/python/pllu_compiler/passes/l1_allocation.py`:
原代码 `SoftmaxOp.isa(op) or RmsNormOp.isa(op) or LayerNormOp.isa(op)` 共享一个分支,
`lut_index += 1`. 但 SoftmaxOp 内部 lower 为 exp + reciprocal **两次 SET_LUT**, 应占
2 个 LUT slot. 单 +1 导致后续所有 LUT addr 偏移 -1.

`compiler/python/pllu_compiler/passes/op_lowering.py:1963 + 2139`:
SoftmaxOp 内部的 exp 和 reciprocal SET_LUT 都用 `_get_l1(qk_op, "lut_addr", ...)`,
即同一 LUT slot 重复加载 — 第 2 次 SET_LUT 实际还是读到 exp 的 data.

修复前 .pllu SET_LUT addr:
```
PC  151 (LN1)   R12=1792 (idx 0 rsqrt)  ✓
PC  398 (exp)   R12=1792 (idx 0 rsqrt)  ✗ 应是 1825 (idx 1)
PC  633 (recip) R12=1792 (idx 0 rsqrt)  ✗ 应是 1858 (idx 2)
PC  862 (LN2)   R12=1858 (idx 2 recip)  ✗ 应是 1891 (idx 3)
PC 1000 (gelu)  R12=1891 (idx 3 rsqrt)  ✗ 应是 1924 (idx 4)
```

GeLU 实际加载了 rsqrt LUT (range [1, 4], table[0]=1.0). FFN_up output (含负值)
clamp 到 rmin=1 后 normalized=0 → table[0]=1.0 → **GeLU 输出全 1.0 → MUL 后 = identity**.
sim FFN_down 实际用 pre-GeLU FFN_up 作 activation. 链式效应导致 layer 0 hidden
cos vs HF = 0.27.

## 修复

### Fix #1 (l1_allocation.py)

把 SoftmaxOp 单独成一个分支, 占 2 个 slot 并写两个 attribute:
```python
elif SoftmaxOp.isa(op):
    op.attributes["l1.lut_addr"] = _i32_attr(layout.lut_addr_for(lut_index))
    op.attributes["l1.lut_addr_2"] = _i32_attr(layout.lut_addr_for(lut_index + 1))
    lut_index += 2
elif RmsNormOp.isa(op) or LayerNormOp.isa(op):
    op.attributes["l1.lut_addr"] = _i32_attr(layout.lut_addr_for(lut_index))
    lut_index += 1
```

### Fix #2 (op_lowering.py)

SoftmaxOp 内部 exp / reciprocal SET_LUT 用 softmax_op (不是 qk_op), reciprocal
读 `lut_addr_2`:
```python
# exp
lut_addr = _get_l1(softmax_op, "lut_addr", _LAYOUT.lut_start)
# reciprocal
lut_addr_recip = _get_l1(softmax_op, "lut_addr_2", _LAYOUT.lut_start)
```

## 验证

修复后重 compile Pythia-70m, 5 个 SET_LUT addr 全部正确:
```
PC  151 R12=1792 (rsqrt LN1)   ✓
PC  402 R12=1825 (exp)         ✓
PC  637 R12=1858 (recip)       ✓
PC  866 R12=1891 (rsqrt LN2)   ✓
PC 1004 R12=1924 (gelu_gate)   ✓
```

sim layer 0 vs HF:
```
                 修前      修后
norm           20.10    11.37   (HF=8.86)
cos             0.27     0.65
```

op-level cos 检查:
```
LN1            cos=0.99976   ✓
LN2            cos=0.99996   ✓
FFN_down       cos=0.99999   ✓ (从 0.45 → 0.99999, 大幅改善)
O_proj         cos=0.16      ✗ (新发现 broken — attention output 错)
```

## 新发现的下游 broken

attention output (sim attn_concat) 修 LUT 之前 cos=1.0 是 **假象**: LUT 错位让
softmax 输出近似 delta function (因 exp(rsqrt 输出 garbage)), attention 输出
≈ V single-token. 修了 LUT 之后 softmax 真的工作, 暴露 attention 内部 fp16 数值
精度 / online softmax 实现 bug:
- sim attn_concat norm=15.95 vs HF V_concat=10.40
- cos = -0.008 (几乎正交 with V_concat)
- O proj 自己 cos=1.0 (sim attn_concat @ W_O + b_O 正确), 错在 attn_concat 输入

## 下一步 Step 132

调试 attention 内部 fused QK + softmax + V 的 online softmax 实现, 比对 HF
attention single-token (= V_concat) 行为. 候选: query prescale 因子错 / FP16
sum_exp 累加溢出 / online correction 错位 / KV cache 写入位置错.

## 修复影响

修了 2 处 compiler bug, 通用性:
- 任何用 SoftmaxOp 的模型 (所有 Transformer) 都受益
- `lut_addr_2` attribute 新加, 静态 verify pass 不需改 (它只检 src+imm count)
- 重 compile Pythia 通过, 没破坏 SubroutineExtraction 等优化

## 工作区状态

- 改 `compiler/python/pllu_compiler/passes/l1_allocation.py`
- 改 `compiler/python/pllu_compiler/passes/op_lowering.py` (2 处 SET_LUT 用 softmax_op)
- /tmp/step133_pythia_compiled/ 是修复后 compile 产物
- /tmp/layer0_op_dumps_fixed.npz 18 个 BARRIER snapshot
- finding (本文件) + PROGRESS 更新
