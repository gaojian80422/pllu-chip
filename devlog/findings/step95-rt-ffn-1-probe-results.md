# Step 95: RT-FFN-1 — pythia-70m 1-layer fullsim FFN + residual 探针 (pc=710..1088)

## 目标

Step 93 确认 fullsim 1-layer layer 0 max_diff=7.29 (vs Step 78 5.34, ↑36.5%),
RMSNorm-1 + pre-Q MAC 路径 bit-exact (pc=247 R11, pc=1219 packed sum). 真实
误差在 **pc=710..1088 FFN + residual 段**, 原有探针覆盖盲区。

本 Step 在该段新增 **11 个 probe pc** 完整覆盖 FFN 各算子阶段, 一次 fullsim
采样 layer 0 max_diff=7.29 的首次发散 pc, 缩窄到具体算子.

## 探针选择 (基于 pc=710..1089 反汇编)

反汇编源: `/tmp/tmpnhfrx7p5/fixture/iram.bin` md5=3d019673 (Step 93 一致).

| 新增 pc | 对应阶段 | 反汇编语义 | 探针重点 |
|---------|---------|-----------|---------|
| 713 | post-attention O-proj + residual add 完成后 | `LOAD_IMM16 R10,256` (attn writeback done) | L1[0..16] attn output hidden |
| 727 | post-attn RMSNorm: pre-CALL 1090 (global sum) | `CALL 1090` | R11=local sum(x²), 对比 pc=143 |
| 858 | post-attn RMSNorm: pre-CALL 1194 (global sum 阶段2) | `CALL 1194` | R11=local sum×prescale (post-bucket) |
| 942 | post-attn RMSNorm 完成 (gamma/bias 加载后) | `LOAD_IMM R12,2320; VEC_OP R5,R5,R12,2` | L1[0..16] normalized hidden, R5/R12 |
| 950 | BARRIER 512 前, FFN 入口 | `BARRIER 512` | L1[0..16] FFN input (post-RMSNorm-2 hidden) |
| 963 | FFN-gate/up LOOP iter 0 第一次 MAC_START | `MAC_START R8,R9,64` | R8,R9,R11,R15, L1[R8*16..+128] weight tile, L1[R9*16..+16] activation |
| 971 | LOOP 4 iter 完成 post-loop 首指令 | `LOAD_IMM R12,4` | R12,R15 (acc idx), L1 hidden tile |
| 1028 | BARRIER 2048 前, SiLU(gate)*up 完成 | `BARRIER 2048` | L1[0..16], L1[R4*16..+128] FFN middle |
| 1062 | FFN-down 最终 MAC_START (MAC_CONFIG 22) | `MAC_START R8,R9,2` | R8,R9, L1[R9 area] FFN output |
| 1078 | BARRIER 512 前, post-residual writeback | `BARRIER 512` | L1[0..16] 整层 output hidden |
| 1088 | BARRIER 512 前, pre-HALT (最终) | `BARRIER 512` | L1[0..16] final layer 0 state |

选择原则:
- 每个主要算子 (post-attn RMSNorm / FFN-gate/up / FFN-down / residual) 至少 1 个 probe
- BARRIER 前后作为阶段边界采点, 避免 tight loop 里 probe 漂移
- 与原有 pc=143/144/1198/1219 (pre-FFN RMSNorm-1) 形成对称, 确认 RMSNorm-2 是否走相同路径

## 修改文件

- `scripts/dump_python_sim_q_mac.py`:
  - TRACE_PCS 新增 11 个 FFN pc
  - main loop: pc=247 命中不 break, 继续采至 HALT (原只采到 pc=247)
  - max_cycles 200k (Python sim 单层 < 10k, 余量足)
- `test/cocotb_tests/test_model_rtl.py`:
  - `_multi_pc_trace_probe` 默认 trace_pcs 扩展 11 个 FFN pc
  - max_cycles 200k → 700k (覆盖 pc=1088 ≈ cycle 590k)
  - `test_pythia_70m_single_token` timeout 7200s → 25200s (7h)

