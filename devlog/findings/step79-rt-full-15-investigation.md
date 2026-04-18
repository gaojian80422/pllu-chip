# Step 79: RT-FULL-15 Phase 1 根因调查 — 首次发散点 + 常数比例

## 目标

定位 fullSim layer 0 hidden state max_diff=5.34 的早期来源。PROGRESS.md 列候选: embedding DMA / LayerNorm / LUT inv_range / MAC dequant。

## 方法

复用 step 78 fullsim 的 `_multi_pc_trace_probe` 数据 (`/tmp/fullsim_l0.log`) 与 `/tmp/q_mac_ref.npz` Python sim 参考。

## 关键发现

### 1. L1[0] 首次发散: pc=225

| pc | L1[0] 匹配 | reg_diff |
|----|-----------|----------|
| 10 | **MATCH** | [13, 14] (LOOP ABI 已知噪声) |
| 13 | **MATCH** | [14] |
| 225 | **DIFF** | [7, 10, 11, 14] |
| 227-247 | DIFF | 类似 |

pc=10/13 是 embedding DMA 后 + 第一 BARRIER 后。pc=225 是 RMSNorm 已完成 × rsqrt scale (pc=223 `VEC_OP dst=R5 src1=R6 src2=R4 imm=0xe` SCALE)。

### 2. RTL / ref 比值恒定 ≈ 1.0261

pc=225 数据:
```
RTL:  [0.2124, -0.2374, -0.0381, -0.1841, 1.0879, -0.1490, -0.0564, -0.0950]
ref:  [0.2069, -0.2313, -0.0372, -0.1793, 1.0596, -0.1453, -0.0550, -0.0926]
ratios: [1.0266, 1.0264, 1.0242, 1.0268, 1.0267, 1.0255, 1.0255, 1.0259]
mean=1.026, stddev<0.002
```

8 个 lane 几乎相同的比例 → RTL 某个 **标量** 值与 ref 相差 ~2.6%。

### 3. 推导: RTL rsqrt 标量 ≈ 1.026 × ref rsqrt 标量

L1[0] = x * rsqrt_scalar (pc=223 SCALE 广播)。既然 x 一致，rsqrt_scalar 差 2.6%。

反推: var_RTL ≈ 0.95 × var_ref (因为 rsqrt(0.95v) = 1.026/sqrt(v))。

### 4. LUT 算法差异排查: 非根因

RTL LUT 在 CYC1 做 `fp32_to_fp16(mapped*255)` 截断, Python sim 全程 FP32。手工模拟两种路径对比 rsqrt [1,4] 输入:

```
worst ratio diff: 0.000966 (<0.1%)
```

**LUT 精度差异不足以解释 2.67% 偏差**。

### 5. 其他已排除

- CMP_R 语义: RTL 和 sim 均为 signed LT (pc=42/46/50/... prescale 分支选择)
- regfile 存储: RTL=SInt16, Python sim=signed int16 截断, 一致
- LUT 头 inv_range: 编译器用 `np.float32(1.0/(xmax-xmin))`, Python sim 内部计算同式, FP32 bit-exact
- LOOP_START 迭代次数: Python sim 和 RTL 均为 N 次 (imm=N), 一致 (对全局 reduce 可能都少 1 次, 但相同, 比例抵消)

## 未排除 (需要新增探针重跑 fullsim)

1. **RMSNorm global reduce sum(x²) 精度**: RTL 64-PLLU barrier + L2 聚合, Python sim 无时序, 可能有 DMA/slot 抢占导致 partial write 丢失 (参考 step 74 RT-FULL-13 同类 bug)
2. **RMSNorm prescale case 分支选择**: pc=41-72 分支依赖 `global max(abs(x))`, 此值本身由前一个 L2 reduce 产生, 若受精度影响分支决策, 后续路径发散
3. **FP16 exp 归一化位运算** (pc=160-181 / pc=185-211): `AND_R/SHR_R/OR_R/ADD_R/SUB_R` 操作 FP16 bit pattern, 理论上精确, 但如果某条指令 RTL 有细微 bug 则整个 rsqrt 输出漂移

## 建议下一步

### 立即 (不重跑 fullsim)
- **审查 ReduceSumFP32 路径在 slot 抢占下的行为**: 参考 step 74 VecFp32 修复, 排查 ReduceUnit/PlluUnit `reduceWrActive` 是否在 DMA 抢 slot 6 时丢写。但注意本场景 REDUCE 走 regfile writeback 不是 L1 writeback, 风险较低。
- **审查 L2_STORE_V / L2_LOAD_V 在 global_scalar_reduce 循环内的并发**: 64 PLLU 同步 barrier 前后, 每 PLLU 推自己的 scalar 到 L2[pllu_id*16], 有无 mask/覆盖冲突?

### 下次 fullsim 前
增加 trace pc 列表: **100, 130, 140, 144 (L2 sum 完成), 150 (LUT 加载), 182 (LUT 输出后 exp 调整), 211 (alt path 同 step)**. 预期定位 L1[0x880] (scratch 存标量) 首次发散到 pc=144 前或后。

### 若仍无法定位
考虑加入 Python sim 的 per-cycle DMA 时序近似模型 (slot 抢占模拟), 或写 RTL 单 PLLU RMSNorm mini-testbench 对比 Python sim 输出。

## 修改到 PROGRESS.md

RT-FULL-15 候选列表更新为:
- (a) RMSNorm global reduce L2 聚合 slot 抢占 (step 74 类)
- (b) RMSNorm prescale 分支决策依赖的 global max 精度
- (c) FP16 exp 归一化指令 RTL 行为 (已排除 LUT 本体)
