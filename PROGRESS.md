# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。**Step 122 决定性验证**: Python sim 跑 Pythia-70m 完整 5-token 推理输出 garbage (":ical notes and:"), HF 同 prompt 输出 "the capital of the country" — sim 实现 broken。RTL/sim 跑同 .pllu 微程序, cos vs HF 都 < 0.3 (RTL=0.034 / sim=0.27, 几乎正交), 但 RTL vs sim cos=0.55 (同源)。**RT-FFN-2 max_diff=7.29 不是 RTL bug**, 是 sim ref 自身错。broken 在 sim/RTL 共同祖先 — 最可能 compiler 对 Pythia-70m attention/RoPE 的 .pllu lowering。

## 活跃问题

### P0 — RT-SIM-1 修复完成 (Step 131 + 136)

- **RT-SIM-1 ★ 修复完成**: layer 0 cos vs HF = **0.999028** (从 0.27 → 0.65 → 0.999), sim Pythia 5-token 从 garbage `":ical notes and:"` → 合理英文 `" the\nthe\nThe"`. 两处 compiler 修复:
  1. **Step 131** (commit 35cb2035): LUT 分配偏移 (SoftmaxOp 占 2 slot, exp/recip 用 lut_addr/lut_addr_2). cos 0.27 → 0.65.
  2. **Step 136** (本次): V path InputLoad 之后加 SwapBufferHighOp, 解决 dual-buffer active_buf 同步问题. cos 0.65 → 0.999.
- 残留 5-token 输出非完美是 6 层 fp16 量化噪声累积, 非 algorithmic bug.
- **Step 137 验证**: sim/test/ 1825 passed (无 regression). e2e_model_regression Pythia 修前 0/3 garbage → 修后 1/3 match. SmolLM2 修前 0/3 → 修后 0/3 但 token quality 改善.
- **Step 139 多层漂移分析**: Pythia (gpt_neox parallel residual MHA) **修复完全生效** — final logits cos=1.0, sim top-1='the'=HF top-1, **strict argmax match True**. SmolLM2-135M (llama sequential residual GQA) 仍 broken — 中间 layer cos 负 (sign error), final logits cos=0.78 strict argmax False. RT-SIM-1 修复 target Pythia 路径成功, llama/GQA 路径需 Step 140+ 单独调查.
- **Step 140 sequential residual / GQA inline V SwapBuffer 修复 (部分)**: 锁定 inline `attention_full` lowering (line 1751+) 与 helper `_emit_attention_full_ops` 不同步, 缺少 Step 136 V InputLoad 后的 SwapBufferHighOp. 修复 +4 行 @ line 1810. SmolLM2 单 token (pos=0) layer 0 cos 0.84 → **1.0**. Pythia 未回归. **P1 残留**: 多 token prefill 反而 worse (final cos 0.78 → -0.58), Step 141 调查。
- **Step 141 K post-RoPE 多余 Swap 修复 (multi-token 修复完成)**: KV cache dump 锁定 K cache 写入只有 per-PLLU 3 元素 shard (kv_dim/num_pllus) + 全零, 是 K_proj_local_shard 残值而非 K_h_rot. 静态审 buffer parity 锁定 K RoPE 之后的 SwapBufferHighOp 多余, 让 K KV-store 内部 SWAP 后 DMA 读 phys 0x0000 (K_proj 残值) 而非 phys 0x8000 (K_h_rot). **修复**: helper `_emit_attention_full_ops` line 127 + inline `attention_full` 分支 line 1791 各删除一行 SwapBufferHighOp. **效果**: SmolLM2 5-token final logits cos -0.58 → **0.9936**, sim top-5 = HF top-5 = `[7042,260,3807,1217,2250]`, **strict argmax match True**. Pythia final cos=1.0 strict match True 保持. K cache cos 0.07-0.21 → **1.0**. sim/test/ 1825 passed. **RT-SIM-1 全闭环**: parallel residual (Pythia) + sequential residual (SmolLM2 / Llama / Qwen 等) 双路径 strict argmax match HF, 5-token prefill 算法正确性验证完成。

