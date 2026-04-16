# Step 63 Findings: 64-PLLU L2 Bridge 仲裁器级联死锁根因

## 目标

收口 RT-FULL-7: 64-PLLU fullSim layer 0 deadlock (PLLU 0 单独推进到 PC=1090,
其余 63 个卡在 PC=1089)。

## 现象 (收集证据阶段)

在 `test_model_rtl.wait_all_halted` 中加 stuck detection, 30K cycles PC 快照
未变即 dump 全 64 PLLU 状态 + BarrierTree 内部寄存器 + L2Bridge/L2Sram 信号。

第一次 dump (简化版, 仅 barrier/stall):

```
GROUP 63 PLLUs=(1..63): pc=1089 stallWait=5 barLatched=0 l2Req=1 barReq=0
GROUP  1 PLLUs=(0):      pc=1090 stallWait=4 barLatched=1 l2Req=0 barReq=1
BarrierTree arrivedReg=0x1 released=0 active=1 timeoutCnt=30918
```

与 step62 的假设完全相反: **不是 barrier 自身有问题**, 而是 63 个 PLLU 根本
没进入 barrier — 它们卡在 `stallWait=5 (L2操作)` 等待 L2 store 完成。
只有 PLLU 0 通过了 L2 store 顺利到达 BARRIER。

第二次 dump (补 l2WrReg/l2WrDataLatched/l2Addr + L2Bridge arb 状态):

```
GROUP 63: pc=1089 stallWait=5 l2Req=1 l2Wr=1 l2WrDataLatched=1 l2WrReadPending=0
          l2Addrs=['0x10','0x20','0x30','0x40']  (= PLLU_id * 16)
GROUP  1 (PLLU 0): pc=1090 stallWait=4 barLatched=1 barReq=1
L2Bridge.arb selId=1 winId=0 rrPtr=1 anyReq=1 done=1
L2Sram       plluReq=1 plluGrant=1 plluAddr=16 dmaReq=0 dmaGrant=0
release_log  [cycle=13 imm=0x1d01 pllu0_pc=6 arrivedReg=0xFFF..FFFF]
```

**关键证据**:

- `l2WrDataLatched=1`: 63 个 PLLU 都已经从 L1 读到 store 数据, 在驱动 `io.l2.req`。
- `L2Sram.plluGrant=1 plluAddr=16`: L2Sram **每个周期都在给 PLLU 1 地址 0x10 授权写入**,
  数据正在被实际写到 L2。
- `L2Bridge.arb.winId=0`: 但 `winId` 仍然锁在 PLLU 0 (首次获胜者), 从未更新。
- `rrPtr=1` 只推进了一次 (首次 doneRise 后)。
- `anyReq=1, done=1` 背对背恒为高。

## 根因

### PlluL2Bridge 用 RoundRobinArbiter 的 `winId` 路由 grant, 但 `winId` 在
### level-based done 下永远无法更新

`rtl/src/main/scala/pllu/soc/RoundRobinArbiter.scala`:

```scala
val winId = Reg(UInt(arbBits bits)) init(0)
when(anyReq && !io.done) {
  winId := selId
}
...
val donePrev = RegNext(io.done) init(False)
val doneRise = io.done && !donePrev
when(doneRise) {
  rrPtr := (winId + 1) ...
}
```

该仲裁器**隐式假设 `io.done` 是单周期脉冲** — `winId` 只在 `!done` 时锁存, `rrPtr`
只在 `done` 的上升沿前进。

`DmaRequestArbiter` 对这个仲裁器的使用满足假设: `io.outDone` 是 DmaController
发出的 1-cycle 脉冲, 背对背请求之间 done 会自然回落。

但 `PlluL2Bridge` 的使用**不满足假设**:

```scala
arb.io.done := isWriteGrant || readGrantPending
isWriteGrant := io.l2Grant && isWriteReq
```

`io.l2Grant` 来自 `L2Sram.io_plluGrant` — 这是一个**组合 level** 信号
(`plluHit && !dmaHit && !forceRvGrant`)。只要 `plluReq` 常高且 bank 空闲,
grant 就每个周期都为高。

在 63 个 PLLU 同时 store 的背对背场景下:
1. 第一个周期 PLLU 0 有 req, selId=0, winId 锁存为 0, L2 grant, `done=1`。
2. 下一周期 rrPtr 前进 (doneRise=1). PLLU 0 req 落, 其他 63 个仍有 req. selId=1 (新选中者). `done` 仍然为 1 (L2 继续 grant 新的 req)。
3. `winId := selId when !done` 因 `done=1` 永远不触发, `winId` 卡在 0。
4. `doneRise = done && !donePrev` 因 `donePrev` 追平 `done`, 只触发一次, `rrPtr` 卡在 1。
5. `plluGrant[i] := isWriteGrant && (winId === i)` → 每个周期都 route 给 `winId=0`, 但 PLLU 0 早已没有 req。
6. 63 个 PLLU 的数据**实际被写入 L2** (因为 L2 端口用的是组合 `selId` 取多路),
   但**它们的 `io.l2.done` 路由永远回到 PLLU 0**, 63 个 PLLU 永远等不到 done 信号,
   `l2ReqReg` 无法清除, 卡死在 `stallWait=5`。