## 实验结果

### Fullsim 运行信息

- sim_time 1190038 ns, cycle ~595000, wall 16861s (4:41h), ratio 70.58 ns/s ≈ 84 cycles/sec
- bar_rel=17, natural HALT @ pc=1089, 64/64 PLLUs halted
- TEST PASS (layer partial mode, 1/6 layers, max_diff=7.2871 符合 Step 93)
- Step 94 narrow_stall_window=400000 **未误报**, 未触发兜底 stuck_window=200000

### Per-pc RTL vs ref 关键对比 (日志 /tmp/claude-0/step95-ffn-probe-fullsim.txt)

| pc | 阶段 | 关键异常 |
|---|---|---|
| **713** | post-attn + residual 完成 | L1[0] RTL=[-0.191, 0.327, -0.122, ...] **vs** ref=[-0.264, 0.265, -0.526, ...] — **attention output 已经不同**, scratch slot0x110 lane0 bit-exact, 8/128 scratch lane differ (idx 48..55, 可能是 padding 区) |
| **727** | pre-CALL 1090 (RMSNorm2 阶段 1) | **R11 RTL=0 vs ref=9066** — RTL 侧 local sum(x²) 未累加就到这里, L1 与 713 一致 |
| **858** | pre-CALL 1194 (阶段 2) | **R11 RTL=1 vs ref=3**, L1[0] RTL 全 0 vs ref 小值 |
| **942** | post-RMSNorm2 完成 | R10: 19993/21844, R11: 15680/15874, R15: **272/8**; **L1[scratch slot0x110 lane0] RTL=276.0 vs ref=30.14, diff=+245.86** — global SUM(x²) RMSNorm2 结果 ~9× 偏大; L1[0] RTL 全 0 vs ref 有值 |
| **950** | FFN 入口 | 同 942, L1[0] RTL 全 0, **FFN input hidden 在 RTL 里 L1[0..16] 是 0** (ref 有正常值) |
| **963** | FFN-gate/up 首 MAC_START | R10 差, R12=0/512, L1[0] 小偏差 (scratch slot0x110 lane0 bit-exact), L1[R12=0*16] 差异大 |
| **971** | FFN-gate/up 4-iter loop 完成 | L1[R12=1*16] RTL=[-0.365, ...] **vs** ref=[1.21, 0.60, ...], scratch 276/30.14 同 942 (RMSNorm2 scratch 污染向下传递); 12/128 scratch lanes differ (idx 0, 8, 48..53) |
| **1028** | SiLU(gate)*up 完成 | **L1[R12=3*16] RTL=[1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0] 全 1** vs ref=[-1.98, 0.04, -1.73, ...] — SiLU*up 结果饱和/截断; 50/128 scratch lanes differ (idx 0..7) |
| **1062** | FFN-down 最终 MAC_START | L1[0] 差异大 (RTL -0.23 vs ref -1.35), scratch slot0x110 lane0 bit-exact, 10/128 lanes differ (idx 48..55 padding) |
| **1078** | post-residual writeback | L1[0] RTL=[-0.171, 0.084, 0.101, ...] vs ref=[-0.143, 0.216, -1.147, ...], 10/128 scratch lanes differ (idx 48..55) |
| **1088** | pre-HALT final | 同 1078, 与最终 layer max_diff=7.29 一致 |

### 首次发散 pc

**pc=713 (post-attention O-proj + residual)**: 这是本次 probe 集里最早的发散点, L1[0] 已经与 ref 不同。更早的发散点在 attention 后半 (value MAC / O-proj / residual, pc=300..713 **仍是 probe 盲区**)。

但 pc=713 到 pc=942 间累积出 **scratch slot0x110 lane0 RTL=276 vs ref=30.14 (~9× 偏大)** 是**主要数值放大源**, 发生在 RMSNorm2 的 global SUM(x²) 阶段。

### pc=1028 L1[R12=3*16] 全 1.0 异常