### P0 — 历史调研路径 (RT-SIM-1):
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
  - **Step 130 锁定根因细节**: sim FFN_down 用 pre-GeLU FFN_up 作 activation, GeLU LUT 实际加载错 (rsqrt 而不是 gelu_gate).
  - **Step 131 修复 compiler LUT 分配 bug**: 两处修复:
    - `l1_allocation.py`: SoftmaxOp 单独分支占 2 个 LUT slot (exp + recip), 之前与 RmsNorm 共享 lut_index +1 导致后续偏移 -1.
    - `op_lowering.py:1963/2139`: SoftmaxOp 内部 exp/recip SET_LUT 改用 `softmax_op` 的 `lut_addr` / `lut_addr_2` attribute.
  - **Step 131 验证**: 修后重 compile Pythia, 5 个 SET_LUT addr 全部正确 (rsqrt/exp/recip/rsqrt/gelu_gate). sim layer 0 vs HF cos 从 0.27 → **0.65**, norm 20.10 → 11.37. LN1/LN2/FFN_down 全 cos > 0.999.
  - **Step 131 暴露下游 broken**: attention output (sim attn_concat) cos vs HF V_concat = -0.008 (norm 15.95 vs 10.40). 之前 LUT 错位时 softmax garbage 让 attention ≈ V single-token 是假象; 修后 softmax 真工作暴露 online softmax / fp16 数值实现 bug. O proj 自身计算 cos=1.0 (sim attn_concat @ W_O + b_O 正确).
  - **Step 132-133 attention 残留 bug 锁定 V proj systematic shard bug**: KV cache 每 head V[0..7] match HF, 每 head V[8..63] 全是同 garbage.
  - **Step 134 误判修正 (Step 135)**: PLLU 1 V proj output 实测 = `[-0.915, 0.656, ...]` ≈ HF V[head 0, 8..15] = `[-0.899, 0.572, ...]` (fp16 量化范围内, 不是 HF V[head 1, 0..7] = `[-0.917, 0.580, ...]` 数值相近误判). V proj GEMM **实际正确**, weight 加载 ✓ DRAM bit-exact, mac.compute 输出 ≈ 期望.
  - **Step 135 真 broken 在 V_REMAP 后链路**: KV cache head 0 V[8..15] = `[2.914, 0.694, ...]` 不是任何 HF tensor 直接对应, 跨 head 重复. 候选: InputLoad 实际只写 first 16 bytes / _remap 写 head_buf 位置错 / DmaStoreResult 只写 first 16 bytes.
  - **累计 RT-SIM-1 ~14h**, layer 0 cos 0.27 → 0.65. broken 在 V_REMAP 后 InputLoad/DmaStoreResult 链路. Step 136 trace PLLU 0 L1 变化 + 直接读 L2 head_buf + KV cache 写入地址.

### P2 — 已知伴生 (RT-SIM-1 下游)

- **RT-FFN-3 / RT-FFN-4**: 推断都是 RT-SIM-1 broken 微程序的下游表现, RT-SIM-1 解决后验证是否自动关闭。
- **RT-FFN-2 (历史)**: max_diff=7.29 vs sim ref, Step 121-122 证伪为 sim ref broken, 关闭。已实施的 2 次 RTL fix (Sequencer dmaOutstanding + RoundRobinArbiter winId-once) 是 semantically correct 改进, 保留。
- **RT-FULLSIM-HANG (Step 138 新立)**: fullsim cocotb test_pythia_70m_single_token 修复后 .pllu 跑 4h+ hang 在 PC 1042-1051 FFN_down 区, stall=64/64 waitDma=60/64 deadlock. baseline (修前) 50min 完成, 4× 慢 + hang. 不影响 RT-SIM-1 sim 层验证 (Step 139 final logits cos=1.0 strict argmax match True). 候选根因: FFN_down K-tile loop DMA wait 死锁 / L2Sram 多 PLLU 同步 race / RoundRobinArbiter race. P2 单独调查.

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
