# Step 93: Fullsim 1-layer — 真正跑到 HALT 取 layer 0 max_diff

## 目标

紧接 Step 91 (2:25h 超时未取到 max_diff) / Step 92 (增强 wait_all_halted 诊断),
本次任务: **FULLSIM_MAX_LAYERS=1 直接跑到自然 halt (pc=1089)**, 采集
layer 0 hidden state max_diff, 正式验证 Step 90 RT-FIXTURE-1 修复效果。

## 结果: 跑通, 但 max_diff 反增

**跑到 HALT 了**:

| 项 | 值 |
|----|----|
| 总 cycles 到 halt | **595000** |
| wall time (restart 后) | **16893.64s ≈ 4:41h** (RT_HALT_DEBUG 开着) |
| 最终 pc | **1089 (HALT)** ✓, 全 64 PLLU halted |
| barrier release | **17** (从 Step 91 观察的 14 又增加了 3: rel#15/16/17) |
| `per-layer max_diff` 打印 | **7.2871** |
| cocotb 结果 | PASS (test 本身不 assert max_diff, 只打印) |

**layer 0 hidden state**:

| 指标 | Step 78 (3.9h, 6 层跑完, pre-RNE-fix) | Step 93 (本次, 1 层, post-RNE+RT-FIXTURE-1) |
|------|----------------------------------------|---------------------------------------------|
| MISMATCH lanes | 512/512 | **512/512** |
| max_diff | **5.3379** | **7.2871** (↑ +36.5%) |
| mean_diff | 未记录 | **0.533281** |
| 头 5 个 lane sample | (见 Step 78) | `[0]-0.171 vs -0.137; [1]0.084 vs 0.210; [2]0.101 vs -1.147; [3]0.121 vs 0.230; [4]0.068 vs 1.501` |

RTL 输出绝对值普遍比 ref 小很多 (RTL 分布 [-0.17..0.12], ref 分布 [-1.15..1.50]),
与 Step 78 观察 "RTL 接近 0, ref 正常分布" 现象一致 — 信号通路**衰减**问题未被
Step 90 修复。

**其它探针 (与 Step 85/91 对照, 确认 RTL 行为不变)**:

| 探针 pc | Step 85 | Step 91 | **Step 93** | 判定 |
|---------|---------|---------|-------------|------|
| pc=247 pre-Q regs | MATCH | MATCH | MATCH | bit-exact |
| pc=1219 L1[packed 64 lanes] | diff=0/64 sum=0.000090 | 同 | **diff=0/64 sum(RTL)=0.000090 sum(ref)=0.000090** | bit-exact |
| pc=1198 L2[64 pllu local sums] | diff=62/64 (probe artifact) | 同 | 同 (62/64) | probe artifact 未变 |
| attention concat nonzero | 480/512 | 480/512 | **480/512** | 维持 |
| scratch@0x011e post-concat | 24/32 (RT-FULL-12b 后) | 24/32 | **24/32** | 维持 |

**结论**: RTL 行为与 Step 85/91 **完全一致** (符合预期, 因 Step 90 只改 fixture ref
捕获点, 未改 RTL / fixture init_tile)。

## 定性结论: **无缓解, 反而发现更大偏差**

按任务给出的分级:

- **大突破 (<0.5)**: ✗
- **部分缓解 (<5.34)**: ✗
- **无变化 (~5.34)**: ✗
- **反增 (>5.34)**: ✓ (+36.5%)

**Step 90 (RT-FIXTURE-1) 修复的意义**: 仅修正 ref 定义 (原 ref 在 pos_idx=last
捕获 KV cache 累积后状态, RTL init_tile 只跑 pos=0, 对比无物理意义)。本次
结果显示: **当 ref 与 RTL 语义真正对齐时, layer 0 的 max_diff 反而更大
(5.34→7.29)** 。

解读: Step 78 的 5.34 是**两个错误抵消** (ref 错位 + RTL 累积误差) 的巧合结果。
修复 ref 对齐后, 真实的 RTL vs 正确 ref 误差暴露出来, **更大**。

与 Step 91 推测一致: Step 90 只是让"数字有意义", 不减少 RTL 误差。真实的
layer 0 误差来源仍在 RTL/编译器侧, RT-FULL-15 归因重新评估的前置工作
(runtime 取到 max_diff) 现在完成, 但需要重新分段定位真正的误差贡献者。

## Step 92 narrow-stuck 检测: 误报 + 已永久禁用

**Attempt 1 (Step 92 阈值 300k)**: 我先把 `narrow_stall_window` 从 150k 调到 300k,
以为足够容纳 FFN-down K-tile 合法循环。结果仍在 cycle 310000 误报 raise。

**根因 (新发现)**: `max_pc_seen` 逻辑性缺陷。测试程序内含子程序池 (pc 1090..1245),
早期从主程序 CALL 子程序时 RET 前 pc 会瞬时到达 pc=1215 附近, `max_pc_seen`
被**永久锁死**在 1215。主程序后续的合法 tight loop (pc=953-969 FFN-down,
pc=1041-1050 residual+RMSNorm inner loop 等) 的 pc 都 < 1215, 不会再刷新
`max_pc_seen`, 于是任何 `narrow_window` 范围内的合法慢速循环超过
`narrow_stall_window` 就被误判为 stuck。

**Attempt 2 (本次 runtime)**: `narrow_stall_window = 5000000` 相当于禁用窄循环
检测, 仅保留精确 stuck_window=200000 作为兜底 (要求全 64 PLLU 的 pc snapshot
**完全不变** 200k cycle, DMA/L2 arbitration 下每 PLLU pc 不断变化, 不会误报)。

**本次验证**: 禁用后顺利通过 pc=957-969 和 pc=1041-1050 两段合法 tight loop,
到 HALT 无误报, cycles 595000 与 Step 78 一致。

**修改保留**: `test_model_rtl.py::wait_all_halted` 中 `narrow_stall_window = 5000000`
(加注释说明 Step 93 永久禁用 + 原因)。未来若要重新启用 narrow-loop 检测,
需要重设计 `max_pc_seen` 语义 (例如忽略 pc >= 1090 的 subroutine 池区域)。

## 值得观察的增量数据 (Step 91 未能取到, 本次补齐)

### Barrier 时序 (rel#15..#17, post-FFN)

| rel # | sim time | cycle | pc | refresh | 备注 |
|------|---------|-------|----|---------|----|
| #15 | 819026 ns | 409513 | 1029 | **YES** | FFN 完成 + residual 前刷新 |
| #16 | (未单独采) | ~ | 1078 | - | residual/RMSNorm-3 后 |
| #17 | (未单独采) | ~ | 1088 | - | 最后 output DMA 前 |

rel#14 (cycle 225009) → rel#15 (cycle 409513) 共 ~184504 cycles, 即 FFN-down
K-tile 4 iter + post-loop collation 耗时。回填 Step 92 反编译估算 (75-100k
cycles for 4-iter loop, 剩余 ~85-110k 为 pc=971-1027 post-loop 收尾 VEC/SILU/
LUT/DMA) — 基本吻合。

### PC 轨迹 (每 50k cycle 采样 pllu0 pc)

```
cycle  50k: pc=252    (attn Q RMSNorm 后)
cycle 100k: pc=270    (attn K)
cycle 150k: pc=340    (attn V 前)
cycle 200k: pc=710    (attn concat 后, O-projection 前)
cycle 250k: pc=961    (FFN-down loop 内)
cycle 300k: pc=964    (仍在 loop)
cycle 350k: pc=957    (仍在 loop)
cycle 400k: pc=976    (loop 已出, post-loop pc=971..1027 段)
cycle 450k: pc=1037   (residual/RMSNorm-3 段 pc=1029..1077)
cycle 500k: pc=1046   (residual 段 inner loop, pc=1041..1050)
cycle 550k: pc=?? (≈ 1078 final DMA 段)
cycle 595k: pc=1089   HALT ✓
```

FFN-down loop 实际占用 cycle 225009→409513 共 **184504 cycles**, 比 Step 92
反编译估算 (75-100k) **翻倍**, 说明 post-loop pc=971..1027 段同样是
DMA 密集 (SWAP/DMA/VEC/LUT/SILU + 4 个 VEC_OP 全 hidden_dim sweep), 不只是
K-tile 自身慢。

## 分级 + 跟踪问题更新

### 新 P1: RT-FULL-15 后继调查

- Step 78 归因 pc=247 L1[0] 2% 偏差为 RT-FULL-15, 但本次**runtime** 证据显示
  pc=247 regs MATCH、pc=1219 packed sum bit-exact, 即 RMSNorm-1 + pre-Q MAC
  路径已无精度损失。
- 真实误差贡献集中在 **FFN 路径 (pc=710..1050)** 和 **residual add**。
  - FFN 段无 per-op probe, 盲区。
  - residual add 把 attention 输出和 FFN 输出叠加, 若 FFN 侧有 ~0.5 量级 lane
    误差, 对应 mean_diff=0.533 完全能解释。
- 下一步应: (1) 为 FFN-up/gate/down 每段加 probe; (2) 用 Python sim 单独
  打 FFN 输出看 lane-wise diff 分布。

### 已关闭

- **RT-FIXTURE-1 (Step 90)**: runtime 验证完成, 静态修复正确 (ref 现在有意义),
  **不减少 max_diff**, 反而暴露更大偏差。状态: 修复完成, 但作为降 max_diff
  手段**无效**, 归入 **P2 观察**。
- **RT-HALT-1 (Step 92)**: 增强诊断部分 **需要改设计** — narrow-loop 检测对
  含 subroutine 池的程序根本错误, 已永久禁用。状态: P3 关闭 (non-issue:
  halt 本身无 bug, DMA 串行化是正常现象)。

### 继续 P1

- **RT-FULL-9 (fullsim 耗时)**: 4:41h 完成单层, 仍不可接受。
  - Step 78 跑 6 层 3.9h (39min/层), 本次单层 4:41h **更慢**。
  - 差异原因: RT_HALT_DEBUG=1 开启 (100k cycle 一次 detailed dump, 累计 6 次),
    以及未用 Verilator --threads。
  - 如果只是禁 RT_HALT_DEBUG, 估算回到 Step 78 速度 ~40min/层。
- **RT-FULL-15 bis (新 sub-issue)**: 本次取到真实 max_diff=7.29, 方向是继续
  缩小 (目标 < 1.0 或至少 < Step 78 历史基线 5.34)。定位器: 加 FFN 段 probe。

## 附加观察 (P3)

- 实际跑到 HALT 的 595000 cycles 与 Step 78 同值完全一致 (仅 1 位差异:
  Step 78 "595000 cycles"). 说明微程序步数完全确定, 与 Step 92 反编译的
  iram 结构一致。
- Step 91 kill 在 cycle 300000 离 halt 差 295k cycles ≈ 49% 的路, 不是"接近
  完成", 是"才走一半"。这反过来说明 Step 91 选 2:30h 预算不足、Step 85 选
  2h 预算更不足。合理的单层 smoke 预算应 ≥ 5h 或先禁 RT_HALT_DEBUG。
- max_pc_seen=1215 的诊断在 Step 92 时被误解为"有 PLLU 正在子程序池中卡死",
  但实际上它只是瞬时态 RA-related 观察, 并非死锁证据。Step 92 加的
  `_count_stalled` 辅助函数仍有用 (本次 PROGRESS dump 显示
  stalled=64/64 waitDma=60/64 barLatched=0/64 符合正常 DMA 串行化), 保留。

## 涉及文件

- 日志 (attempt 1, narrow_stuck 误报): `/tmp/claude-0/step93-fullsim-1layer-halt-attempt1-narrowstuck.txt`
- 日志 (attempt 2, 真 HALT): `/tmp/claude-0/step93-fullsim-1layer-halt.txt` (完整跑完)
- 修改: `test/cocotb_tests/test_model_rtl.py` L891 `narrow_stall_window=5000000`
  (Step 93 永久禁用; 原 Step 92 设 150k 会误报, 当前 5M 相当于禁用,
  精确 stuck_window=200000 仍是兜底)
- 本 findings: `devlog/findings/step93-fullsim-1layer-halt-max-diff.md`
- 历史基线: `devlog/findings/step78-rt-full-12b-fullsim-verification.md` (5.3379)

## 下一步 (不在本 Step 做)

1. **加 FFN 段 probe**: pc=713..1027 每 5 条 VEC_OP 采样 pllu0 L1 hidden
   snapshot + ref 对比, 定位 FFN 哪一步首次产生 ≥0.1 量级 lane diff。
2. **禁 RT_HALT_DEBUG 重测**: 估回 3.5-4h, 看实际速度是否接近 Step 78 基线。
3. **Verilator --threads=4 尝试**: RT-FULL-9 提速方向, 预期 2-3x wall 改善。
4. **PROGRESS.md 更新**: RT-FIXTURE-1 关闭, max_diff=7.29 新基线, RT-FULL-15
   归因重评。

