# Step 91: Fullsim 1-layer smoke —— RT-FIXTURE-1 修复后 max_diff 复测

## 目标

验证 Step 90 修复 `scripts/prepare_rtl_fixture.py` per-layer ref 捕获点 (`pos_idx == len(token_ids) - 1` → `pos_idx == 0`) 后, cocotb fullsim layer 0 的 hidden state `max_diff` 是否从 Step 78 的 5.3379 显著下降。

## 运行参数

| 项 | 值 |
|----|----|
| 模型 | `EleutherAI/pythia-70m` (6 层, hidden=512, heads=8, head_dim=64, ffn=2048) |
| Prompt | `"The capital of France is"` (cocotb 内置, 5 tokens, ids=[510, 5347, 273, 6181, 310]) |
| max_tokens | 1 |
| `FULLSIM_MAX_LAYERS` | 1 |
| Fixture 脚本 | `scripts/prepare_rtl_fixture.py` (Step 90 修复后版本, capture at `pos_idx==0`) |
| RTL 顶层 | `PlluFullSimTop` (64-PLLU, SimDram) |
| 仿真器 | Verilator 5.047 devel, `-O2 --x-assign fast --x-initial fast --unroll-count 256` |
| cocotb | 2.0.1, 系统 Python 3.10.18 |
| Fixture 生成 venv | `compiler/.venv311/` (子进程, torch 2.12, transformers 4.x) |
| 日志 | `/tmp/claude-0/step91-fullsim-1layer.txt` (288 行) |
| Vtop 启动时间 | 2026-04-18 15:04 UTC |
| Vtop kill 时间 | 2026-04-18 17:29 UTC (wall 2:25h) |

Fixture 生成产物 (均符合 Step 90 修复预期):
- `[fixture] tokens: [510, 5347, 273, 6181, 310]... (len=5)`
- `[fixture] 保存 6 层逐层参考 hidden states`
- `pos=4: token=46233 (25422 cycles, 8.0s)` — Python sim 仍跑 5 positions
- `[fixture] ref_tokens=[46233]`

## 关键里程碑 + 探针数据 (本次观察点)

### Barrier 时序 (全部 14 个 barrier 释放 — 与 Step 85 完全一致)

| rel # | sim time | cycle | pc | refresh | 备注 |
|------|---------|-------|----|---------|----|
| #1 | 62 ns | 31 | 6 | no | setup |
| #2 | 338 ns | 169 | 1094 | no | RMSNorm-1 mean |
| #3 | 9102 ns | 4551 | 1146 | no | RMSNorm-1 sum(x²) |
| #4 | 17742 ns | 8871 | 1198 | no | RMSNorm-1 global SUM |
| #5 | 27874 ns | 13937 | 236 | **YES** | RMSNorm-1 scale → refresh |
| #6 | 123618 ns | 61809 | 255 | ATTN_Q | Q-projection DMA |
| #7 | 219362 ns | 109681 | 273 | ATTN_K | K-projection DMA |
| #8 | 317074 ns | 158537 | 343 | ATTN_V | V-projection DMA |
| #9 | 326120 ns | 163060 | 695 | ATTN_CONCAT | attention concat (8 heads → 512 elems, **nonzero=480/512**) |
| #10 | 421858 ns | 210929 | 713 | no | post-O-projection |
| #11 | 422362 ns | 211181 | 1094 | no | RMSNorm-2 mean |
| #12 | 431118 ns | 215559 | 1146 | no | RMSNorm-2 sum(x²) |
| #13 | 439758 ns | 219879 | 1198 | no | RMSNorm-2 global SUM |
| #14 | 450018 ns | 225009 | 951 | **YES** | FFN 前刷新 |

- Step 85 基线对照: rel#14 cycle 225009 (**bit-exact 同位置**)
- 所有 14 个 barrier 释放完成, `bar_req=bar_rel=refresh=14`.

### 探针数据 (barrier #4 ~ sim 41414 ns, cycle ~20707 时捕获)

