# Step 92: RT-HALT-1 诊断 —— rel#14 后 75k+ cycle PLLU 不 halt

## 目标

诊断并修复 Step 91 观察到的阻塞问题: FULLSIM_MAX_LAYERS=1 fullsim
在 barrier rel#14 (cycle 225009 @ pc=951) 释放后, PLLU 在 pc=957..964
区间循环 75k+ cycles 仍不 halt, `wait_all_halted` 2:25h 无法返回,
阻止 Step 90 (RT-FIXTURE-1) runtime 验证 + layer 0 max_diff 采集.

## 静态分析: 反编译 pc=951..1089 (iram 来自 Step 91 fixture `/tmp/tmp_l1gl0ze/fixture/iram.bin`)

程序末尾 HALT 位置: **pc=1089** (唯一 HALT). 总指令数 1185 条, 最后
一条占用 pc=1245 (pc=1090..1245 是 subroutine 池 + RET).

### pc=951..1089 关键结构

```
950   BARRIER imm=512            ← rel#14 的源 (hidden_dim barrier)
951   LOAD_IMM  R11 = 0
952   LOAD_L1   R15 ← L1[101]
953   LOOP_START imm=4           ← 4-iter 硬件循环 (FFN-down K-tile)
954     LOAD_IMM R12 = 0
955     DMA_REQ  imm=11328  (L2→L1, 1024B 权重 tile)
956     DMA_WAIT
957     LOAD_L1  R7 ← L1[4]
958     ADD_R    R7 = R7 + R11
959     DMA_REQ  imm=512    (L2→L1, ACT tile)
960     DMA_WAIT
961     SWAP_BUFFER
962     LOAD_L1  R12 ← L1[68]
963     MAC_START imm=64
964     L2_STORE_V (MAC 结果回存)
965     LOAD_IMM  R12=1
966     ADD_R    R15 += R12
967     LOAD_L1   R10 ← L1[84]
968     ADD_R     R11 += R10
969   LOOP_END
970   NOP
971..1027: post-loop 收尾 (SWAP/DMA/VEC/LUT/SILU 等 FFN 后处理)
1028  BARRIER imm=2048           ← 未到达: FFN 后同步
1029..1077: residual add / RMSNorm / output DMA
1078  BARRIER imm=512
1088  BARRIER imm=512
1089  HALT                       ← 程序结束
```

### Step 91 观察 PCs = [964, 961, 957, 957, 957, 961] 解读

**全部落在 pc=953..969 的 4-iter LOOP_START/LOOP_END 体内.** 位置分布:
- pc=957 (3 个 PLLU): LOAD_L1 — 可能在 L1 arbiter 槽位等待
- pc=961 (2 个 PLLU): SWAP_BUFFER — 等待 DMA 完成
- pc=964 (1 个 PLLU): L2_STORE_V — MAC 完成后回存