最引人注目的证据: SiLU(gate) × up 结果被写成 8 个 1.0 lane。ref 对应值为 [-1.98, 0.04, -1.73, -1.23, 0.06, -1.33, 0.08, -0.32]。此处疑似:
- SiLU LUT 饱和 (输入极大)
- Fp16Ops mul 溢出到 1.0 或 NaN→1.0 clip
- 或 VEC_MUL 与 SiLU 结果混写同一 L1 slot 导致竞争
- 需要对应 pc=1028 前的 L1[gate_raw] / L1[up_raw] 单独 probe 确认

## 首次发散 pc 根因假设 (Top 3)

1. **H1 (主, P1 候选 RT-FFN-2)**: attention post-QK 阶段 (value MAC / O-proj / residual) **仍是 probe 盲区, pc=300..713** 之间首次发散。需要下次 probe 扩展到这段才能定根因。
2. **H2 (放大源)**: post-attn RMSNorm2 global SUM(x²) 的 L2 归约路径与 Fp16Ops 的交互, RTL scratch 276 vs ref 30.14 (~9×). 类似 Step 80 的 global SUM 丢失问题但这次是 **RTL 反而偏大**, 疑似:
   - 若干 PLLU 把 attention output 的错值 (H1) 平方后累加, 导致 RTL sum 偏大
   - 或 Fp16Ops RNE 修复 (Step 82) 在 x ≈ 过大输入时与 Python ref fp32 full-precision 差异扩大
3. **H3 (饱和表现)**: pc=1028 L1[R12=3*16] = 全 1.0 — SiLU / VEC_MUL 某处饱和或错值竞争。可能是 H1 和 H2 的下游表现, 也可能独立 bug。

## Step 94 narrow_stall_window 表现

- 设定 `narrow_stall_window=400000` (barrier release liveness), `stuck_window=200000` 兜底
- 实测 fullsim 4:41h / cycle 595000 **零误报**, 未触发任何 stuck 报警
- pc 在 FFN K-tile loop (~953-969) 徘徊最长约 180k cycle, 窄于 400k 阈值
- Step 94 方向 C 修复经真实 fullsim 验证成功

## 问题分级

- **RT-FFN-2 (P1 新)**: attention post-QK 段 (pc=300..713) 是 probe 盲区, 首次发散点未定位。最高优先级下一步。
- **RT-FFN-3 (P2)**: post-attn RMSNorm2 scratch RTL=276 vs ref=30.14, global SUM(x²) ~9× 偏大, 可能是 H1 的下游效果或独立 bug。
- **RT-FFN-4 (P2)**: pc=1028 L1[R12=3*16] 全 1.0 异常, SiLU/VEC_MUL 饱和或竞争, 独立调查。
- **RT-FIXTURE-1**: 已关闭 (Step 93)。
- **RT-FFN-1**: 本 Step 关闭 — FFN probe 覆盖完成, 误差暴露但根因需延伸到 attention post-QK 段。

## 下一步

1. **RT-FFN-2 优先**: 再跑一次 fullsim (4-5h), 探针加 pc=300..713 区间 (attention value MAC / O-proj / residual / pre-RMSNorm2) 5-8 个 pc, 定位首次发散 pc。当前 L1[scratch] 与 L1[0] 分化 (scratch bit-exact 但 L1[0] 差) 的模式暗示根因可能在 "hidden L1 writeback" 路径而非 MAC 本身。
2. **RT-FFN-4**: pc=1028 全 1.0 可独立在小 workload (如 tiny-4) 复现 SiLU/MUL 饱和, 不依赖完整 fullsim。
3. 验证 H2: pc=942 scratch=276 vs 30.14, ref 对应的 local sum per PLLU 反解, 看哪个 PLLU 贡献最大偏差。

## 备注 — 本 Step 由子代理接力完成

子代理因 token 耗尽提前退出, 但 fullsim 已成功跑完 (wall 16861s, PASS, 所有 11 个 probe 拿到数据), findings TBD 段由主线根据
`/tmp/claude-0/step95-ffn-probe-fullsim.txt` 完整日志填充。