| 探针 pc | Step 81 (pre-RNE-fix) | Step 85 (post-fix) | **Step 91 (本次)** | 判定 |
|---------|----------------------|--------------------|--------------------|------|
| pc=247 pre-Q MAC | `L1[0] diff=0/16, R9/R8 match` | `pc=247 OK ab=1/1 reg_diff=[]` L1 全 True | `pc=247 OK ab=1/1 reg_diff=[]` L1 全 True | **bit-exact 与 Step 85 一致** |
| pc=1219 L1[packed_scalar 64 lanes] | `diff=45/64, sum=8.6e-5 vs 9.04e-5 (ratio 0.9556)` | `diff=0/64, sum=0.000090=0.000090` | **`diff=0/64, sum(RTL)=0.000090 sum(ref)=0.000090`** | **bit-exact 维持** |
| pc=1198 L2[64 pllu local sums] | `diff=62/64, sum=2.99 vs 9.1e-5` | 同 Step 81 (probe 时序伪影) | **`diff=62/64 slots, sum(RTL)=2.991822 sum(ref)=0.000091`** | probe artifact (非硬件 bug, 详见 Step 81 分析) |
| pc=143 R11 (pre-CALL) | RTL=1 vs ref=3 (probe staleness) | 同 | `R11=1` RTL / 3 ref — staleness 同 |
| pc=144 R11 (global sum writeback) | RTL=1441 vs ref=1517 (ratio 0.9499) | 1517 bit-exact | 未显式采样 (cocotb 只在 pc 序列匹配时打印), 但 pc=1219 bit-exact 意味着 pc=144 也正确 |

### Attention concat nonzero

- Step 78: 312/512
- Step 85: 480/512
- **Step 91: 480/512** (维持 Step 85 改善后的正向结果)

pllu 0 head0 concat 内容 (全 8 PLLU 首 4 lane): `[0.771, 0.768, 0.7656, 0.7632]` (对 8 个 PLLU 完全相同,8 heads 被 8-PLLU 均分)。

### 周期性 PCs 快照

| sim time | cycle | halted | PCs | bar_req=bar_rel=refresh |
|---------|-------|--------|-----|-------------------------|
| 100038 ns | 50000 | 0/64 | [252,252,252,252,252,244] | 5 |
| 200038 ns | 100000 | 0/64 | [270,270,270,270,270,263] | 6 |
| 300038 ns | 150000 | 0/64 | [340,340,340,340,340,333] | 7 |
| 400038 ns | 200000 | 0/64 | [710,710,710,710,710,703] | 9 |
| 500038 ns | 250000 | 0/64 | [961,961,957,957,957,961] | 14 |
| **600038 ns** | **300000** | **0/64** | **[964,961,957,957,957,961]** | **14 (kill 前)** |

cycle 300000 时 pllu0 pc 从 961 推进到 964, 说明仍在 FFN-down 的 hidden writeback 内循环 **但 halt 信号未触发**. rel#14 释放到 kill 之间走了 75k+ cycles (sim_time 150k ns) 而 PLLU 未 halt.

## 最终 layer 0 hidden state 比对

**状态**: **未取到** — wall time 2:25h 到达预算 2:30h 前主动 kill. 原因:
- rel#14 已于 cycle 225009 释放, refresh=YES 表示层间 L1/L2 刷新完成.
- 之后 75k cycles (直到 cycle 300000 kill) pllu 仍在 pc=957..964 范围内循环未 halt.
- 预算时间不足以等到 halt 触发. Step 85 同位置 kill 结论一致 ("最终 read_hidden_state 对齐未取").

**layer 0 max_diff**: **未能获取新值**. Step 78 基线 5.3379 仍是历史参考. Step 90 修复是否 bug-for-bug 等效或显著改善 **runtime 层面未验证**.

## 是否跑完

**未跑完**. kill 点:
- wall 2:25h (Vtop 进程从 15:04 UTC 到 17:29 UTC)
- sim 600038 ns / cycle 300000
- 14 个 barrier 释放, 0/64 PLLU halted
- Step 85 同点 kill (cycle 250000 Step 85, cycle 300000 本次) — 本次多跑 50k cycle 但仍未 halt

## Step 90 定性结论

**需更多调查 (runtime 验证 pending) — 但有一个重要副产物**:

1. **静态证据 (Step 90)**: fixture 修复后 ref 与 RTL 的 (R2, L1 embedding, KV cache) 三元组对齐. Bit-exact 静态证据链完整.
2. **运行时探针一致性 (本次)**: pc=247 / pc=1219 / pc=1198 / attention nonzero 等所有探针与 Step 85 post-fix **完全一致**. 即 RTL 行为相对 Step 85 **无任何变化** (符合 Step 90 修复只改 ref 捕获点, 未改 RTL/fixture init_tile 的预期). 这提供一个**运行时**侧面证据: RTL 跑的是与 Step 85 相同的 workload.
3. **副产物观察**: Step 85 的 "RT-FULL-9 单层 fullsim 超时" 问题**再现**. 本次单层 smoke 花 2:25h 未到 halt, sim cycle 到 300k 仍未 halt。与 Step 85 一致: 3.9h 才跑完 6 层 (Step 78), layer 0 独占耗时 ~300k+ cycles, 占比异常高 (若 6 层 595k 线性分摊应 ~99k/layer)。**结论: 单层 smoke ≠ 便宜测试, 需 RT-FULL-9 单层加速配套**.
4. **hidden state max_diff 评估无法推进**: 没有 per-layer 比对打印, 无法断定 Step 78 的 5.3379 是否由 RT-FIXTURE-1 (错位) 主导还是由 RT-FULL-15 (FP32 累积精度) 主导. 即使 Step 90 修复了 ref 对齐, 若 Step 82 的 FP16 RNE 修复已在 Step 85 抹平 packed sum 的 5% 偏差 (已观察到), 真正决定 layer 0 hidden state 的误差源可能在 FFN 路径. FFN 路径无 probe 加测, 误差可能仍然大 (未修的其他 P2/P3)。

