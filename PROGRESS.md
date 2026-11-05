# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证 — token 输出正确性达成 (sim 4 架构 strict argmax match HF, sim 跑出 token 与 CPU 一致). 大工程开启就绪.

## 活跃问题

### P2 — 长期任务

- **RT-RTL-FP16**: RTL fullsim vs sim ref max_diff=3.50 数值精度残留. root cause 锁定 (pc=234 LN1 bias ADD RTL 用 stale γ, DMA β commit 比 sequencer mem.readSync 慢 1 cycle). Step 155 Sequencer RAW check 框架 in place 但未 trigger 修复. 不影响 token 输出正确性. 长期方向: cocotb probe debug RAW check 实际行为 / mem readSync forward DMA write data, ~1-2d 工程.
- **RT-FFN-2/3/4**: max_diff 7.29 → 3.50 (Step 146 减半). 同 RT-RTL-FP16 一同长期任务化.

### P3 — 观察

- R13-R15 loop counter ABI: Python sim LOOP_START 写回 regfile, RTL 用 SeqLoopStack 不写, 比对工具噪音
- R14 不一致 (RTL=32768 ref=491520): LOOP_START ABI 差异, 与 hidden state 误差无关
- RT-VENV-DOC: `.venv311` 无 cocotb, fullsim 必须系统 3.10

## 当前绿态

- sim/test/ **1825 passed**, 40 skipped, 0 regressions
- compiler/tests/pytest/ **1121 passed**, 0 failed (`-m "not e2e"`), 33 skipped
- RTL cocotb 单模块全 PASS (Sequencer 28/28 双仿真 / DmaController 19/19 / L1Sram 13/13 / VecAlu / MacArrayV2 / SeqRegFile / PlluUnit)
- 开发环境已容器化: `docker/versions.toml` (版本锁定) + `docker/Dockerfile` (可复现镜像), 镜像 `pllu-chip:env-20261105`
- fullsim cocotb test_pythia_70m_single_token PASS (~50min, max_diff=3.50 stable)
- 4 个 attention 架构 strict argmax match HF (Pythia/SmolLM2/Qwen/TinyLlama)
- e2e_model_regression 5/6 PASS (cos>0.95 + top-5 contains)
- e2e token 实测正确: SmolLM2 'Paris' ✓, Qwen '2' ✓

## 下一步 (推荐, BUG 已基本清零)

### 大工程开启 (推荐选 1-2 个并行)

1. **OI-RTL-1: DDR PHY CDC 集成** — 真实存储集成, 流片前必做
2. **RT-FULL-8: per-layer driver 下沉到 RISC-V 固件** — SoC 自主推理流程
3. **RT-FULL-9: fullSim 仿真速度** — 84 cycles/sec → 1000+, 提升调试效率

### P2 长期任务

- **RT-RTL-FP16 + RT-FFN-2/3/4**: cocotb probe debug Step 155 RAW check 实际 trigger 行为 / mem readSync forward DMA write data (~1-2d). 不影响 token 输出, 优先级低.
