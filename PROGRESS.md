# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。基线: 编译器/仿真主线稳定绿态, tiny-4 RTL PASS, fullSim 6 层执行完整。

## 活跃问题

### P1 — 当前阻塞

(无)

### P1 — 当前阻塞

- **RT-FFN-2** (Step 95 新发现): attention post-QK 段 (pc=300..713) 是 probe 盲区, layer 0 max_diff=7.29 的首次发散点未定位。Step 95 11 个 FFN probe 证实发散早在 pc=713 已存在, 要再跑一次 fullsim (4-5h) 把 probe 扩到 pc=300..713 才能缩窄。

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成 (大工程)
- RT-FULL-8: per-layer driver 下沉到 RISC-V 固件 (大工程)
- RT-FULL-9: fullSim 仿真速度慢 (~84 cycles/sec, 大工程; Verilator -O3/thread 历史经验效果反差)
- **RT-FFN-3** (Step 95 新发现): pc=942 post-RMSNorm2 scratch slot0x110 lane0 RTL=276 vs ref=30.14 (~9× 偏大), global SUM(x²) 数值放大源。可能是 RT-FFN-2 的下游效果或独立 bug, 独立验证。
- **RT-FFN-4 (scope 扩大)** (Step 99 PlluUnit 单元级排除 H3): Verilator + Icarus 各 50/50 PASS, RTL SiLU 输出与 numpy ref max|diff|=0.001, **未复现 0x3C00×8 饱和**。PlluUnit 内部 (VEC_MUL writeback / MUX / Sequencer / L1 slot 仲裁) 单元级正确。根因必在 **64-PLLU + DMA + L2 + barrier 组合**, 需 fullsim pc=1008..1028 细粒度 probe 或 PlluCluster 级压力测试 (下一 Step RT-FFN-6)。
- ~~**FFN-TEMPLATE-1**~~ (Step 98 关闭): onnx_importer 已加架构检测 (gate_proj/up_proj→SwiGLU; fc1/fc2/dense_h_to_4h→GELU), 11 单测 PASS。**但**: pythia-70m fullsim 实际走 `linalg_to_pllu_high.py::parallel_gpt_neox` 路径, 已正确 emit GELU, **不经 onnx_importer**。本修复价值是消除 `.onnx 直通` 场景的前端入口分裂, **对 Step 93 max_diff=7.29 无影响**, 根因仍在 RT-FFN-2 / RT-FFN-4。
- ~~**RT-REG-TIMEOUT**~~ (Step 101 修复): `run_cocotb_all.py` 大模块 (`pllu_cluster(_extended)` / `pllu_unit(_extended)` / `sim_top_extended`) timeout 从 300s 放宽到 900s, argparse 新增 `--timeout` / `--large-timeout` override。方向 C (脚本本已串行, A/B/D 无意义)。完整回归验证待 Step 100 fullsim 完成后用户单独执行 (避免 CPU 争抢影响)。

### P3 — 观察

- R13-R15 loop counter ABI: Python sim LOOP_START 写回 regfile, RTL 用 SeqLoopStack 不写, 比对工具有噪音
- R14 不一致 (RTL=32768 ref=491520): LOOP_START ABI 差异, 与 hidden state 误差无关
- **RT-VENV-DOC** (Step 85): `.venv311` 无 cocotb, `.venv312` 有但 `sim_build_fullsim/Vtop` 按 3.10 链接, 故 fullsim 必须系统 3.10; `run_cocotb_all.py` 用 venv312 跑非 fullsim。docs/test_guide.md 未提及此分歧。
- **RT-FIXTURE-1 (关闭)** (Step 93 验证): ref 定义与 RTL 对齐到位, 作为降 max_diff 手段无效 (max_diff 5.34 → 7.29, +36.5%, Step 78 的 5.34 是 "ref 错位 + RTL 误差" 巧合抵消), 真实偏差在 RTL/编译器 FFN + residual 路径 (pc=710..1050 盲区)。
- **RT-HALT-1 (关闭)** (Step 92 诊断): pc=957-964 是 FFN-down K-tile 硬件循环 (`LOOP_START imm=4` × 64 PLLU L2Bridge.arb 串行化 ~75-100k cycle), HALT 在 pc=1089, 程序结构合法。非 bug, 真瓶颈是 RT-FULL-9 仿真速度。Step 92 windows 阈值: narrow_stall 被 Step 93 永久禁用 (subroutine 池 pc=1215 锁死 max_pc_seen), stuck_window=200000 保留兜底。

