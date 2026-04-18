# Step 83: RT-FULL-16 (P3 观察) 调查 — pc=235 post-LayerNorm L1[0] DIFF

## Background

Step 82 (RT-FULL-15 Phase 4) 修复 Fp16Ops IEEE 754 RNE 后, fullsim layer 0 绝大多数
trace 点恢复 bit-exact match ref. 但 `pc=235` 的 `L1[0]` 探针仍然 DIFF:

```
L1[0] RTL = [0.2015, -0.2478, -0.0367, -0.1909, 0.9741, -0.145, -0.0586, -0.0874]
L1[0] ref = [0.2776, -0.2484, -0.0739, 0.2258, 0.9204,  0.057, -0.0197,  0.0956]
```

PROGRESS.md 把该项列为 RT-FULL-16 (P3 观察, 非阻塞), 与 FP32 RNE 根因无关. 本 step
在 **只读** 模式下定位其根因.

## Method

1. 阅读 step79/80/81/82 findings 与 step82 fullsim log
   (`devlog/findings/step82-fullsim-l0-phase4.log`).
2. 静态分析编译器 LayerNorm lowering 路径
   (`compiler/python/pllu_compiler/passes/op_lowering.py` `_lower_rms_norm` +
   `_lower_layer_norm`) 与 cocotb probe 实现
   (`test/cocotb_tests/test_model_rtl.py` `_multi_pc_trace_probe` /
   `_do_input_refresh` / `_l1_mem0_probe`).
3. 对比 pc=231/233/234/235/236/237 时 `raw_phys_word_2320`, `L1[0]`, L1-PROBE
   `mem[0]` 变化轨迹, 与 `pre-q` 最终 dump 交叉验证.
4. **不运行** cocotb fullsim (参考 P2 RT-FULL-9, Verilator 约 84 cycles/s).

## Findings

### 指令上下文 (pc=231..236)

`_lower_rms_norm` 结束后, 若 op 是 `LayerNormOp` 且 `has_bias=True`,
`_lower_layer_norm` 追加 beta 加法 block (op_lowering.py:1755-1771):

```
LoadL1Op.build(7, 3, beta_slot)       # pc≈228: R7 = beta DRAM offset
LoadImmOp.build(4, scratch_slot)       # pc≈229: R4 = 0x110 (scratch logical slot)
DmaReqOp.build(7, 4, dma_imm)          # pc≈230: DMA beta DRAM→L1[scratch]
DmaWaitOp.build()                      # pc≈231
LoadImmOp.build(12, beta_compute_slot) # pc=232: R12 = _dma_visible_slot(0x110) = 0x910 = 2320
VecOpOp.build(5, 5, 12, add(8))        # pc=234: L1[0] += L1[R12]    ← 关键指令
# 紧接 pc=235 是 BARRIER (trace 标签 "post_layernorm_add")
```

TRACE_PCS (`scripts/dump_python_sim_q_mac.py:41-52`) 标签中 "pre_dma_gamma"/"post_dma_gamma"
的命名误导: 实际这段 block 是 **LayerNorm beta (bias) 的 DMA + ADD**, 不是 gamma.
gamma MUL 在 `_lower_rms_norm` 尾部 (pc≈219-230 期间) 完成, 该处 mem[0] 在
cycle~13568 (pc=233) 首次被 gamma MUL 写成 `0xad98ab7f...` (= 非 LayerNorm 最终值).

### RTL 时序逐点分析 (step82-fullsim-l0-phase4.log)

| 时间 (ns) | 事件 | mem[0] / raw_phys_word_2320 |
|---|---|---|
| 27094 | `trace pc=231` ab=0 R12=2320 | mem[2320]=`[0.9741,...]` gamma 值 (仍停留) |
| 27098 | `trace pc=233` ab=0 R12=2320 | mem[2320]=`[0.9741,...]` (DMA 完成前仍是 gamma) |
| 27168 | L1-PROBE: **mem[0] 由 `0x9923...` 改为 `0xad98...`** pc=233 | **gamma × rmsnorm_output** 第一次写 L1[0] |
| 27390 | `trace pc=234` | mem[2320]=`[0.076, -0.0006, ...]` bias 已 DMA 入位; L1[0] 仍 `0xad98...` |
| 27392 | `trace pc=235` | mem[2320]=bias; **L1[0] 仍 `0xad98...`** (= gamma MUL 结果, 缺 bias) |
| 27680 | L1-PROBE: **mem[0] 由 `0xad98...` 改为 `0x2e1e...`** pc=236 | **VEC ADD bias 的 writeback 在 pc=236 才落地** |
| 27874 | BARRIER rel#5 imm=0x0200 pc=236, refresh | L1[0] first8 = `[0.2776, -0.2484, ..., 0.0956]` **= ref 正确值** |
| 27880 | `trace pc=237` | L1[R8=0, +16] 正常 |
| 41414 | `pre-q` pc=247 final dump | RTL first8 = ref first8, 完全一致 |

