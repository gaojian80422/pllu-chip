# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。所有"小 BUG" 已清零 (Step 83-101)。**Step 111 raw L1 write event probe (portA + portB) 锁定 HJ 新根因**: pc=324 `DMA_REQ R12,R9,11328` (direction=L2→L1) 在 RTL 实际走 **portB scatter** 路径, 写 phys1 word 0..10+ 的数据**等于 phys 0 baseline 对应 word**, 而不是 L2[0..16]=`[0.2776, ...]`. 即 DMA 实际执行了 **L1 phys0 → L1 phys1 self-copy**, L2 attn_weights 数据从未被使用。

## 活跃问题

### P1 — 当前阻塞

- **RT-FFN-2 (Step 111: HJ 新根因 — portB self-copy bug)**:
  - **决定性证据 (raw write event probe)**: pc=328 portB 写 phys1 word 0..10+, 数据 = phys 0 baseline 对应 word (e.g., phys1 w0 ← `[-0.0665, ...]`, phys1 w1 ← `[2.9141, ...]`). L2[0..16]=`[0.2776, ...]` 数据**从未**被写入 phys1
  - **HJ 新根因**: pc=324 normal DMA_REQ direction=L2→L1 实际经 portB scatter 路径执行 L1 phys0 → L1 phys1 self-copy, **L2 source 被忽略**
  - 排除累计 (10): H1/H1'/H2/H3/H4/H5/H6-HA/HZ-A/HZ-B/HZ-C
  - 触发 Phase 4.5 iron law 仍生效, 不盲目改 RTL
  - 推测: scatter DMA 路径可能被 attention K/V remap host scaffolding (BARRIER 触发) 误用为 self-copy 操作

### P2 — 遗留 BUG (可能 RT-FFN-2 下游)

- **RT-FFN-3**: pc=942 scratch 276 vs 30.14 9× 偏大, RMSNorm2 global SUM 放大。Step 100 确认 FFN input L1[0] 在 pc=1008 还 bit-exact, 但 scratch 从 pc=501 起就脏 — 可能是 RT-FFN-2 的 attention output 错误直接传到 scratch 累加。RT-FFN-2 解决后优先验证是否自动关闭。
- **RT-FFN-4**: pc=1028 L1[R12=3*16] 全 1.0 饱和, Step 99 PlluUnit 单元级排除 H3。Step 100 观察 VEC_MUL 从 chunk 1 起偏离, 但 FFN input 仍 bit-exact, 推断是 attention output 错值输入 VEC_MUL 的自然结果 (非独立 bug)。RT-FFN-2 解决后验证。

### P2 — 遗留大工程 (BUG 清零后再开)

- OI-RTL-1: DDR PHY CDC 集成
- RT-FULL-8: per-layer driver 下沉到 RISC-V 固件
- RT-FULL-9: fullSim 仿真速度慢 (~84 cycles/sec, Verilator -O3/thread 历史经验反差)

### P3 — 观察

- R13-R15 loop counter ABI: Python sim LOOP_START 写回 regfile, RTL 用 SeqLoopStack 不写, 比对工具噪音
- R14 不一致 (RTL=32768 ref=491520): LOOP_START ABI 差异, 与 hidden state 误差无关
- RT-VENV-DOC: `.venv311` 无 cocotb, `.venv312` 有但 `sim_build_fullsim/Vtop` 按 3.10 链接, fullsim 必须系统 3.10

## 已完成

- Step 40–72: 详见 DONE.md
- Step 73–101: 详见 DONE.md (fullSim bring-up + FP16 RNE 修复 + 系统化 BUG 清零, 19 个 step)
- 当前绿态: Python sim 1816/1816 + 40 skipped; 编译器 1085 passed; RTL cocotb (非 fullsim) Verilator + Icarus 各 50/50 test_pllu_unit (Step 99)
- **已清除**: RT-FULL-15 / RT-FULL-16 / RT-FIXTURE-1 / RT-HALT-1 / RT-FFN-1 / RT-FFN-5 PlluUnit 层 / RT-TESTPORT-1 / RT-REG-SHARED / RT-ICARUS-XINIT / RT-TEST-1 / RT-REG-TIMEOUT / FFN-TEMPLATE-1

## 下一步 (先 BUG 后别的)

1. **Step 112 验证 HJ + 定位 portB 路由源**: 监听 pllus_0 的 io_dmaScatter* signals (driver 端), 确定 portB write 来自哪个 module (DmaController vs scatter dispatcher vs host scaffolding). 同时 probe pc=326..328 区间 PlluCluster 内的 portB read source (mem[portB_wordAddr-on-read]). 1h fullsim.
2. **Step 112 alt**: 审 PlluCluster.scala 的 scatter DMA 路径 + DmaRequestArbiter, 静态找哪个路径会把 L1 phys 0 当作 portB write source.
3. TDD 单元测试 `test_swap_buffer_during_vec_stall` 保留作为回归。
4. RT-FFN-2 修复后重跑 fullsim 验证 RT-FFN-3/4 是否自动合并。
5. 三个 FFN BUG 清零后, 起大工程选型: OI-RTL-1 / RT-FULL-8 / RT-FULL-9。
