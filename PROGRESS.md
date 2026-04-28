# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。所有"小 BUG" 已清零 (Step 83-101)。**Step 113 cycle-level DmaController internal probe 锁定 HJ-D 真正根因**: ctrl 0 的 readDataBuf 在 V MAC region (cycle 220682) WAIT_DATA 时锁存的 dmaRdData ≠ ctrl 0 自己 addr=0x020000 的 data, 而是 round-robin selected **别 ch** addr=0x0000a0 的 data (`[-0.0665, ...]`). 写到 portB phys1 word 0. **L2Sram readSync 多 cycle latency 与 round-robin selCh 切换之间的 race**, broadcast 共享总线让 ctrl 锁存错数据。

## 活跃问题

### P1 — 当前阻塞

- **RT-FFN-2 (Step 120: HJ-D8 修复无效, 当前调试方向耗尽)**:
  - Step 119 实施 RoundRobinArbiter winId grant-once 锁存修复 + 1h fullsim
  - 实测 max_diff=7.2871 与 baseline 完全相同, **HJ-D8 证伪**
  - 排除累计 (15): + HJ-D8-winId-mismatch
  - 已实施 2 次 RTL 修复 (Step 116 dmaOutstanding + Step 119 winId-once) **全保留** (semantically correct)
  - **当前调试方法耗尽**: 假设-修复-验证循环 15 次失败. 需要新视角 (Python sim 自身正确性 / 编译器 attention lowering / Pythia-70m numpy reference / V MAC + attention context 单元测试)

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

1. **Step 121 新视角 A**: 跑 Pythia-70m single layer numpy reference (用 transformers 库), 对比 Python sim 输出. 若 Python sim 偏离 numpy, RT-FFN-2 是 sim bug 不是 RTL bug.
2. **Step 121 alt B**: 审编译器 attention lowering — `compiler/python/pllu_compiler/passes/op_lowering.py` 中 attention V MAC 区是否有 RTL/sim 行为不一致的硬件假设.
3. **Step 121 alt C**: 把 fullsim V MAC entry 时 pllu0 L1 完整 snapshot 倒出, 在 PlluUnit 单元级 replay V MAC 序列 (pc=310..342), 比对输出与 fullsim 一致. 缩窄 bug 在 PlluUnit 内 vs SoC 多 PLLU 交互.
4. RT-FFN-2 修复后重跑 fullsim 验证 max_diff < 0.5 且 RT-FFN-3/4 自动合并。
5. 三个 FFN BUG 清零后, 起大工程选型: OI-RTL-1 / RT-FULL-8 / RT-FULL-9。