这是一个**仲裁器与下游 grant 语义失配**的经典坑: 写入路径用 `selId` (组合,
正确地指向当前请求者), grant 反向路由用 `winId` (锁存, 停留在 stale 值),
二者发散导致**数据写对了但发送方收不到完成通知**。

而 step62 看到的"PLLU 0 单独推进"现象只是结果的表层描述 — 根因不在 barrier,
是 L2 arbiter 的 grant 路由。

## 修复

重写 `rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala`, **不再使用
`RoundRobinArbiter`** (它被 DmaRequestArbiter 的脉冲式 done 使用所强绑定)。
在 Bridge 内部实现专门处理 level-based grant 的 round-robin:

```scala
val rrPtr = Reg(UInt(arbBits bits)) init(0)

// 组合: 从 rrPtr 开始找第一个 req=1 (last-writer-wins)
val selId = UInt(arbBits bits)
selId := 0
for (i <- (numPllus - 1) to 0 by -1) {
  val idx = ((rrPtr +^ i) % numPllus)
  when(io.plluReq(idx)) { selId := idx }
}

// 写: 同周期, 用组合 selId 路由 grant
val isWriteReq   = io.plluWr(selId)
val isWriteGrant = io.l2Grant && isWriteReq

// 读: 下一周期返回数据, 锁存 selId (不是 winId)
val readGrantPending = Reg(Bool()) init(False)
val readWinIdReg     = Reg(UInt(arbBits bits)) init(0)
when(io.l2Grant && !isWriteReq) {
  readGrantPending := True
  readWinIdReg     := selId       // 关键: 锁存当前选中的 PLLU, 不是 winId
} otherwise {
  readGrantPending := False
}

for (i <- 0 until numPllus) {
  io.plluGrant(i) := (isWriteGrant      && selId         === i) ||
                     (readGrantPending  && readWinIdReg  === i)
}

// rrPtr 推进: 每次 l2Grant 发生都前进到 selId+1, 支持背对背写
when(io.l2Grant) {
  val next = selId + 1
  rrPtr := Mux(next >= numPllus, 0, next.resize(arbBits))
}
```

要点:

- 去掉对 `arb.io.winId` 的依赖 (它已被证明在 level-based done 下不可靠)。
- 写路径 grant 用组合 `selId`, 与数据路径一致, 保证数据与 done 同周期同向。
- 读路径用 `selId` 锁存 (不是 `winId`), 保证返回数据路由给真正的请求者。
- `rrPtr` 每次 `io.l2Grant` 发生都前进, 支持连续 64 个背对背写。

不改 `RoundRobinArbiter`/`DmaRequestArbiter`, 保留现有脉冲式 done 调用者的行为。

## 验证

重新 `sbt runMain pllu.GenerateVerilog` + `rm -rf sim_build_fullsim` 强制
重新 Verilator 编译后, 在 64-PLLU fullSim 跑 `test_pythia_70m_single_token`:

| 阶段 | 修复前 (step 62) | 修复后 |
|------|-----------------|--------|
| 30K cycles | stuck (bar_req=2 bar_rel=1) | 推进中 (bar_rel=3+) |
| 50K cycles | — | PC~252, bar_rel=5 |
| 100K cycles | — | PC~270, bar_rel=6 |
| 150K cycles | — | PC~338, bar_rel=7 |

Barriers 持续正常推进 (每个 release 都成功收齐 64 个 arrive), 无再现 P0 deadlock。
**RT-FULL-7 根因闭环**。

仿真速度约 ~40 cycles/sec (64-PLLU + 4-ch DMA + 8MB L2 多线程), 跑完 6 层
layer 估计 30+ min 因此没在本次会话跑到尾部 — 留给下次会话做 hidden state
数值验证 (RT-FULL-2)。

## Step 63 附加工作: 仿真速度优化实验 (RT-FULL-9)

为加速完整 6 层回归迭代, 对 cocotb + Verilator 路径做了优化实验:

### 已应用

