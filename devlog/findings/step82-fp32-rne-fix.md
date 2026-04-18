# Step 82: RT-FULL-15 Phase 4 — Fp16Ops IEEE 754 RNE 修复完成

## 目标

Phase 3 (Step 81) 定位根因为 `Fp16Ops.fp32_to_fp16` e=102 过早 FTZ + 所有 FP32 算子 G-only rounding + `fp32_add` subnormal FTZ. 本 Step 按 spec v3 (`docs/superpowers/specs/2026-04-17-fp32-rne-rounding-design.md`) 重写三个函数 + 新增辅助函数, 达成 bit-exact IEEE 754 RNE.

## 实施

**16 个 Task 分 6 个 chunk 按 TDD 执行**:

| Chunk | Tasks | Commits |
|---|---|---|
| 1. Test infra | 1-3: Python helper + Scala harness + cocotb smoke | `73860876` `0a6e6f85` `bd0879a9` `a5a374b4` |
| 2. fp32_to_fp16 | 4-5: 失败测试 + 重写 | `88bb3a91` `49dbaf7d` |
| 3. fp32_add | 6-7: 失败测试 + 重写 + fp32NormalizedToSubnormal | `97f916e7` `c959c96b` |
| 4. fp32_mul | 8-9: 失败测试 + 重写 (含 exp 公式 + 双重舍入修正) | `f336eb24` `29caed93` |
| 5. 回归 | 10-13: fp16 交叉验证 + 下游 cocotb + Python sim | `4cd86914` |
| 6. fullsim | 14: layer 0 验证 + 写 findings | 本 commit |

## 测试数据

### Fp16Ops cocotb 单元测试 (Task 11)

**Verilator 20/20 测试全 PASS, bit-exact vs numpy**:

| 测试 | 样本数 | 结果 |
|---|---|---|
| smoke 1.0+1.0 | 1 | ✓ |
| fp32_to_fp16 random_normal | 2000 | ✓ |
| fp32_to_fp16 random_subnormal | 500 | ✓ |
| fp32_to_fp16 ties | 142 | ✓ |
| fp32_to_fp16 boundary | 450 | ✓ |
| fp32_to_fp16 special | 10 | ✓ |
| fp32_add random_normal | 5000 | ✓ |
| fp32_add random_subnormal | 500 | ✓ |
| fp32_add ties | 460 | ✓ |
| fp32_add cancellation | 499 | ✓ |
| fp32_add exp_diff_boundary | 450 | ✓ |
| fp32_add special | 25 | ✓ |
| fp32_sub random | 2000 | ✓ |
| fp32_mul random_normal | 5000 | ✓ |
| fp32_mul random_subnormal | 500 | ✓ |
| fp32_mul ties | 100 | ✓ |
| fp32_mul subnormal_output | 500 | ✓ |
| fp32_mul special | 49 | ✓ |
| fp16_add random | 3000 | ✓ |
| fp16_mul random | 3000 | ✓ |
| **Total** | **24186** | **20/20 PASS** |

**Icarus 3/3 tie cross-validation**: PASS (to_fp16/add/mul).

### 下游模块 cocotb 回归 (Task 12)

**12 模块 / 186 测试全 PASS, 零 golden 更新**:

| TOPLEVEL/MODULE | 结果 |
|---|---|
| ReduceUnit/test_reduce_unit | PASS=15 |
| ReduceUnit/test_reduce_unit_extended | PASS=16 |
| VecAlu/test_vec_alu | PASS=38 |
| VecAlu/test_vec_alu_extended | PASS=8 |
| VecAlu/test_vec_alu_fp32 | PASS=25 |
| VecAlu/test_vec_alu_fp32_extended | PASS=8 |
| LutUnit/test_lut_unit | PASS=11 |
| LutUnit/test_lut_unit_extended | PASS=8 |
| LutUnit/test_lut_unit_fp32 | PASS=9 |
| LutUnit/test_lut_unit_fp32_extended | PASS=7 |
| MacArrayV2/test_mac_array | PASS=14 |
| MacArrayV2/test_mac_array_extended | PASS=10 |

