# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。所有"小 BUG" 已清零 (Step 83-101), Step 100 fullsim 4:41h 完成, max_diff=7.2871。**RT-FFN-2 首次发散 pc 缩窄到 pc=310..342 (V MAC first head)**, RT-FFN-3/4 疑为其下游。

## 活跃问题

### P1 — 当前阻塞

- **RT-FFN-2 (根因定位 H1)**: Step 102 4 细粒度 probe 判定:
  - pc=324 V DMA 后 / pc=328 attn_weights DMA 后: L1[0] ✅ bit-exact → **H2 DMA 读错 排除**
  - **pc=340 MAC 完成后: L1[0] ❌ 首次发散** → **pc=335 MAC_START FP16 MAC writeback 竞争确认**
  - pc=341/342 L1[0] 与 pc=340 完全一致 → H3 VEC_OP 竞争 排除
  - 根因类 Step 74 VecFp32 WRITE seqGrant 漏检, 但本次是 FP16 版本。候选修复: `MacArrayV2.scala` / `PlluUnit.scala` FP16 MAC writeback FSM / `Sequencer.scala` MAC_START 指令 WRITE 路径 arbitration。**需用户授权改 RTL**。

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

1. **Step 103 改 RTL 修 H1 MAC FP16 writeback 竞争** (需用户授权): 参考 Step 74 VecFp32 修复 pattern, 定位 `MacArrayV2.scala` / `PlluUnit.scala` FP16 MAC writeback FSM / `Sequencer.scala` MAC_START WRITE 路径 arbitration 漏检 seqGrant 的地方。先在 cocotb 单元级复现 (V MAC + 辅助 DMA 并发场景), 单元级绿后再跑 fullsim 验证 max_diff 下降。
2. RT-FFN-2 修复后重跑 fullsim 验证 RT-FFN-3/4 是否自动合并 (推断是下游表现)。
3. 三个 FFN BUG 清零后, 起大工程选型: OI-RTL-1 / RT-FULL-8 / RT-FULL-9。