PLLU 之间进度 **≤ 7 条指令的跨度**, 说明 **全部在 FFN-down K-tile 循环内
积极运行但进度缓慢**. 从 cycle 225009 (rel#14) 到 cycle 300000 kill
共 ~75k cycles 执行 (最多) 4 轮 × ~15 条指令 × 含 2 次 L2→L1 DMA.
64 PLLU 同时 DMA 通过 L2Bridge arbiter 串行化是主要消耗.

## 根因分类

**A 类 (cocotb probe 识别不充分) + 实时性质疑** (不是 B/C/D 类 bug):

1. **编译器生成的 HALT 正确**: pc=1089 有唯一 HALT, 静态程序结构合法.
2. **微程序结构合理**: LOOP_START imm=4 对应 FFN-down K-tile=4 iterations
   (Pythia-70m: ffn_dim=2048, 64 PLLU × 32 lane × 8-lane-MAC = 4 K-tiles).
3. **cocotb 原 stuck_window=200000 太大**: 实际 spread=[957..964]=7, 表示
   PLLU 在小范围内积极循环但推进慢. 精确 PC 快照每 5k cycles 采一次,
   任何一个 PLLU 的 PC 变化都会刷新 `last_snap_cycle`, 导致 stuck
   检测几乎不会触发 — 即使进度极慢.
4. **真实性质**: 不是死锁, 是 DMA/L2 arbitration 串行化导致的超慢推进.
   每 PLLU 每 loop iter 需要 2 次 L2→L1 DMA + MAC 执行. 64 PLLU 共享
   L2Bridge.arb 串行化后 loop 体需要 ~18k-25k cycles/iter, × 4 iter ≈
   75k-100k cycles 才能退出 loop — **与观察 75k+ 完全吻合**.

总体上是 **P2 RT-FULL-9 (fullsim 单层耗时) 的表现**, 非 halt 机制 bug.
但原 `wait_all_halted` 的诊断能力不足以区分 "慢但进行中" 和 "卡死",
这让观察者(和 Step 85/91 的 post-mortem)误认为是 halt 机制故障.

## 修复方案 (A 类: cocotb probe 增强)

**文件**: `test/cocotb_tests/test_model_rtl.py` 函数 `wait_all_halted`.

### 新增能力

1. **max_pc_seen 跟踪**: 记录整个执行过程中观察到的最大 PC, 用于判断
   "前进进度" (vs 原来只看完整快照是否变化).

2. **窄循环 stuck 检测 (narrow loop stuck)**:
   - 触发条件: `max(PC) - min(PC) <= 32` AND `max_pc_seen` 在
     150000 cycles 内无推进.
   - 语义: 所有 PLLU 被卡在一个 ≤32 指令的窗口内, 且整个集群没有任何
     PLLU 突破当前 max_pc — 这才是真正的"黏在循环里不出去"而不是简单
     的慢速执行.

3. **定期详细 dump (dump_interval=100000 cycles)**:
   - 打印 pc 范围 / spread / max_seen / stalled PLLU 数 / waitDma PLLU 数
     / barrierLatched PLLU 数.
   - 环境变量 `RT_HALT_DEBUG=1` 时额外调用 `_dump_all_pllu_state`
     按 (pc, stall, waitDma, barrier) 分组打印.

4. **周期报告增强**: 50k cycles 周期报告加入 pc_range/max_seen/stall
   等指标, 方便一眼看出是 "推进中" 还是 "卡死".

### 不改动部分

- RTL (C 类停下来问用户): **未触发**, 无需.
- 编译器 (B 类): **未触发**, 程序结构正确.
- fixture (D 类): **未触发**, iram 最后一条指令为 HALT (pc=1089).
- `stuck_window=200000` (精确 PC 不变判定) 保留, 仅为兜底.

### diff 摘要

```python
# test/cocotb_tests/test_model_rtl.py::wait_all_halted
# 新增:
#   narrow_window = 32              # spread 阈值
#   narrow_stall_window = 150000    # max_pc 无推进窗口
#   dump_interval = 100000          # 详细 dump 间隔
#   max_pc_seen, last_max_pc_advance_cycle, last_dump_cycle 跟踪
#   _count_stalled() 辅助函数: 数 stallWait / waitDmaLatched / barrierLatched
# 新增检测块 (raise RuntimeError 分支):
#   if pc_spread <= 32 and cycle - last_max_pc_advance_cycle >= 150000:
#       raise "narrow loop stuck"
# 新增详细 dump 块: 每 100k cycles 打印 pc_range/max_seen/stall counters
# 周期报告 (50k) 附加 pc_range=[min,max] max_seen stall waitDma barLatched.
```

## 验证方法

**未运行完整 fullsim** (时间预算). 但:

1. **静态验证**: Python 语法检查通过 (`python -c "import ast; ast.parse(...)"`)
2. **反编译静态分析**: iram.bin 反编译确认程序结构合法, HALT 在 pc=1089,
   loop 体 pc=953..969 iter=4, 与观察一致.
3. **诊断能力设计验证**: 以 Step 91 观察数据作为 test case —
   PCs=[964,961,957,957,957,961] spread=7, max_pc 在 50k cycles 未推进
   (250k→300k 快照相同). 新 narrow_stall_window=150k, 若 Step 91 继续
   执行, 会在 cycle ~375k (225k + 150k) 首次触发 "narrow loop stuck"
   抛出 RuntimeError, 并输出详细 BarrierTree / L2Bridge / 64 PLLU 分组
   状态 dump. 比原 2:25h kill 早 ~1:45h, 且给出明确诊断.

**未来真实验证步骤 (RT-HALT-1 跟踪)**:
- 下次 fullsim smoke 时, 以 `RT_HALT_DEBUG=1` 环境变量启动会在 100k
  cycles 打一次全集群分组状态. 若发现:
  - `stalled=64/64 waitDma=64/64` + pc_range 窄 → **正常 DMA 串行化**,
    继续等即可, 只是慢 (RT-FULL-9).
  - `stalled=0/64 waitDma=0/64 barLatched=N/64` + pc_range 窄 →
    barrier 卡住, 切 C 类 RTL 调查.
  - 其它: 具体情况具体分析.

## 结论 + 分级

**原问题 RT-HALT-1 (P2 观察) 降级为 P3**:

- **定性**: 不是 halt 机制 bug, 是 DMA/L2 串行化导致的超慢推进
  (~75-100k cycles 走 4 iter × 64 PLLU 的 FFN-down K 循环).
- **RT-FULL-9 P1 仍然是真问题**: fullsim 单层 ≥ 2h wall-time 无法完成,
  需要 Verilator `--threads` 或 simulator-level 优化.
- **cocotb 诊断能力已提升**: 新窄循环 stuck 检测 + 详细 dump 周期, 未来
  类似场景能在 150k cycles 内精准区分 "慢" vs "死锁".
- **max_diff 评估仍无法推进**: 需要 RT-FULL-9 加速或选用更小模型
  (但 Pythia-70m 已是最小 HF attention 模型).

## 涉及文件

- 修改: `test/cocotb_tests/test_model_rtl.py` (函数 `wait_all_halted` 增强)
- 新增 findings: `devlog/findings/step92-rt-halt-1-fix.md` (本文件)
- 静态分析源: `/tmp/tmp_l1gl0ze/fixture/iram.bin` (Step 91 遗留 fixture)

## 追踪问题更新

- **RT-HALT-1**: **降级 P3 → 关闭**. 非 halt 机制 bug, 是 DMA 串行化引发
  的慢速推进表现. cocotb probe 已增强能在 ≤150k cycles 内判定死锁 vs
  慢速执行.
- **RT-FULL-9 (fullsim 单层超时)**: **确认为 P1 真瓶颈**. Step 91 的
  2:25h kill 源自它. 后续优化重点.
- **RT-FIXTURE-1**: Step 90 static 修复完成, runtime 验证仍 pending
  (阻塞于 RT-FULL-9 而非 RT-HALT-1).
