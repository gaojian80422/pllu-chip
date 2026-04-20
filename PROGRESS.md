# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。所有"小 BUG" 已清零 (Step 83-101), Step 100 fullsim 4:41h 完成, max_diff=7.2871。**RT-FFN-2 首次发散 pc 缩窄到 pc=310..342 (V MAC first head)**, RT-FFN-3/4 疑为其下游。

## 活跃问题

### P1 — 当前阻塞

- **RT-FFN-2 (Step 103 pivot: H1 不成立, 新假设 H1'/H2')**: Step 102 定位 pc=340 MAC_START 后首次发散。Step 103 RTL 对比 + 单元级 TDD 证明 Step 74 pattern **已应用**: `PlluUnit.scala:966 macWriteGrantPrev = RegNext(macWrActive && seqGrant)` 正确 guard, MAC FP16 + 并发 DMA 单元级 Icarus+Verilator bit-exact (max_diff=0)。H1 writeback 竞争 RTL 级排除。新假设:
  - **H1'**: 累加器残留 — V MAC 之前 Q MAC 的 `macFp16AccumRegs` 未清零, 编译器 MAC_CONFIG accum 标志错或 RTL 漏清
  - **H2'**: port B scatter DMA 污染 MAC activeBuf 半区
  - Step 104 fullsim 加 probe (MAC_CONFIG imm + macFp16AccumRegs 初值 + port A/B DMA 路由 + 物理目标地址) 区分 H1' vs H2'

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

1. **Step 104 fullsim probe 区分 H1' vs H2'**: 加 pc=333 (MAC_CONFIG imm) / pc=335 前 (macFp16AccumRegs 初值) / pc=331/338 (port A/B DMA 路由 + 物理目标地址) 4-6 个 probe, 5h fullsim 确认是累加器残留还是 scatter DMA 污染。
2. 根据 Step 104 定位:
   - 若 H1' 累加器残留 → 查编译器 MAC_CONFIG accum 标志生成 (可能 op_lowering.py bug) 或 RTL 漏清 (MacArrayV2 状态机)
   - 若 H2' scatter DMA 污染 → 查 DMA controller 目标地址生成 + MAC activeBuf 保护
3. RT-FFN-2 修复后重跑 fullsim 验证 RT-FFN-3/4 是否自动合并。
4. 三个 FFN BUG 清零后, 起大工程选型: OI-RTL-1 / RT-FULL-8 / RT-FULL-9。
