# Step 87: P2 RT-REG-SHARED 修复 — Verilator + Icarus 共享跨仿真回归清除

## 背景

Step 85 全量 cocotb 双仿真回归识别出 11 个 "Verilator + Icarus 都失败" 的 case (即真实的 test / RTL mismatch, 不是 Icarus X-init 噪声)。Step 86 已修复 `test_l1_sram_extended` 8 个 case (P1 RT-TESTPORT-1)。本 Step 处理剩余 11 个 case, 分布在 5 个模块。

## 环境

- Python 3.12 venv: `compiler/.venv312/bin/activate` (cocotb 2.0.1)
- Verilator 5.047 devel
- Icarus 12.0 stable
- 所有 make 在 `test/cocotb_tests/`

## Part A: 复现 + 根因分类

| # | 模块 | Case | 现象 | 根因 | 分类 |
|---|------|------|------|------|------|
| 1 | `test_barrier_tree` | `test_vs_python_sim` | RTL released=0, Python ref released=1 | BarrierTree.scala 新增 **self-reset** 机制 (released 保持 ~8 cycle 后 `holdCountdown` 自动清零), 测试旧逻辑 "while py!=released + 10 cycle 尾巴" 耗 >8 cycle, 观测时 RTL 已 self-reset 为 0 | **C** (契约演进) |
| 2 | `test_dma_arbiter_extended` | `test_single_pllu_repeated_requests` | i=1 (第 2 轮) outReq=0 断言失败 | DmaRequestArbiter.scala `io.outReq = reqPulse = anyReq && !lastSelValid` 改为 **1-cycle 脉冲**。测试 `pulse_done → clear_pllu_req` 顺序导致 pending 被 done 清后立即因 plluReq 仍 =1 被重新置 1, 使 `lastSelValid` 没机会归零, 第 2 轮起 reqPulse 丢失 | **C** |
| 3 | `test_dma_controller` | `test_base_reg_write` | 期望 0x10000100, 实际 0x10 | DmaController API 演进: (a) 不再用内部 `baseRegs` 查表, 改由 PlluCluster 预查表后外部喂入 `io.baseAddr`; (b) `srcOffset` 不再 × 16 (Sequencer 已 scale)。旧测试 `write_base_reg` + 直接传 word offset 彻底失效 | **C** |
| 4 | `test_dma_controller` | `test_single_transfer_dram_to_l1` | 首 DRAM 地址 0x100 (应 0x80001000) | 同 #3 | **C** |
| 5 | `test_dma_controller` | `test_single_transfer_l2_to_l1` | L2 地址 0x40 (应 0x400) | 同 #3, srcOffset 无 × 16 scale | **C** |
| 6 | `test_dma_controller` | `test_wait_dma_done` | 队列空时 done=0 (期望 1) | Step 71 RT-FULL-6 **明确移除** `waitDma && queueEmpty → done` 的 IDLE rescue 路径 (防止 spurious done 污染 arbiter)。测试旧期望过时 | **C** |
| 7 | `test_dma_controller` | `test_2d_dma_basic` | Row0 Word0 DRAM 0x10 (应 0x40000100) | 同 #3 | **C** |
| 8 | `test_dma_controller` | `test_double_buffer_swap_isolation` | 高半区 L1 addr 0x0800 < 0x8000 | 同 #3, dstAddr word (0x800) 未 × 16 送入 RTL | **C** |
| 9 | `test_pllu_l2_bridge` | `test_grant_routing` | 撤销 grant 后 plluGrant_2=1 | cocotb `dut.io_l2Grant.value = 0` 下一拍 posedge 才 sample + RTL `readGrantPending` 寄存器额外 1 cycle 才归零, 测试只 await 1 个 RisingEdge 不够 | **C** |
| 10 | `test_sequencer` | `test_l2_load_v_stalls` | 注入 l2_done 后 halted=0 | Sequencer.scala L2_LOAD_V 退出 stallWait=5 两阶段: (a) `io.l2.done` → `l2LoadDataReg := io.l2.rdData`, `l2ReqReg := False`, `l2PendingL1Write := True`; (b) 下一拍驱动 `io.l1.writeVec`, 需要 `io.l1.seqGrant=1` 才 `stallWait := 0`。测试只给 l2_done, 不给 l1_seqGrant, 永远卡在 pending L1 write | **C** |
| 11 | `test_sequencer` | `test_l2_store_v_data_guard` | 给 l1_seqGrant=1 后 2 个 RisingEdge 内 l2_req 仍 =0 | RTL 两阶段 latch + cocotb input 1-cycle 延迟叠加 → 最少 4 cycle 才看到 l2_req=1; 原测试只等 2 cycle | **C** |

