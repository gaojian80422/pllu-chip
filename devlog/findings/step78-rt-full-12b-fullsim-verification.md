# Step 78: RT-FULL-12b fullSim 验证 — fix 生效但 max_diff 不变

## 目标

验证 RT-FULL-12b (ReduceUnit FP32 I/O) 在 64-PLLU fullSim 中解除 attention FP32 累加阻塞后, layer 0 hidden state max_diff 是否从 5.34 降到 ~1e-2 量级。

## 结果

### RT-FULL-12b FP32 管线: VERIFIED

现象与 step 76 对比：

| 探针 | step 76 (pre-fix) | step 78 (post-fix) |
|------|-------------------|--------------------|
| `scratch@0x011e (FP32 累加器) nz` | 0/32 | **24/32** |
| `[attn] concat 8 heads → 512 nonzero` | 11/64 → ~88/512 | **312/512** |
| `v_dma compute@0x0916 nz` | 8/8 (RT-FULL-14 后) | 8/8 |

FP32 SUM 结果成功写回 L1, FlashAttention 内部 running max / sum_exp / acc 累加器正常工作。

### Layer 0 MISMATCH: 512/512, max_diff=5.3379 — 与 step 76 **完全相同**

```
[0] RTL=-0.009842 ref=-1.034180
[1] RTL=-0.039856 ref=-0.016785
[2] RTL=0.029190  ref=-0.577637
[3] RTL=0.007866  ref=-0.667480
[4] RTL=-0.020401 ref=0.124817
```

尽管 FP32 累加管线修复, hidden state 输出级数值差异未改善。

### 根因: 预存在早期 divergence 主导

pre-Q MAC 探针 (pc=247) 在 cycle 20707 捕获到:
```
R10: RTL=22194 ref=22151
L1[0] RTL=[0.283, -0.2551, -0.0748, 0.2208, 0.9463, 0.0532, -0.0213, 0.0933]
L1[0] ref=[0.2776, -0.2484, -0.0739, 0.2258, 0.9204, 0.057, -0.0197, 0.0956]
```

**此探针输出与 step 73-fullsim-findings.md 记录的数值逐位一致**, 说明该偏差自 step 73 以来持续存在, 与 RT-FULL-12b 无关。

L1[0] 在 pc=247 已有 ~1-3% 相对误差, 来自:
- Embedding 加载 (FP16 DMA)
- 第一次 LayerNorm/RMSNorm (FP16/FP32 混合精度)
- 或 LUT header range_inv 精度差异 (step 77 修复 header 12B 对齐, 但 Python sim 仍内部计算 inv_range)

经过 attention (head-local dot product + online softmax) + FFN (4× expansion + SiLU) 后, 输入 2-3% 偏差累积放大到 hidden state 5.34 绝对误差, 导致 RTL 输出几乎全部接近 0, 而 ref 有正常分布 (-1.0 到 +1.0)。

### 执行性能

| 指标 | 数值 |
|------|------|
| 总 cycles | 595,000 (与 step 76 相同) |
| barrier releases | 17 (结构一致) |
| 墙钟时间 | 14,090 秒 ≈ 3.9 小时 |
| 仿真速度 | 84.46 ns/s |

## 结论与下一步

**RT-FULL-12b 修复成功**:
- FP32 SCALE/ADD/REDUCE 在 attention score 路径工作正常
- Python sim 与 RTL 的 REDUCE FP32 writeback 语义一致 (16B lane0=scalar)
- cocotb PlluUnit 46/46 + Python sim 1795/0 通过

**仍有 P1 阻塞** (新归类):
- **RT-FULL-15 (新)**: 预存在早期 divergence 在 pc=247 处 L1[0] ~2% 偏差, 经 attention+FFN 累积到 hidden state max_diff=5.34。候选根因:
  1. Embedding DMA 精度 / 对齐
  2. 第一次 LayerNorm 的 FP32 vs FP16 内部运算
  3. LUT header 中 RTL 存 inv_range=FP32 vs Python sim 内部 `1/(x_max-x_min)` 浮点
  4. MAC dequant scale 读取时机 / 精度

优先级: **P1** (阻断 fullSim 数值对齐, 影响所有下游模型测试)

## 附: 跟踪问题更新

- **P2 → P1 升级 RT-FULL-15**: pc=247 L1[0] 2% 偏差, 此前仅记录为"调查 pc=234 L1[0] ~embed 级小残差"
- **R14 寄存器不一致** (RTL=32768 ref=491520): P3 观察, 可能为 LOOP_START ABI (SeqLoopStack 不写 regfile) 噪音, 与 hidden state 误差无关
