# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。基线: 编译器/仿真主线稳定绿态, tiny-4 RTL PASS, fullSim 6 层执行完整。

## 活跃问题

### P1 — 当前阻塞

(无 — RT-FULL-15 Phase 4 已修复, 见 Step 82)

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成
- RT-FULL-8: per-layer driver 下沉到 RISC-V 固件
- RT-FULL-9: fullSim 仿真速度慢 (~84 cycles/sec)
- RT-FIXTURE-1: prepare_rtl_fixture.py pos_idx=4 vs RTL pos=0 不对齐待确认
- RT-TEST-1: `_debug_read_l1_word32` 读 128-bit L1 word 高位字节时地址自增 bug

### P3 — 观察

- R13-R15 loop counter ABI: Python sim LOOP_START 写回 regfile, RTL 用 SeqLoopStack 不写, 比对工具有噪音
- R14 不一致 (RTL=32768 ref=491520): LOOP_START ABI 差异, 与 hidden state 误差无关

## 已完成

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
- RTL cocotb 双仿真: Verilator 81/81, Icarus 81/81
- TinyLlama raw short prompt: "Hello"→",", "largest planet:"→"Jup", CPU 对齐
- Step 40–72 详情见 DONE.md

## 下一步

1. Step 83a/b/84 入库 (4 个新 findings + `l2_bank_addressing` 共享模块 + 21 个 bank 单测 + `test_model_rtl.py` / `test_l1_allocation_extended.py` 修改)。
2. 全量 cocotb 双仿真回归 (已完成 Verilator, Icarus 只跑了 3 个 tie 测试, 可扩到全量); bank sectored 修复后建议跑一次 pythia-70m fullsim 回归确认无回退。
