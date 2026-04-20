# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。所有"小 BUG" 已清零 (Step 83-101), Step 100 fullsim 4:41h 完成, max_diff=7.2871。**RT-FFN-2 首次发散 pc 缩窄到 pc=310..342 (V MAC first head)**, RT-FFN-3/4 疑为其下游。

## 活跃问题

### P1 — 当前阻塞

- **RT-FFN-2**: V MAC first head 阶段首次发散, pc=310 bit-exact → pc=342 L1[0] 每 lane 偏差 0.1-0.3 量级 (非 ULP)。关键指令: pc=322 V DMA / pc=326 attn_weights DMA / pc=335 MAC_START / pc=341 VEC_OP。根因候选 Top 3: H1 MAC FP16 writeback 竞争 (类 Step 74 VecFp32 seqGrant 漏检的 FP16 版本) / H2 DMA 读错 / H3 VEC_OP opcode=0 竞争。需下一次 fullsim 加 pc=322/326/335/341 细粒度 probe 定位。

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

1. **Step 102 RT-FFN-2 细粒度定位**: 再跑 fullsim (4-5h), 加 pc=322 / pc=326 / pc=335 / pc=341 四个 probe 缩窄到具体指令:
   - pc=322 后 L1[V_tile] 对比 → 若错 = DMA 读错 (H2)
   - pc=326 后 L1[attn_weights] 对比 → 若错 = DMA 读错 (H2)
   - pc=335 后 scratch MAC 输出对比 → 若输入 OK 但输出错 = MAC 竞争 (H1)
   - pc=341 前/后 slot 2320 对比 → 若 MAC 输出 OK 但 VEC 后错 = VEC_OP 竞争 (H3)
2. 根据 Step 102 结果, 确定修 RTL 哪一段 (L2Bridge/DmaController / MacArray FP16 / VecAlu opcode=0), 停下来问用户。
3. RT-FFN-2 修复后重跑 fullsim 看 max_diff 变化 + 自动验证 RT-FFN-3/4 是否下游。
4. 三个 FFN BUG 清零后, 起大工程选型: OI-RTL-1 / RT-FULL-8 / RT-FULL-9。
