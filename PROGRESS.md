# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。**Step 122 决定性验证**: Python sim 跑 Pythia-70m 完整 5-token 推理输出 garbage (":ical notes and:"), HF 同 prompt 输出 "the capital of the country" — sim 实现 broken。RTL/sim 跑同 .pllu 微程序, cos vs HF 都 < 0.3 (RTL=0.034 / sim=0.27, 几乎正交), 但 RTL vs sim cos=0.55 (同源)。**RT-FFN-2 max_diff=7.29 不是 RTL bug**, 是 sim ref 自身错。broken 在 sim/RTL 共同祖先 — 最可能 compiler 对 Pythia-70m attention/RoPE 的 .pllu lowering。

## 活跃问题

### P0 — 当前阻塞

- **RT-SIM-1 Pythia-70m sim 实现 broken** (Step 122 新立, 取代 RT-FFN-2):
  - sim 5-token 输出 garbage ":ical notes and:" vs HF "the capital of the country"
  - sim layer 0 vs HF cos=0.27, RTL 跑同 .pllu cos=0.034
  - **Step 123 静态审 compiler lowering 全 PASS** (parallel_residual / fused QKV / partial RoPE / attention 序列)
  - **Step 124 op-level dump 工具**: 18 个 BARRIER snapshot, attention 全段 cos > 0.998
  - **Step 125 锁定 broken 在 final merge** (sim cyc 3480 — elementwise add `mlp_out + attn_out`):
    - 所有 weight bit-exact (gamma/beta/W/b 全 PASS)
    - LN1/Q/K/V/attn/O proj/LN2 全 cos > 0.998
    - FFN_up cos=0.99965 (修正 col-shard layout 后, Step 124 误判)
    - **sim 3480 vs HF (FFN_down + O_proj) cos=0.531, sim_norm=16.71 vs HF=8.83 (1.89×)**
    - sim 3495 = sim 3480 + embed 验证 final +x 正确, broken 在 mlp+attn 这一步
  - **Step 126 cycle-tick dump 锁定 broken 在 FFN_down GEMM (.pllu PC 1025-1064)**: sim FFN_down + bias norm=15.83 vs HF=5.93 (大 2.67×, cos=0.45). 不能由任何 HF tensor 线性组合解释. 候选根因: K-tile 累加多次 / cross-PLLU mesh reduce 错位 (但 weight 加载 bit-exact).
  - **Step 127 LOOP body 静态审**: PC 1037-1058 共 3 次 MAC_START (mode 2/6/22), 总 K-tile=256=2048 K-elements per PLLU. 多 hypothesis (no-reduce / partial K range) 都不 fit (cos<0.25).
  - **Step 128 cross-PLLU L1 dump**: cyc 3434 全 PLLU L1[0..8] = ffn[0..7] (PLLU 0 first 8).
  - **Step 129 修正 broadcast 假设**: cyc 3434 的 identical 是 *正常* broadcast.
  - **Step 130 锁定真正根因** (PLLU 0 trace + numpy 复现): sim FFN_down 用的 activation **是 sim FFN_up output (pre-GeLU)**, 不是 GeLU(FFN_up). sim activation 与 HF FFN_up cos 接近 1.0 (norm 62 vs 74), 与 HF gelu cos=0.376 (norm 5.8). **sim Pythia GeLU = `x * gelu_gate(x)` 实现, 但 .pllu 微程序的 VEC_OP MUL 未覆盖全 32 elements col-shard, 或 input_refresh src_addr=0x0000 没指向 GeLU 输出区**.
  - **修复方向 Step 131**: (A) 修 .pllu 微程序 GeLU 覆盖全 32 elements (B) GeLU 后插 STORE_L1 to L1[0] (C) sim configure_input_refresh src_addr 改 (D) ActivationOp lowering 直接写 L1[0]. 累计 RT-SIM-1 调试 ~9h.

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
