# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。所有"小 BUG" 已清零 (Step 83-101)。**Step 113 cycle-level DmaController internal probe 锁定 HJ-D 真正根因**: ctrl 0 的 readDataBuf 在 V MAC region (cycle 220682) WAIT_DATA 时锁存的 dmaRdData ≠ ctrl 0 自己 addr=0x020000 的 data, 而是 round-robin selected **别 ch** addr=0x0000a0 的 data (`[-0.0665, ...]`). 写到 portB phys1 word 0. **L2Sram readSync 多 cycle latency 与 round-robin selCh 切换之间的 race**, broadcast 共享总线让 ctrl 锁存错数据。

## 活跃问题

### P1 — 当前阻塞

- **RT-FFN-2 (Step 114: HJ-D 修正, HJ-D7 DMA_WAIT 错位推定)**:
  - Step 114 静态审 L2Sram readSync (1-cycle latency, 多 bank 用 dmaRdBankIdx RegNext 正确锁存) — **没有 bus race**. Step 113 finding 误读 probe label.
  - SeqRegFile + Sequencer forwarding (`Sequencer.scala:247-249, 326-328`) 排除 RAW hazard.
  - 实测 ctrl 0 在 V MAC region 处理 desc src=0x020000, **R12=0 但 srcOffset≠0**, 说明这 desc 不是 pllu 0 pc=324 那个, 而是更早 backlog desc.
  - **HJ-D7 推定**: pllu 0 在 layer setup 入队多条 DMA, ch 0 ctrl 顺序处理, V MAC region 仍在处理 backlog. `DMA_WAIT` 不区分 desc id (Sequencer.scala stallWait=1 解 stall 用 `io.dma.done`), 用 backlog desc 的 done 提前放行 pc=325, sequencer 推进到 V MAC 阶段时 pc=324 desc 还没执行.
  - 排除累计 (12): + HJ-D-bus-race / HJ-D3-RAW
  - **修复方案候选**: (a) DMA_WAIT 加 desc-id 跟踪, 等到自己发的 desc 完成才放行. (b) DmaController plluDone 仅在 desc.plluId 匹配时 fire 给该 pllu (检查现有实现是否有此保护). (c) 编译器生成 BARRIER 隔离, 防 backlog 跨阶段.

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

1. **Step 115 验证 HJ-D7**: 加 probe 监听 ctrl 0 desc.plluId + plluDone(0) 信号. fullsim 看 pc=322/325 DMA_WAIT 解 stall 时 ctrl 0 处理的是哪个 pllu desc, 是否与 pllu 0 当前 desc 错配.
2. **Step 115 alt**: 静态审 DmaController io.done 与 arbiter plluDone 路由, 看是否按 desc.plluId 区分 fire.
3. **Step 116 RTL 修复**: 若 HJ-D7 确认, DMA_WAIT 改为 desc-id-跟踪 (Sequencer 锁存自己发的 desc 数, 完成同数才放行). 或 plluDone 严格按 desc.plluId 路由.
4. RT-FFN-2 修复后重跑 fullsim 验证 max_diff < 0.5 且 RT-FFN-3/4 自动合并。
5. 三个 FFN BUG 清零后, 起大工程选型: OI-RTL-1 / RT-FULL-8 / RT-FULL-9。