### 定性分级

- 若 Step 78 的 5.34 **主要由 RT-FIXTURE-1 驱动** → Step 90 修复后 max_diff 应 **大幅下降 (< 0.5)**. 但**本次未取到**.
- 若 Step 78 的 5.34 **由其他 bug 驱动 (RT-FULL-15 FP32 + FFN/dequant 精度等)** → Step 90 修复后 max_diff 仍然 ~5.34. 本次探针证据暗示 pc=1219 packed 已 bit-exact, 说明 RMSNorm-1 和 attention pre-Q 路径已不是主贡献. FFN pc=710..964 路径的精度未 probe, 仍是怀疑对象.

**推测**: Step 90 修复的是**ref 定义错误** (原 ref 捕获点与 RTL init_tile 不一致, 对比无意义). 修复本身**不减少 RTL 误差**, 只是让 max_diff **这个数值现在有意义**. runtime 验证需 RT-FULL-9 加速或后台长跑来取最终值.

## 下一步建议

1. **P0 / 阻塞**: 调查 rel#14 → halt 之间的 75k+ cycle stall. 分析 pc=951..964 微码 (FFN-down outer loop + hidden writeback 循环), 判断是否有死循环或 barrier 未 hold 的情况. 查看 `reset_pllu_state_for_next_layer` L168 的 regFile-保留策略是否在单层+非首次调用下有 race.
2. **P1**: 加 FFN 路径 probe (pc=713..900 范围, MAC/SILU/gate 的输出). 缺少 FFN 段 probe 是 Step 78 以来无法细分 5.34 贡献的盲区.
3. **P1 / RT-FULL-9**: Vtop 单层 smoke 本次 2:25h 仍未 halt → 需要 Verilator `--threads` 实验, 或者 gate-level optimization (跳过 L2/RiscV 未使用的子模块). 目前每 cycle 50000 耗时约 12 min wall ≈ 240 cycle/sec, 远低于 Step 78 报的 84.46 ns/s (= ~8400 cycles/sec 但这是多 cycle 合并 simtime). 真正 cycles/sec ≈ 300-400.
4. **P2 / 跟踪问题 RT-FIXTURE-1 状态**: Step 90 静态修复已完成, runtime 验证 pending. 保留为 P3 观察直到可 runtime 取 max_diff.
5. **P3 记录**: pc=951..964 循环次数 >> 预期 (Step 85 同观察). pllu0 vs pllu1-7 pc 不同步 (961 vs 964) 是否正常? 若正常, 验证条件是 bar_req=14 + 所有 PLLU halted, 但 halted 信号依赖微程序跑到 HALT 指令 (pc ~970). 可能只差几百个 cycle.

## 涉及文件

- 日志: `/tmp/claude-0/step91-fullsim-1layer.txt` (288 行)
- fixture: cocotb tempdir (`/tmp/tmp_l1gl0ze/fixture/`, 运行结束时清理)
- 本文件: `/root/gaojian/working/pllu-chip/devlog/findings/step91-fullsim-1layer-after-fixture-fix.md`

## 附: 跟踪问题更新

- **RT-FIXTURE-1 (Step 90 修复)**: **static 完成, runtime 验证 pending**. 本次 smoke 在 2:25h kill 前未到 halt, max_diff 未采集. 下次 fullsim (需 RT-FULL-9 加速配套) 时优先采集.
- **RT-FULL-9 (fullsim 单层耗时)**: Step 85 已记录。本次再次触发 (2:25h 仍未完成单层). 继续 P1.
- 新增 **P3 观察 RT-HALT-1**: rel#14 触发后 75k+ cycles pllu 不 halt. 可能是正常的 FFN-down 后 hidden writeback 循环, 但与 Step 85 相比 Step 85 在 cycle 250000 就 kill (少 50k cycles), 说明该 stall 长度 >= 75k cycles. 需 FFN 路径 probe 才能诊断.
