# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。所有"小 BUG" 已清零 (Step 83-101)。**Step 113 cycle-level DmaController internal probe 锁定 HJ-D 真正根因**: ctrl 0 的 readDataBuf 在 V MAC region (cycle 220682) WAIT_DATA 时锁存的 dmaRdData ≠ ctrl 0 自己 addr=0x020000 的 data, 而是 round-robin selected **别 ch** addr=0x0000a0 的 data (`[-0.0665, ...]`). 写到 portB phys1 word 0. **L2Sram readSync 多 cycle latency 与 round-robin selCh 切换之间的 race**, broadcast 共享总线让 ctrl 锁存错数据。

## 活跃问题

### P1 — 当前阻塞

- **RT-FFN-2 (Step 121: PARADIGM SHIFT — Python sim 自身偏离 HF numpy)**:
  - HF Pythia-70m CPU fp32 layer 0 vs Python sim ref_hidden_layer_0: **max_diff=3.48, cos=0.398, norm 差 2x**
  - 之前 12+ 步调试**根基假设错位**: Python sim 不是 golden!
  - RT-FFN-2 max_diff=7.29 = (Python sim 自身偏离) + (RTL 偏离), 不全是 RTL bug
  - RTL vs HF first 5 |diff| 估 ~0.55, 可能 RTL 实际无 bug 或 bug 远小于 7.29
  - 已实施 2 次 RTL fix (dmaOutstanding + winId-once) 与 RT-FFN-2 无关, 保留作 semantically correct 改进
  - **下一步必须**: (1) RTL vs HF numpy 完整对比 (2) 修 Python sim 让其与 HF 对齐 (3) 改 fullsim ref 用 HF numpy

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

1. **Step 122 完整 RTL vs HF numpy 对比**: 抓 RTL fullsim layer 0 全 512 hidden state, 算 max_diff vs HF Pythia-70m CPU fp32. 若 < 1.0 (合理量化噪声), **RT-FFN-2 关闭** (不是 bug).
2. **Step 123 修 Python sim 与 HF 对齐**: cos=0.40 表明 Python sim attention 实现与 HF 严重不一致 — 排查 RoPE / attention mask / softmax / KV cache. 修后 fullsim ref 自动准, RT-FFN-2 max_diff 可能消失.
3. **Step 124 切 fullsim ref 到 HF numpy**: 改 `prepare_rtl_fixture.py` 用 HF transformers 跑 layer-by-layer 作 ref, 替代 Python sim ref.
4. RT-FFN-2 重新评估完成后, 起大工程选型: OI-RTL-1 / RT-FULL-8 / RT-FULL-9。