1. **`wait_all_halted` 用 `ClockCycles` 批量推进**: 原先 `for _ in range(1000): await RisingEdge(clk)` 每周期回到 Python, 改为 `await ClockCycles(clk, 5000)` 一次性推进 5000 周期。
2. **`BarrierRefreshService` 改为事件驱动**: 原来每个周期 `tick_once()` 读 2 个信号. 改为 `_req_watcher` / `_rel_watcher` 两个后台协程, 仅在 `RisingEdge(barrierReq)` / `RisingEdge(released)` 时被唤醒, 大幅减少 Python 主循环开销。
3. **Makefile `OPT_FAST=-O2`**: Verilator 默认 g++ 用 `-Os` (优化 binary 大小, 实际上运行速度慢), 覆盖为 `-O2` 启用激进内联。`BUILD_ARGS += OPT_FAST=-O2 OPT_SLOW=-O0`。

### 未见效 / 反而更慢

- **`--threads 4/8`**: 64-PLLU + mesh + 4-DMA + L2 bank 高耦合度导致线程同步开销 > 并行收益, `--threads 8` 比单线程慢 ~40%。
- **Verilator `-O3`**: 与 `-O2` 无明显运行时差别 (可能因瓶颈是 `--public-flat-rw` 造成的 signal 不可优化)。

### 实测速度对比 (Pythia-70m layer 0, 50K-100K 区段)

| 配置 | cycles/sec | 备注 |
|------|-----------|------|
| baseline (step 62 fix 前) | 40 | per-cycle tick + Verilator -Os -threads 4 |
| Python 事件驱动 (binary 未重编译) | ~55 | ClockCycles + watcher, 原 -Os binary |
| `--threads 8 -O3 -O2(g++)` 重编译 | ~25 | 线程同步反而拖累 |
| 单线程 -O2 -O2(g++) 重编译 | ~55 | 与 Python 事件驱动基本持平 |

**结论**: 事件驱动 Python 改造带来 ~1.3x 加速, Verilator C++ 级优化对当前瓶颈贡献为零。6 层完整 token 在 55 cps 下约 10-20h, 对快速迭代仍过慢。

### 下一步 (不在本次会话范围)

- L2Sram 改用单个 `Mem(128 bits)` 替代 bank-wise symbol (32 banks × 16 symbols = 512 mem arrays), 可能显著降低 Verilator 模型复杂度
- 把 `test_pythia_70m_single_token` 的数值验证拆成 per-layer checkpoint: 跑完 layer 0 就读 hidden state 对比 Python sim layer 0 输出, 不等 6 层跑完再比较
- 探索 `verilator --public` (不带 `-flat-rw`) 是否能减少 signal 暴露, 但需验证 cocotb XMR 仍可用
- 评估 Verilator 3.0 preview 的 `--partition` / `--time` 等新 profile 工具找真实热点

### 副作用: SpinalHDL 命名稳定性坑

`PlluL2Bridge` 去掉 `RoundRobinArbiter` 后, SpinalHDL 的全局命名计数器位移, 导致 `PluluUnit` 内 `L1Sram` 实例从 `l1Sram_4` 变为 `l1Sram` (无后缀)。`test_pllu_cluster_model.py` 原来硬编码 `l1Sram_4_io_macGrant` 等扁平信号名, 需要全局替换为 `l1Sram_io_*`。修复后 tiny-4 RTL 回归通过。

**方法论**: cocotb 测试访问 SpinalHDL 内部信号时应优先用模块路径 (`pllu.l1Sram.io_macGrant`) 而不是扁平化拼名 (`pllu.l1Sram_4_io_macGrant`), 以避免命名计数位移导致的 regression。

## P3 观察: step62 的 timer-based self-reset 方案仍然有效

Step 62 的 `BarrierTree` timer-based self-reset + `io.barrierReset` 测试端口
方案没有任何问题。这次 deadlock 是 L2 仲裁导致的假象, 并不是 barrier 语义
本身有 race 窗口。step 62 的修复继续保留。

## 方法论洞察 (写进 methodology.md)

**在多组件 deadlock 中, "表层受害者" 未必是根因位置。** step62 观察到
"PLLU 0 单独推进到 PC=1090 其余卡在 PC=1089 的 BARRIER" 自然地把注意力引向
barrier 机制。但 Phase 1 加仪表 dump 全 64 个状态 + 上下游组件寄存器后,
真相是 63 个 PLLU 根本没进入 barrier, 卡在前一条 `L2_STORE_V` (stallWait=5)。
**在形成 hypothesis 前先多收集 2-3 个相邻层 (上游/下游) 的状态, 避免被
第一层表象锁定思路。**

## 关键文件修改清单

- `rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala` — 重写, 不再用 RoundRobinArbiter
- `rtl/gen/PlluL2Bridge.v` + `rtl/gen/PlluFullSimTop.v` + 相关平台 — SpinalHDL 重新生成
- `test/cocotb_tests/test_model_rtl.py` — `wait_all_halted` 增加 stuck detection
  + `_dump_all_pllu_state` / `_dump_barrier_tree`, `BarrierRefreshService`
  增加 `release_log` 记录每次 release 的 arrivedReg 快照
