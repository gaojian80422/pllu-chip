# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。**Step 122 决定性验证**: Python sim 跑 Pythia-70m 完整 5-token 推理输出 garbage (":ical notes and:"), HF 同 prompt 输出 "the capital of the country" — sim 实现 broken。RTL/sim 跑同 .pllu 微程序, cos vs HF 都 < 0.3 (RTL=0.034 / sim=0.27, 几乎正交), 但 RTL vs sim cos=0.55 (同源)。**RT-FFN-2 max_diff=7.29 不是 RTL bug**, 是 sim ref 自身错。broken 在 sim/RTL 共同祖先 — 最可能 compiler 对 Pythia-70m attention/RoPE 的 .pllu lowering。

## 活跃问题

### P0 — 当前阻塞

- **RT-SIM-1 Pythia-70m sim 实现 broken** (Step 122 新立, 取代 RT-FFN-2):
  - sim 5-token 输出 garbage ":ical notes and:" vs HF "the capital of the country"
  - sim layer 0 vs HF cos=0.27 (~正交), RTL 跑同 .pllu cos=0.034
  - 三者 norm 完全不同 (RTL=4.22 / HF=8.86 / Sim=20.10)
  - **Step 123 静态审 compiler lowering PASS**: parallel_residual 数学正确 / fused QKV per-head 拆分正确 / partial RoPE rope_dim=16 正确 / attention_full 序列合理. broken 不在 lowering 高层结构.
  - broken 在 op 内部微程序: LayerNorm/RoPE/Softmax 数值稳定性 / elementwise add buffer 选择 / mesh refresh 写回 region.
  - **下一步**: Step 124 compiler 改造在每 op 末插 STORE_L1 dump → sim 跑后 op-level 对比 HF numpy hook tensors, 锁定 broken op (~1d 工程).

### P2 — 已知伴生 (RT-SIM-1 下游)

- **RT-FFN-3 / RT-FFN-4**: 推断都是 RT-SIM-1 broken 微程序的下游表现, RT-SIM-1 解决后验证是否自动关闭。
- **RT-FFN-2 (历史)**: max_diff=7.29 vs sim ref, Step 121-122 证伪为 sim ref broken, 关闭。已实施的 2 次 RTL fix (Sequencer dmaOutstanding + RoundRobinArbiter winId-once) 是 semantically correct 改进, 保留。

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

1. **Step 124 compiler 改 op 边界 dump 工具**: compiler lowering 在每 PlluHigh op 末插 STORE_L1 到独立 debug region (L1[0x4000+op_idx*16]), sim 跑完 dump 各 region. 同时用 HF transformers forward hooks 抓 layer 0 LN1/Q/K/V/RoPE_Q/RoPE_K/Q@K^T/softmax/@V/O/LN2/FFN_up/GeLU/FFN_down 中间 tensor. 比对 cos<0.99 锁定 broken op. 工程量 ~1d.
2. **Step 125 修 broken op**: 候选 `linalg_to_pllu_high.py` op-specific lowering / `compiler/python/pllu_compiler/passes/` 中各 op pass / `sim/` PLLU emulation 算子.
3. **Step 126 用 HF numpy 作 fullsim ref**: 修 `prepare_rtl_fixture.py` 用 HF per-layer 输出作 ref, fullsim test max_diff 应 < 1.0.
4. RT-SIM-1 关闭后, 起大工程选型: OI-RTL-1 / RT-FULL-8 / RT-FULL-9.