### 代数验证 (决定性证据)

Lane-by-lane 验证 `RTL_lane_i == ref_lane_i - bias_lane_i`:

| lane | RTL      | ref      | ref − bias (bias = `raw_phys_word_2320` = pc=234 读到的值) |
|------|----------|----------|-----------------------------------------------------------|
| 0    | 0.2015   | 0.2776   | 0.2776 − 0.076  = 0.2016 ≈ RTL ✓ |
| 1    | -0.2478  | -0.2484  | -0.2484 − (-0.0006) = -0.2478 ✓ |
| 2    | -0.0367  | -0.0739  | -0.0739 − (-0.0372) = -0.0367 ✓ |
| 3    | -0.1909  | 0.2258   | 0.2258 − 0.4167 = -0.1909 ✓ |
| 4    | 0.9741   | 0.9204   | 0.9204 − (-0.0535) = 0.9739 ≈ RTL ✓ |
| 5    | -0.145   | 0.057    | 0.057 − 0.202 = -0.145 ✓ |
| 6    | -0.0586  | -0.0197  | -0.0197 − 0.0388 = -0.0585 ≈ RTL ✓ |
| 7    | -0.0874  | 0.0956   | 0.0956 − 0.183 = -0.0874 ✓ |

**所有 8 lane 的 `RTL_pc=235 = ref − bias`**. 即 pc=235 探针读到的 L1[0]
是 **gamma MUL 结果** (bias 尚未加), 而 ref (Python sim) 已经完成 bias add.

### Probe 时序 race 的物理原因

- `_multi_pc_trace_probe` 在 `pc_sig` 首次出现 235 的 `RisingEdge(clk)` 后立刻读
  `l1.mem[0]`. 采样点距离 VEC 写回 ≈ 0 cycle.
- VEC_ADD 指令流水: fetch (pc=234) → operand read → VecAlu compute (`vecAlu.io.done`
  需多 cycle) → WRITE slot 实际写 L1Sram (`vecResultLo` 经 slot 仲裁落到 L1).
  PlluUnit.scala:294/371 显示 `vecAlu.io.done` 触发 `vecResultLo/Hi` 寄存器, 随后的
  WRITE slot 才把结果写入 `l1Sram.mem`.
- 时间量化 (step82 log): pc=234@27390ns, pc=235@27392ns (+1 cycle), 但 L1-PROBE
  (每 128 cycle 采样) 捕捉到 `mem[0]` 的变化发生在 cycle~13824 ≈ 27680ns, 即
  **pc=236 stall 期间** (BARRIER 等待释放). 从 pc=235 采样点 (27392ns) 到 writeback
  (27680ns) 有 ~288ns ≈ 144 个 500MHz 时钟 — VEC 写回延迟加 BARRIER 前置的 slot
  调度足够解释.

### 已确认非真实 bug 的独立证据

1. **pc=247 pre-q dump** (27414ns 之后 refresh + 任务切换后): RTL `L1[R9=0..16]`
   first8 = `[0.2776, -0.2484, -0.0739, 0.2258, 0.9204, 0.057, -0.0197, 0.0956]`,
   与 ref 完全一致, `diff_bytes=0/16`. 说明 LayerNorm 最终结果正确.
2. **Refresh rel#5 compute_side first8** = 同一 ref 值. refresh 逻辑是
   `_do_input_refresh` 把 64 PLLU 的 `L1[0..shard]` 拼接后写到 L2
   (test_model_rtl.py:1162-1213), 读出的就是 **RTL 当下 L1 的内容**. 与 pc=247
   dump 一致, 再次确认 VEC ADD bias 成功写回.
3. **pre-q regs MATCH** + `L1 compute-side diff bytes: 1002/32768` 全部集中在
   未相关区域 (非 output/weight/activation 区), 不影响 Q MAC 输入.

### 结论

**RT-FULL-16 不是硬件/编译器 bug**. pc=235 的 L1[0] DIFF 完全是 cocotb trace 探针
采样时序问题:

- VEC ADD (LayerNorm beta) 的 indicator PC 跳到 235 时, VEC ALU pipeline 的 writeback
  尚未通过 WRITE slot 落到 L1Sram.
- `_multi_pc_trace_probe` 在该 cycle 直接读 `l1.mem[0]`, 读到 **上一条 VEC 指令
  (gamma MUL) 的结果**.
- 真实 L1[0] 在 ~1-2 cycle 后更新为正确的 `gamma*x + bias`, 被后续 BARRIER refresh
  pc=247 pre-q dump 捕获, 完全 match ref.

## Hypotheses Ranked