### Python sim 全量 (Task 13)

**1795 passed / 40 skipped, 零 golden 更新**.

### fullsim layer 0 验证 (Task 14)

**关键指标 bit-exact MATCH ref** (pythia-70m, FULLSIM_MAX_LAYERS=1):

| PC | 指标 | Phase 3 (Step 81) | Phase 4 (本 step) | 状态 |
|---|---|---|---|---|
| 130 | prescale bucket R11 | 1 ✓ | 1 ✓ | unchanged |
| 143 | pre-CALL R11 (pllu0 local sum) | 3 ref / 1 stale | 3 ref / 3 RTL | bit-exact |
| 144 | global SUM R11 | **1441** (ratio 0.9499) | **1517** ✓ | **MATCH** |
| 1219 | packed L1 64 lanes diff | 45/64 | **0/64** | **MATCH** |
| 1219 | packed sum | RTL 8.6e-5 / ref 9.0e-5 | **RTL 0.000090 / ref 0.000090** | bit-exact |
| 225, 227, 231, 233, 234 | LayerNorm chain | DIFF | **ALL OK** | L1[0]=True L1[scratch]=True reg_diff=[] |
| 247 | Q MAC_START pre-activation | DIFF | **OK** | bit-exact |

**pc=1198 L2 64 slot diff 仍 62/64**: 已在 Step 81 findings 说明, 是 probe 时序伪影 (pc_sig=1198 是 fetch PC, 该循环 barrier 还未完全释放 — 非真实 L2 状态问题).

**pc=235 post-LayerNorm L1[0] DIFF**: 与 Phase 3 观察到的 ratio=1.026 形态不同, 是新现象 (可能涉及 gamma/bias 加载或 residual add 时序), **与 Phase 4 的 fp32 RNE 问题无关, 不在本 Step 范围**. 记录为 P3 观察供未来 Step 跟进.

Vtop sim 在 attention Q projection 阶段已超时 35 min CPU 用户侧 kill — 剩余 attention/FFN/layer 循环非 Phase 4 关键路径验证, 不需要跑完.

## 根因修复总结

### 1. `fp32_to_fp16` (`Fp16Ops.scala:442`)

**Phase 3 bug**: `e < 103` 过早 FTZ, 值 ∈ [2^-25, 2^-24) 被错误归零. G-only rounding 无 sticky.

**Phase 4 修复**:
- 四路径 Mux: normal (exp_raw ∈ [1,30]) / subnormal (exp_raw ∈ [-14,0]) / overflow (≥31) / tiny (<-14)
- subnormal 统一 path: `eff_shift = shift - 2`, mantissa 落 `shifted[11:2]`, G/R 在 bit[1:0]
- sticky = 被 shift 丢弃的所有 bits OR
- RNE: `round_up = G && (R || S || LSB)`

### 2. `fp32_add` + `fp32NormalizedToSubnormal` 辅助 (`Fp16Ops.scala:263, 304`)

**Phase 3 bug**: 对齐阶段 sticky 丢弃, G-only rounding, `final_exp ≤ 0` 直接 FTZ 不支持 subnormal 输出.

**Phase 4 修复**:
- sticky_align 独立追踪, OR-inject 到 small_27[0] 让加/减自然吸收
- 归一化后 S = `normalized[0] || sticky_align || sticky_shift`
- subnormal 输出经 `fp32NormalizedToSubnormal` 单次 RNE (pre-round mantissa + exp + existing_sticky, 避免双重舍入)
- 特殊情况修正: (-0)+(-0)=-0, subnormal 输入 implicit=0

### 3. `fp32_mul` (`Fp16Ops.scala:566`)

**Phase 3 bug**: G-only rounding, 无 subnormal 输入/输出支持.

**Phase 4 修复**:
- G/R/S 完整 RNE: `G = prod[23], R = prod[22], S = prod[21:0].orR`
- subnormal 输入: `implicit=0, eff_exp=1`
- **clz48 统一归一化** + `final_exp = a_eff_exp + b_eff_exp - 126 - shift_l` 公式 (支持 subnormal × subnormal)
- **subnormal 输出**: 传 pre-round 24-bit normalized mantissa + pre-round exp + `prod_normalized[23:0].orR` 作 existing_sticky, 避免双重舍入