**全部 11 个 case 均为 C 类 (测试未同步 RTL 契约演进), 无 B 类 (真实 RTL bug)**, 故可完全在测试侧修复, 不触碰 RTL。

## Part B: 修复实现 (TDD 单 case RED→GREEN)

### 修改文件清单

| 文件 | 改动要点 |
|------|----------|
| `test/cocotb_tests/test_barrier_tree.py` | `test_vs_python_sim`: 改为在 Python ref released 过程**滚动捕捉 RTL released 上升沿**, 即便 RTL 随后 self-reset 归零也视为一致; 尾巴扫描 8 cycle 防 miss |
| `test/cocotb_tests/test_dma_arbiter_extended.py` | `test_single_pllu_repeated_requests`: (a) 在 req 建立后 2-cycle 窗口内 **扫描捕捉 outReq=1 脉冲** 而非固定位置断言; (b) 每轮先 `clear_pllu_req` 再 `pulse_done` + 额外 1 cycle, 让 `lastSelValid` 有机会归零, 下一轮 reqPulse 才能成立 |
| `test/cocotb_tests/test_dma_controller.py` | (a) `reset_dut`: 新增 `io_baseAddr.value=0` 初始化 + 本地 `_base_regs_mirror` 镜像; (b) `write_base_reg`: 同时写 MMIO 和本地镜像; (c) `submit_dma_req` / `submit_dma_req_2d`: 自动 `src_offset/dst_addr << 4` 转字节, 并从镜像取 `io_baseAddr` 直接送入 RTL (替代废弃的内部查表); (d) `test_wait_dma_done`: 删除 "队列空时 waitDma 立即 done" 过时断言, 改为只断 (非空时 done=0) + (完成后观测到 done pulse) |
| `test/cocotb_tests/test_pllu_l2_bridge.py` | `test_grant_routing`: 撤销 l2Grant 后额外 await 1 个 RisingEdge (共 2), 让 `readGrantPending` 归零 |
| `test/cocotb_tests/test_sequencer.py` | (a) `test_l2_load_v_stalls`: 注入 l2_done 后**同时拉高 io_l1_seqGrant=1**, 让 pending L1 write 完成; (b) `test_l2_store_v_data_guard`: 拉高 l1_seqGrant 后改为 6-cycle 窗口扫描 l2_req=1, 不再固定 2 cycle |

### 逐 case 回归证据 (RED → GREEN)

| Case | Verilator | Icarus |
|------|-----------|--------|
| barrier_tree::test_vs_python_sim | FAIL → **PASS** | FAIL → **PASS** |
| dma_arbiter_extended::test_single_pllu_repeated_requests | FAIL → **PASS** | FAIL → **PASS** |
| dma_controller::test_base_reg_write | FAIL → **PASS** | FAIL → **PASS** |
| dma_controller::test_single_transfer_dram_to_l1 | FAIL → **PASS** | FAIL → **PASS** |
| dma_controller::test_single_transfer_l2_to_l1 | FAIL → **PASS** | FAIL → **PASS** |
| dma_controller::test_wait_dma_done | FAIL → **PASS** | FAIL → **PASS** |
| dma_controller::test_2d_dma_basic | FAIL → **PASS** | FAIL → **PASS** |
| dma_controller::test_double_buffer_swap_isolation | FAIL → **PASS** | FAIL → **PASS** |
| pllu_l2_bridge::test_grant_routing | FAIL → **PASS** | FAIL → **PASS** |
| sequencer::test_l2_load_v_stalls | FAIL → **PASS** | FAIL → **PASS** |
| sequencer::test_l2_store_v_data_guard | FAIL → **PASS** | FAIL → **PASS** |