| 排序 | 假设 | 证据 | 反证 |
|------|------|------|------|
| **H1 (最高, 已确认)** | pc=235 探针采样时 VEC ADD writeback 尚未落 L1, 读到 gamma MUL 的旧值 | 代数: RTL = ref − bias 精确 (8/8 lane); L1-PROBE cycle~13824 pc=236 才 mem[0] 变化; pc=247 final dump match | 无 |
| H2 | LayerNorm beta DMA 到错地址导致 VEC 读到错的 bias | `raw_phys_word_2320` 在 pc=234/235 均为正确 bias 值 `[0.076, ..., 0.183]`; 代数匹配 ref − bias 说明 bias 值正确, 只是没被 add | pc=234 raw_phys_word_2320 证据直接反驳 |
| H3 | VEC ADD 写被 DMA slot 抢占 silently drop (类 step74 RT-FULL-13) | L1-PROBE 显示 mem[0] 在 pc=236 确实更新, add 最终完成 | 与 H1 互斥, refresh/pre-q 最终值正确 |
| H4 | pc=235 L1[0] 属于 "scratch 或 residual" 而非真 output (标签误标) | `_LAYOUT.output_start=0x0000` (l1_layout.py:101); `VecOpOp.build(5, 5, 12, ...)` dst=R5, R5 初值=0 | pc=247 dump `L1[R9=0+16]` 与 ref match 证明 output_start=0 正确 |
| H5 | Python sim 与 RTL bias 路径计算顺序差异 (FP16 add 顺序) | 代数差 = 纯 bias 值, 无中间舍入差异 (差值与 bias bit-exact) | 代数精确性反驳 |

## Next action

**P3 状态维持, 不修代码**. 后续若仍想让 pc=235 trace 干净通过, 建议在 **探针侧**:

1. **推迟采样**: 把 pc=235 触发条件改为 "pc 离开 235 / 进入 236" 后再读 L1[0],
   等 VEC writeback 完成. 或在 pc=237 起增加 `await ClockCycles(clk, N)` 再比较.
2. **引入指令完成信号**: cocotb probe 等待 `vecAlu.io.done` 下降沿或 L1 WRITE slot
   fire 后再采样. 可以保留 pc=235 标签但语义改为 "post-VEC-writeback".
3. **直接移除 pc=235 trace 点**: pc=236 BARRIER refresh 之后的 pc=237/247 已经
   是稳态, pc=235 不提供额外诊断价值 (前后 pc=234 match, pc=237 match).

**不需要**:
- 改 RTL (VEC pipeline 行为正确, 最终 L1 状态 bit-exact).
- 改编译器 (LayerNorm lowering 正确).
- 改 Python sim (参考值正确).

## 相关文件 (只读引用)

- `compiler/python/pllu_compiler/passes/op_lowering.py:1430-1772` — RmsNorm + LayerNorm
  lowering (beta add 尾部). 含 `_dma_visible_slot` XOR 0x800 语义.
- `compiler/python/pllu_compiler/core/l1_layout.py:101` — `output_start = 0x0000`.
- `scripts/dump_python_sim_q_mac.py:30-53` — TRACE_PCS 定义, `pc=235: post_layernorm_add`.
- `test/cocotb_tests/test_model_rtl.py:352-626` — `_multi_pc_trace_probe` 实现, 每
  PC 命中后同步读 L1. 该函数第 427-440 行: `await RisingEdge(clk)` 后 `if pc==235`
  立即 `_read_l1_compute_local(0x0000, 16, ab)`.
- `test/cocotb_tests/test_model_rtl.py:760-810` — `_l1_mem0_probe` 128-cycle 采样,
  提供 mem[0] 变化时间线.
- `test/cocotb_tests/test_model_rtl.py:1155-1213` — `_do_input_refresh` 证实
  rel#5 refresh 拿到的 L1[0..512] = 正确 ref 值.
- `rtl/src/main/scala/pllu/PlluUnit.scala:96, 294, 371, 881-925` — VecAlu 连线;
  `vecAlu.io.done` 后 `vecResultLo/Hi` 寄存, 再经 WRITE slot 写 L1Sram.
- `devlog/findings/step82-fp32-rne-fix.md:91, 138` — RT-FULL-16 P3 观察登记.
- `devlog/findings/step82-fullsim-l0-phase4.log:1422-1470` — 本次复盘核心 log 片段.

## 状态

- RT-FULL-16: **P3 观察 → 可关闭/降级为 "probe 时序 artifact"**.
- **没有** 重复 bug, **没有** 新的硬件/编译器/sim 问题.
- 建议 PROGRESS.md 下一步 1 改为 "RT-FULL-16 关闭 (probe race), 可选改进 trace
  探针等 writeback"; 或直接合入 RT-TEST-1 类似的 P3 工具改进条目.