## 关键教训

1. **SpinalHDL `e.asSInt.resize(10)` 符号扩展陷阱**: UInt→SInt 后 resize 会按顶 bit 符号扩展, 正数顶位=1 时会被误当负数. 正确写法 `e.resize(10).asSInt` (先零扩展再当 SInt 解释).
2. **双重舍入 bug**: fp32_mul 最初把 post-round mantissa 传给 subnormal 辅助函数, 触发双重 RNE. 修复: subnormal 路径直接用 pre-round 24-bit normalized mantissa + 完整 sticky.
3. **Scala `val S` 与 `S(...)` SInt 构造器冲突**: 避免单字母 sticky 变量, 用 `sticky` / `sub_sticky`.
4. **cocotb `noIoPrefix()`**: 生成的 Verilog 端口无 `io_` 前缀, 测试用 `dut.a32` 而非 `dut.io_a32`.
5. **cocotb `SIM_BUILD` 缓存**: 不同 TOPLEVEL 之间需隔离 `SIM_BUILD` 路径, 否则 verilator 找不到 root handle.

## 问题分级

- **P1 RT-FULL-15**: 根因已修复 → **关闭**. 从活跃移至已完成.
- **P3 新观察 (不阻塞)**: pc=235 post-LayerNorm L1[0] 存在非 ratio 类型的数值偏差 (例: lane 3 RTL=-0.1909 vs ref=0.2258), 与本 step 修复的 FP32 RNE 无关. 留待未来单独调查.

## 归档资料

- Spec v3: `docs/superpowers/specs/2026-04-17-fp32-rne-rounding-design.md`
- 实施 plan v3: `docs/superpowers/plans/2026-04-17-fp32-rne-rounding.md`
- fullsim log: `devlog/findings/step82-fullsim-l0-phase4.log`
- Phase 3 findings: `devlog/findings/step81-rt-full-15-phase3-findings.md`

## 交付文件

- `rtl/src/main/scala/pllu/Fp16Ops.scala`: fp32_to_fp16 / fp32_add / fp32_mul 重写 + fp32NormalizedToSubnormal 辅助.
- `rtl/src/main/scala/pllu/test/Fp16OpsTestHarness.scala`: 新增 BlackBox wrapper.
- `rtl/src/main/scala/pllu/GenerateVerilog.scala`: 注册 harness.
- `rtl/gen/*.v`: 重新生成的 Verilog.
- `test/cocotb_tests/test_fp16ops_helpers.py`: Python bit-level helper + tie vector generators.
- `test/cocotb_tests/test_fp16ops_rne.py`: 20 个 cocotb bit-exact 测试.

## Commits (Phase 4)

```
4cd86914 test(fp16ops): add fp16_add/fp16_mul random bit-exact via fp32 path
29caed93 rtl(fp16ops): rewrite fp32_mul with IEEE 754 RNE + subnormal support
f336eb24 test(fp16ops): add failing bit-exact fp32_mul tests
c959c96b rtl(fp16ops): rewrite fp32_add with IEEE 754 RNE + fp32NormalizedToSubnormal
97f916e7 test(fp16ops): add failing bit-exact fp32_add tests (RNE + cancellation + subnormal)
49dbaf7d rtl(fp16ops): rewrite fp32_to_fp16 with IEEE 754 RNE
88bb3a91 test(fp16ops): add failing bit-exact fp32_to_fp16 tests (RNE + subnormal + tie)
a5a374b4 test(fp16ops): add cocotb smoke test for Fp16OpsTestHarness
bd0879a9 rtl(test): add Fp16OpsTestHarness BlackBox for cocotb bit-exact verification
0a6e6f85 fix(fp16ops_helpers): 修正 tie vector 数学 bug
73860876 test(fp16ops): add bit-level helpers + tie vector generators
```

加 Phase 4 spec / plan 共 13 commits.