### 全 5 模块回归 (修复后)

```
=== barrier_tree ===         TESTS=10 PASS=10 FAIL=0  (Verilator + Icarus)
=== dma_arbiter_extended === TESTS= 7 PASS= 7 FAIL=0
=== dma_controller ===       TESTS=19 PASS=19 FAIL=0
=== pllu_l2_bridge ===       TESTS= 3 PASS= 3 FAIL=0
=== sequencer ===            TESTS=28 PASS=28 FAIL=0
合计:                        67 tests, 双仿真 100% PASS
```

**附加收益**: Step 85 记录的 `test_dma_controller` 额外 1 个 Icarus-only case (总 7 fail) 也随本次修复一并通过 — 推测 srcOffset ×16 scale 修正后 Icarus 中 X 初始化的地址对齐链路不再被错误值污染。Icarus/Verilator 双 19/19。

## 未修的 case 清单

**无**。11 个 case 全部属于 C 类, 本 Step 全部修复, 没有留给下一个 Step 的 B 类 RTL bug。

## 问题分级更新

| 编号 | 级别 | 状态 |
|------|------|------|
| RT-REG-SHARED (Step 85 P2) | P2 | **✅ 关闭** (11/11 case 修复) |

依然待处理 (**非本任务范围**):
- **RT-ICARUS-XINIT** (P2): Icarus-only X-init 噪声 (`test_reduce_unit(_extended)` 28 case + `test_l1_sram::test_debug_write_read_roundtrip`)。另立任务。
- **RT-REG-TIMEOUT** (P2): Verilator 大模块并行 300s timeout。建议提高 TIMEOUT 或串行大模块。
- **RT-VENV-DOC** (P3): CLAUDE.md / scripts 三处 venv 说明不一致。

## 方法论洞见 (进 methodology.md 候选)

1. **"跨仿真器都失败"≠ RTL bug**: 11 个 case 全部是测试未跟进 RTL 接口演进 (PlluCluster 预查表重构、DmaController API 从 MMIO 查表 → 外部 baseAddr 喂入、DmaRequestArbiter 加 reqPulse 脉冲防重入、Sequencer L2_LOAD_V stall 拆为 L2+L1 两阶段、BarrierTree 自 reset 防粘滞)。RTL 演进 commit 留下"沉默的测试债", 跨仿真器都失败是因为"测试在逻辑上错了", 不是仿真器差异。
2. **cocotb `.value = X` 有 1-cycle 驱动延迟**: 经 debug 实验验证 — `set_pllu_req → RisingEdge 1 次 → outReq 仍=0, RisingEdge 2 次 → outReq=1`。这意味所有 "信号赋值后立即 await 1 次" 的测试写法都需要在脉冲/时序型 RTL 上加 1 cycle 余量。
3. **脉冲型输出需要 "窗口扫描" 而非 "固定位置断言"**: 修复 2、11 都改为 `for _ in range(N): await + if value == 1: break` 模式, 比固定 `await × 2 → assert` 健壮得多, 也天然适应 Verilator/Icarus 间 1-cycle 采样差异。
4. **Helper 函数承担 API 演化适配层**: `submit_dma_req` helper 内部自动 `<< 4` 转 byte + 从镜像送 `baseAddr`, 19 个测试 case 0 个需要改地址数字。适配层隔离了 19 处传播 — 非常划算的重构点。

## 附: 完整修改 diff 统计

- 5 个测试文件修改
- 0 个 RTL 文件修改 (任务约束要求)
- 0 个新文件 (除本 findings 外)