## 已完成

- **Step 101: RT-REG-TIMEOUT 修复 (方向 C)** — `scripts/run_cocotb_all.py` 把 5 个大模块 timeout 从硬编码 300s 放宽到 900s (`LARGE_MODULE_TIMEOUTS` dict: pllu_cluster / pllu_cluster_extended / pllu_unit / pllu_unit_extended / sim_top_extended), argparse 新增 `--timeout` / `--large-timeout` 允许覆盖默认。脚本本已串行 (无并发逻辑), 真正 CPU 争抢来自外部 pythia fullsim, 所以方向 A/B 无意义, 方向 C (timeout 放宽) 贴近根因。`--help` + 语法验证 OK, 完整回归待 Step 100 fullsim 完成后单独跑。详见 `devlog/findings/step101-rt-reg-timeout-fix.md`。
- **Step 99: RT-FFN-5 PlluUnit 单元级 H3 排除** — 新 `test_ffn_silu_mul_writeback_saturation_repro` 精确复现 Step 95 fullsim pc=992..1027 SiLU 分解指令流 (4 chunk backup + SET_LUT/LUT_EXEC + 4 chunk VEC_MUL + 4 chunk copy-back), LUT 通过 debug port 预置 slot 1891, 输入与 Python sim baseline 一致。**Verilator + Icarus 各 50/50 PASS** (原 49+1, 无回归), RTL SiLU 输出 max|diff|=0.001 vs numpy ref, **未出现 0x3C00×8 饱和**。PlluUnit 内部单元级 (VEC_MUL writeback / MUX / Sequencer / L1 slot 仲裁) 全部正确。H3 单元级排除, 根因必在 64-PLLU + DMA + L2 + barrier 组合。下一步 RT-FFN-6 方向 A (fullsim pc=1008..1028 细粒度 probe) 或 B (PlluCluster 压力)。详见 `devlog/findings/step99-rt-ffn-5-pllu-reproduction.md`。
- **Step 98: FFN-TEMPLATE-1 修复 (关闭)** — onnx_importer.py 加架构检测按 initializer 命名分流 SwiGLU vs GELU (gate_proj/up_proj → SwiGLU; fc1/fc2/dense_h_to_4h/dense_4h_to_h → GELU), 兜底 SwiGLU。无需新增 PlluHigh Op (`ActivationOp(func_name="gelu")` 已存在, `_lower_activation` + `lut_gen.py` 已注册 gelu 激活表)。11 个 TDD 测试 RED→GREEN, onnx_importer 27/27 + 全编译器 1085 passed 零失败。**重要重估**: pythia-70m 走 `linalg_to_pllu_high.py::parallel_gpt_neox` 路径不经 onnx_importer, **对 Step 93 max_diff=7.29 无影响**。详见 `devlog/findings/step98-ffn-template-1-fix.md`。
- **Step 97: RT-FFN-4 假设排除 + SwiGLU 模板异常发现** — Python sim baseline (`sim/test/test_ffn_silu_mul.py` 3 tests PASS) 严格复现 pc=992..1027 指令序列, 输出与 Step 95 ref bit-exact 一致。5 个假设里 H1/H2/H4/H5 全排除 (SiLU LUT 非饱和 / Fp16Ops 无 1.0 clip 路径 / 编译器 lowering 正确 / probe 位置无误); **H3 writeback 竞争 / MUX 错误**最可能, 0x3C00×8 恒定 pattern 类 Step 74 VecFp32 WRITE 漏检 seqGrant。需 PlluUnit cocotb 驱动复现 (RT-FFN-5)。**副产品发现 FFN-TEMPLATE-1** (P2): onnx_importer 无条件生成 SwiGLU 但 pythia 应走 GELU+fc1/fc2, 可能是 max_diff=7.29 的主要放大源。详见 `devlog/findings/step97-rt-ffn-4-silu-mul-saturation.md`。
- **Step 95: RT-FFN-1 FFN probe + fullsim (定位首次发散 pc=713)** — 反汇编 pc=710..1088 后选 11 个 probe (post-attn + residual / RMSNorm2 三阶段 / FFN-gate-up / SiLU*up / FFN-down / final writeback), 跑一次完整 fullsim (4:41h / cycle 595k / HALT / PASS / max_diff=7.29 与 Step 93 一致)。关键发现: **pc=713 已发散** (L1[0] RTL vs ref 都小但不同), 首次发散点在 pc=300..713 attention 后半盲区 (RT-FFN-2); **pc=942 scratch=276 vs 30.14 (~9×)** post-RMSNorm2 global SUM 放大 (RT-FFN-3); **pc=1028 L1[R12=3*16] 全 1.0** SiLU*up 饱和 (RT-FFN-4)。Step 94 narrow_stall=400k **零误报** — Step 94 方向 C 修复经实跑验证。RT-FFN-1 关闭。详见 `devlog/findings/step95-rt-ffn-1-probe-results.md`。
- **Step 94: narrow-loop stuck 检测 subroutine 锁死修复 (TDD)** — Step 92 用 `max_pc_seen` 作 liveness, 但遇到 CALL subroutine (pc=1215+) 后主程序合法 tight loop (pc<1215) 无法刷新 → Step 93 误报。方向 C 修复: 改用 `barrier_service.release_count` 推进作 cluster 级 liveness 信号 (barrier = 64 PLLU 同步事件, 推进即前进), 不依赖程序布局。阈值 `narrow_stall_window=400000` (从 Step 93 禁用值 5000000 恢复, = Step 93 实测最长 bar_rel 无推进段 200k 的 2×)。抽 `check_narrow_stall_legacy/new` 纯函数, 6 单元测试 PASS (legacy 复现误报、new 不误报、真死锁仍检出)。详见 `devlog/findings/step94-narrow-stall-subroutine-bug-fix.md`。
- **Step 93: pythia-70m 1-layer fullsim HALT + max_diff 取值** — wall **4:41h** (16894s), cycle 595000 natural HALT @ pc=1089, bar_rel=17。**layer 0 max_diff = 7.2871** (mean 0.533, 512/512 lane mismatch), 对比 Step 78 基线 5.3379 **反增 +36.5%** — Step 90 ref 对齐让数字有意义但不减 RTL 误差, Step 78 的 5.34 是 "ref 错位 + RTL 累积误差" 巧合抵消。所有历史探针 (pc=247/1219/concat/scratch) 维持 Step 85/91 bit-exact。RT-FIXTURE-1 关闭, 新阻塞 RT-FFN-1 (FFN + residual 路径 pc=710..1050 盲区)。Step 92 narrow_stall_window 被永久禁用 (subroutine 池 pc=1215 锁死 max_pc_seen bug, 后续可改), stuck_window=200000 兜底保留。详见 `devlog/findings/step93-fullsim-1layer-halt-max-diff.md`。
- **Step 92: RT-HALT-1 诊断 + cocotb probe 加强 (关闭 RT-HALT-1)** — 反编译 `iram.bin` 确认 pc=953-969 是 FFN-down K-tile 硬件循环 (`LOOP_START imm=4`, 64 PLLU × 32 lane / 8-lane-MAC = 4 K-tiles, 每 iter 2 次 L2→L1 DMA + MAC + L2_STORE, L2Bridge.arb 串行化 ~75-100k cycle), 唯一 HALT 在 pc=1089。非 bug, Step 91 的 2:25h kill 其实只跑到 pc=964 — 真正阻塞是 **RT-FULL-9 fullsim 速度** (~84 cycles/sec × 325k+ cycle 单层 = 1h+)。`test_model_rtl.py::wait_all_halted` 增强: 窄循环 stuck 检测 (`max(PC)-min(PC)≤32` 且 `max_pc_seen` 150k cycle 无推进 → raise) + max_pc 进度 + `RT_HALT_DEBUG=1` 详细 dump (+92/-10 行)。RT-HALT-1 关闭, RT-FULL-9 升为重点。详见 `devlog/findings/step92-rt-halt-1-fix.md`。
- **Step 91: fullsim 1-layer smoke (Step 90 runtime 验证 pending)** — wall 2:25h kill (接近 2:30h 预算)。14 个 barrier 全释放 (rel#14 @ cycle 225009, 与 Step 85 bit-exact 同位置, 证明 Step 90 未改 RTL workload), 但 rel#14 后 75k+ cycle PLLU 仍不 halt, `wait_all_halted` 未返回, **layer 0 max_diff 未取到**。探针数据与 Step 85 post-fix 完全一致 (pc=1219 packed sum bit-exact 9e-5, pc=247 pre-Q OK, attention nonzero 480/512)。发现新 P2 RT-HALT-1。Step 90 是否大突破仍悬, 需 FFN 路径 probe + 加速后重测。详见 `devlog/findings/step91-fullsim-1layer-after-fixture-fix.md`。
- **Step 90: RT-FIXTURE-1 静态修复** — `prepare_rtl_fixture.py` per-layer ref capture 从 `pos_idx == len-1` 改为 `pos_idx == 0`, 与 RTL init_tile (R2=0, 空 KV cache) 对齐。Python ref 侧原在 KV cache 已填 pos 0..N-2 的状态捕获, 导致 hidden state 比对失准 — 可能是 Step 78 起 max_diff=5.34 长期不变的主因。Step 69/70 早已记录此错位。Runtime 验证 (Step 91 fullsim 1-layer smoke) pending。详见 `devlog/findings/step90-rt-fixture-1-investigation.md`。
- **Step 89: RT-TEST-1 修复** — `_debug_read_l1_word32` (`test_pllu_unit.py:1549`) 根因非"地址自增", 而是采样时序 race: L1Sram.mem.readSync 只在 slot 7 命中的下一拍送上 sramRdData, slot 1+ 默认 sramAddr=0 覆写为 mem[0] 残留 (读 word 0 时残留 = 正确值, 掩盖 bug)。修 cocotb helper 推进到 slotCounter==7 再等 1 拍采样 + 新增 3 个回归 case。Icarus test_pllu_unit 49/49, Python sim 1816 passed。详见 `devlog/findings/step89-rt-test-1-fix.md`。
- **Step 88: RT-ICARUS-XINIT 修复** — Icarus 'X' 初值导致 ~29 case 在 `to_unsigned()` 抛 ValueError, 全 T 类 (测试侧), 无 R 类。`test_reduce_unit(_extended)::reset_reduce` 补驱动; `test_l1_sram::debug_read_128` 加 `_safe_unsigned_bits` X→0 掩蔽。Icarus 15/15 + 16/16 + 13/13 全绿, Verilator 同步无回归。test_dma_controller 的 Icarus-only case 被 Step 87 顺带覆盖。详见 `devlog/findings/step88-rt-icarus-xinit-fix.md`。
- **Step 87: RT-REG-SHARED 修复** — 跨 Verilator + Icarus 共享回归 11/11 case RED → GREEN, 全 C 类 (测试未同步 RTL 演进): BarrierTree self-reset, DmaRequestArbiter reqPulse, DmaController 外部 baseAddr API 改动, Sequencer L2_LOAD_V 两阶段 stall, PlluL2Bridge readGrantPending 额外 clock。5 模块 67 tests 双仿真 100% PASS。无 B 类 RTL bug。详见 `devlog/findings/step87-rt-reg-shared-fix.md`。
- **Step 86: RT-TESTPORT-1 修复** — `test_l1_sram_extended.py::reset_dut()` 从过期 `io_dbgRdAddr` 改为当前契约 `io_dbgAddr` + `io_dbgWrReq` + `io_dbgWrData` (4 行)。Verilator + Icarus 从 0/8 → 8/8 PASS, P1 清除。详见 `devlog/findings/step86-rt-testport-1-fix.md`。
- **Step 85: Icarus 全量回归 + pythia-70m bank sectored 冒烟** — Icarus `run_cocotb_all.py --sim icarus` 跑 81 模块/737 tests, **72/81 模块 PASS, 688/737 tests PASS**; Verilator 对照后分类出 P1 `RT-TESTPORT-1` + P2 `RT-ICARUS-XINIT` / `RT-REG-SHARED` / `RT-REG-TIMEOUT` + P3 `RT-VENV-DOC`。pythia-70m 1-layer 冒烟跑到 250k cycle / 14 barrier 时手动 kill (单层需 >2h), 所有探针 bit-exact 与 Step 82 post-RNE-fix 一致, **bank sectored 修复未引入回归**; 意外发现 attention concat nonzero 312/512 → **480/512** (Step 79-83 修复叠加的正向效应)。详见 `devlog/findings/step85-icarus-regression-and-pythia-sectored.md`。
- **Step 84: `test_multiple_lut_ops_get_distinct_addresses` 修复** — pre-existing bug (Step 83 暴露)。根因: 测试文件漏 import `RmsNormOp` + `RmsNormOp.build()` 未传必填参数。修复: `compiler/tests/pytest/test_l1_allocation_extended.py` 补 import + 参数 `hidden_dim=896, eps=1e-5, num_pllus=64`。`RmsNormOp` dialect / 注册 / l1_allocation pass 均正常, 无需新增 Op。编译器 1059 passed, sim 1816 passed, 无回归。详见 `devlog/findings/step84-rmsnormop-nameerror-fix.md`。
- **Step 83a: RT-FULL-16 调查 — cocotb 探针采样 artifact (非 bug, 关闭)** — pc=235 post-LayerNorm L1[0] 偏差根因定位为探针时序: 8/8 lane bit-exact 满足 `RTL = ref − bias`, 说明读到 gamma MUL 后、beta VEC_ADD writeback 前的中间值; L1-PROBE 确认 `mem[0]` 在 pc=236 stall 期间才写回; pc=247 pre-q final dump 与 ref 完全一致。无需改 RTL/编译器/sim, 只需推迟探针或删 pc=235 trace 点。详见 `devlog/findings/step83-rt-full-16-investigation.md`。
- **Step 83b: cocotb L2 bank 地址 sectored 修正 (TDD)** — Step 81 发现的 P2 bug (interleaved `% 32` vs RTL sectored `(word_idx>>14)&0x1F`) 修复。新增 `test/cocotb_tests/l2_bank_addressing.py` 共享纯函数 + 21 个 Python 单元测试; `test_model_rtl.py` 的 `_write_l2` / `_write_l2_block` / `_read_l2_bytes` 切换到 sectored。Python 回归 1784 passed, 40 skipped; bank 单测 21/21。pythia-70m 现有 cocotb 通过不受影响 (数据 <256KB 两种译码行为等价)。详见 `devlog/findings/step83-cocotb-bank-sectored-fix.md`。
- **Step 82: RT-FULL-15 Phase 4 完成** — Fp16Ops IEEE 754 RNE 修复. 重写 `fp32_to_fp16` / `fp32_add` / `fp32_mul` + 新增 `fp32NormalizedToSubnormal` 辅助函数. 关键指标 bit-exact match: pc=144 R11 从 1441 → **1517** (match ref), pc=1219 packed_scalar 64 lanes diff **0/64** (从 45/64), packed sum RTL=ref=0.000090. cocotb Fp16Ops 单元 20/20 + 下游 186/186 全 pass + 零 golden 更新. Python sim 1795/1795 pass. 详见 `devlog/findings/step82-fp32-rne-fix.md`.
- **Step 81: RT-FULL-15 Phase 3** — pc=143/1198/1219 探针 + 修正 cocotb L2 probe bank 地址 (sectored: `(word_idx>>14)&0x1F`) 定位根因为 `Fp16Ops.fp32_add` 舍入缺 R/S sticky，45/64 PLLU 本地 sum 差 1-2 ulp，累加 ratio=0.9499。排除 L2 路径丢写/读取错误。发现 history `_write_l2` 与 `_read_l2_bytes` 都用 interleaved bank 译码（% 32），与 RTL sectored 不一致（历史只有 pllu0=bank0/word0 恰好 match 掩盖问题）。
- **Step 80: RT-FULL-15 Phase 2** — pc=130/144/150/182 + scratch 区探针定位根因: global SUM(x²) L2 归约丢失 ~5%（pc=144 R11 ratio=0.9499）; global MAX 路径 MATCH 排除 prescale 候选；rsqrt 下游 ratio 1.0263 与 Phase 1 的 1.0261 完全一致，排除 FP16 exp 归一化。
- **Step 79: RT-FULL-15 Phase 1** — 定位首次发散 pc=225 + 常数比例 1.0261 = sqrt(20/19)。已排除 LUT 算法本身 (RTL FP32→FP16 trunc vs sim 全 FP32: max 0.1%), CMP_R/loop/inv_range。根因收窄到 RMSNorm global sum(x²) reduce 或 FP16 exp 归一化。
- **Step 78: RT-FULL-12b fullSim 验证** — FP32 管线修复 VERIFIED (scratch nz 0→24/32, concat nz 11/64→312/512), cocotb fullsim 595k cycles/17 barriers PASS。但 hidden state max_diff=5.3379 未变, 根因归类为新 P1 RT-FULL-15 (早期 pc=247 L1[0] 2% 偏差)。
- **Step 77: RT-FULL-12b REDUCE FP32 实施** — ReduceUnit 新增 inputFp32/outputFp32/in_data_hi/result_fp32 端口 + FP32 MAX/MIN 树; PlluUnit FSM 扩展 READ_HI + WRITE_BACK; SeqInterfaces/Sequencer skipRegWrite guard。cocotb PlluUnit 46/46 PASS (含 8 个 FP32 新测试), Python sim 1795 passed。
- **Step 76: RT-FULL-14 fullSim 验证 PASS** — KV STORE SWAP_BUFFER 修复已生效: V DMA nz=8/8, concat 从 0/64→11/64。残余偏差 (max_diff=5.34) 归因于 RT-FULL-12b。
- **Step 75: RT-FULL-13/14 验证 + KV STORE 双缓冲修复** — cocotb 44/44 PASS。编译器修复 `_lower_kv_store` DMA 前后插入 SWAP_BUFFER。
- **Step 74: RT-FULL-13 根因修复** — VecFp32 WRITE 状态机漏检 seqGrant，DMA 抢占 slot 6 导致 FP32 结果丢失。修复 PlluUnit.scala + 新增 3 个 PLLU 级 FP32 管线测试。sim 1795 passed。
- **Step 73b: RT-FULL-12 fullSim 验证 PASS** — VEC (0,1) 修复在 64-PLLU fullSim 生效，attention 内部数据非零，RTL 与 Python sim 参考值接近。发现新阻塞 RT-FULL-13。
- **Step 73a: LUT header / VEC mask 修复** — sim 测试 1792 passed (原 15 failed)。SET_LUT header 12B 对齐 + VEC mask=0=0xFF 语义修正。
- Python 非模型全量: 1795 passed, 40 skipped
- 模型 E2E 回归: 7 passed
- RTL cocotb 双仿真: ~~Verilator 81/81, Icarus 81/81~~ **过期** — Step 85 实测 Verilator 69/81 (含 4 个并行 timeout), Icarus 72/81, 详见 Step 85 findings
- TinyLlama raw short prompt: "Hello"→",", "largest planet:"→"Jup", CPU 对齐
- Step 40–72 详情见 DONE.md

## 下一步

1. **RT-FFN-2 (P1 主线)**: 再跑 fullsim (4-5h), 加 pc=300..713 区间 5-8 个 probe (attention value MAC / O-proj / residual / pre-RMSNorm2), 定位首次发散点。
2. **RT-FFN-4** 可独立在 tiny-4 小 workload 复现 pc=1028 全 1.0 饱和, 不依赖 fullsim, 可并行子代理处理。
3. RT-REG-TIMEOUT (infra 小改): `run_cocotb_all.py` 控制并发或调 timeout。
4. 大工程 OI-RTL-1 / RT-FULL-8 / RT-FULL-9 选型待拍板。
