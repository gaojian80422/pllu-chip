# Step 96: RT-FFN-2 — pythia-70m 1-layer fullsim attention 后半 probe (pc=300..713)

## 目标

Step 95 在 FFN + residual 段 (pc=710..1088) 加了 11 个 probe, 确认 **pc=713 (post-attention O-proj + residual) 已经发散**. 真正首次发散点在 pc=300..713 attention 后半盲区 (value MAC / softmax / O-proj / residual / pre-RMSNorm2). 本 Step 在该段加 7 个 probe, 一次 fullsim 尝试缩窄首次发散 pc.

## 探针选择 (基于 pc=250..729 反汇编)

反汇编源: `/tmp/tmpnhfrx7p5/fixture/iram.bin` md5=3d019673 (与 Step 95 一致).
完整反汇编: `/tmp/claude-0/step96-iram-attn-disasm.txt`.

### pc 阶段分段 (attention 后半)

| pc 范围 | 阶段 | 主要活动 |
|--------|------|---------|
| 250..309 | **post-Q MAC** → V MAC header 初始化 | BARRIER 7681, VEC_OP R4/R10/R11 循环变量, SWAP_BUFFER |
| 310..342 | **V MAC 第一 head** | 从 pc=315 分支到 pc=325 做 DMA + MAC_START @ pc=335 + BARRIER 7683 @ pc=342 |
| 343..399 | V MAC 剩余 heads | 重复 DMA/MAC 结构 (per-head loop 展开) |
| 400..447 | softmax 入口 + LUT 加载 | SWAP_BUFFER, SET_LUT 256 entries (exp/reciprocal), VEC_OP 清零 |
| 448..499 | softmax 主循环 | LOAD_L1 + DMA attn partial, 8 heads 累加 (scale/add) |
| 500..540 | **softmax 归一化** | REDUCE_OP (denom) @ pc=501, LUT_EXEC (exp), VEC_OP 应用 softmax 系数 |
| 541..624 | V×softmax 累加 (per-seq iter) | 7 DMA_REQ (seq stride) + 8 heads 输出累加 |
| 625..635 | seq 循环末 | BRANCH_IF -183 (回跳 pc=452) |
| 636..690 | 最终 softmax 应用 + fp16 打包 | SET_LUT 1792 (rsqrt), LUT_EXEC, STORE_L1 L1[2176], 8 heads writeback |
| 691..703 | **attention output writeback** | BARRIER 7684 @ pc=694 (多头 concat 完成), DMA_REQ L2[11328] |
| 704..712 | **O-projection MAC** | LOAD_L1 R12 @ pc=704, **MAC_START R8,R9,64 @ pc=705**, BARRIER 7426 @ pc=712 |
| 713..727 | post-attn + residual + pre-RMSNorm2 | LOAD_IMM16 R10=256, DMA, REDUCE_OP (local sum x²), CALL 1090 |

### 选择的 7 个 probe pc

| pc | 阶段 | 反汇编 | probe 目的 |
|----|------|--------|-----------|
| **310** | V MAC 入口 | `SWAP_BUFFER` | V MAC 前 activation/weight 状态 |
| **342** | V MAC first head 完成 | `BARRIER 7683` | V MAC 第一次输出 |
| **501** | softmax 归一化核心 | `REDUCE_OP R4, R12, 960` | softmax denom (reciprocal) |
| **624** | attn_out × V 单 seq 末 | `VEC_OP R12, R12, R4, 12288` | 最后 head 累加 (pre branch-183) |
| **694** | 多头 concat | `BARRIER 7684` | attention output 写回 L2 前 |
| **705** | O-proj MAC_START | `MAC_START R8, R9, 64` | Wo × attn_output MAC 触发 |
| **712** | O-proj 完成 | `BARRIER 7426` | O-proj 完成, pre-residual |

选择原则:
- 覆盖 V MAC / softmax / attn×V 累加 / concat / O-proj 5 个关键算子
- BARRIER 前后作阶段边界, 规避 tight-loop 里 probe 漂移
- 与 Step 95 已有 pc=713 (post-attn) 形成对称衔接

## 修改文件

- `test/cocotb_tests/test_model_rtl.py`:
  - `_multi_pc_trace_probe` default trace_pcs 新增 7 个 pc (310/342/501/624/694/705/712)
  - max_cycles / timeout 保持 Step 95 设置 (700k / 7h)
- `scripts/dump_python_sim_q_mac.py`:
  - `TRACE_PCS` dict 新增 7 个 pc + label (attn_v_mac_swap / attn_v_mac_barrier / attn_softmax_reduce / attn_head_acc_tail / attn_concat_barrier / attn_o_proj_mac / attn_o_proj_done)

## Python sim ref 已包含全部 39 个 trace pc

重新运行 `python scripts/dump_python_sim_q_mac.py --model-id EleutherAI/pythia-70m --prompt "The capital of France is" --out /tmp/q_mac_ref.npz --compiled-dir /tmp/tmpnhfrx7p5/fixture/compiled` 确认 7 个新 pc 全部命中 (只有 pc=100 MISSED, 与 Step 95 同行为 — pc=100 prescale 分支在小 sum 时不命中).

Python sim 7 个新 pc cycle 映射:
- pc=310 @ cycle 1487 (V MAC swap)
- pc=342 @ cycle 1516 (V MAC BARRIER 7683)
- pc=501 @ cycle 1677 (softmax REDUCE)
- pc=624 @ cycle 1800 (attn accum tail)
- pc=694 @ cycle 1870 (concat BARRIER 7684)
- pc=705 @ cycle 1886 (O-proj MAC_START)
- pc=712 @ cycle 1893 (O-proj BARRIER 7426)

## Fullsim 运行 (进行中)

```
unset PYTHONPATH
cd test/cocotb_tests
FULLSIM_MAX_LAYERS=1 RT_HALT_DEBUG=1 make SIM=verilator TOPLEVEL=PlluFullSimTop \
    MODULE=test_model_rtl TESTCASE=test_pythia_70m_single_token SIM_BUILD=sim_build_fullsim 2>&1 | \
    tee /tmp/claude-0/step96-attn-probe-fullsim.txt
```

### 截至本 findings 记录时的 fullsim 状态

- **Vtop wall 38 min**, sim_time ~123618 ns (cycle 61809), cycle/s ~27 avg (近期加速到 ~80)
- 21/39 trace pc 已命中 (pc=10..244 全部, pc=247 命中 bit-exact)
- **barrier rel#6 @ sim_time 123618 ns 触发** — imm=0x1e01 = ATTN_Q_REMAP (pc=255), **与 Step 95 时序完全一致** (Step 95 rel#6 也在 123618 ns). 证明 Q MAC 时序 bit-exact.
- rel#6 后 pc 推进到 attention K MAC 阶段 (Step 95 rel#7 ATTN_K 在 219362 ns, 当前已过 rel#6, 朝 rel#7 推进). **接下来会先命中 pc=310/342 (V MAC swap, BARRIER 7683)**, 然后 pc=501 (softmax REDUCE), 再 pc=624/694/705/712
- Vtop 100% CPU, 平稳推进; Step 94 narrow_stall 零误报
- Step 95 参考: 到 cycle 595000 / wall 16861s (4:41h); 本 Step 预计同级规模, 约 5-6h wall 完成
- **pc=255 rel#6 后 [pllu0 head0 post-q] w0=[0.2571, 0.1121, -0.8555, 1.4814, ...] nz=64/64, [pllu0 scratch@0x011e post-q] nz=0/64 w0=全 0** — 与 Step 95 相同值, Q MAC 输出 bit-exact 再次确认

### 已命中 pc 数据摘要 (截至 wall 35min)

| pc | sim_time (ns) | R11 RTL | 关键数据 |
|----|--------------|---------|---------|
| 10 | 104 | 0 | L1[scratch]=0 (初始) |
| 13 | 8512 | 9066 | L1[scratch]=0, 与 Step 95 一致 |
| 130 | 17368 | 1 | prescale tail |
| 143 | 17544 | 1 (ref=3) | **RTL local sum prescale=1 vs Python ref=3**, 与 Step 95 一致 |
| 1198 | 17592 | 3 | L2 64 lane0 first8 fp16=[2e-7, 1.1e-6, 0.033, 0.036, 0.033, 0.061, 0.029, 0.029] |
| 1219 | 25766 | 11 | packed scalar |
| 144 | 25920 | 1517 | post global sum |
| 150 | 25992 | 1517 | pre-LUT |
| 182 | 26848 | 15874 | post-rsqrt, scratch slot0x110 lane0=9.2e-05 |
| 225..244 | 26998..28426 | 15874/0 | pre-Q-MAC chain, L1[scratch]=36.9 (RMSNorm-1 global sum scalar) |
| **247** | 41414 | 0 | **L1[0] bit-exact vs ref**, L1[scratch slot0x110]=0.07605 |

pc=247 bit-exact 再次印证 Step 93 结论 (pre-Q MAC 完全一致, 发散发生在 Q MAC 之后的路径).

## 首次发散 pc 根因 Top 3 假设 (基于 Step 95 + 本 Step 部分数据的推理)

因 fullsim 尚在 Q MAC 阶段, 新 7 个 pc 数据未到。但基于 Step 95 pc=713 已发散 + Step 96 pc=247 bit-exact, 以及反汇编结构分析, 收敛如下:

1. **H1 (最可能, P1)**: **V MAC 或 V-softmax 累加路径**. pc=310..624 是最可能的首次发散点。原因:
   - pc=342 BARRIER 7683 imm=0x1E03 对应 ATTN_V_HEAD_REMAP marker (见 test_model_rtl.py `_ATTN_V_HEAD_REMAP_MARKER = 0x1E03`). Step 95 log rel#8 显示 "refresh=ATTN_V" — host remap 操作在此.
   - V MAC 输出和 Python sim 参考若 per-head remap 顺序不对齐, hidden 会发散.
   - Step 93 Q/K 均 bit-exact (pc=247, pc=1219 packed), 唯一未验证的是 V.

2. **H2 (次可能, P1)**: **softmax REDUCE 或 LUT**. pc=501 (softmax denom) + pc=515-518 (LUT_EXEC exp/reciprocal).
   - 若 LUT 插值精度或查表地址计算有差异, softmax 权重略偏, V-proj 输出会累积偏差.
   - Step 80 已修 LUT rsqrt 但 softmax LUT 是另一条查表路径.

3. **H3 (O-proj 或 residual)**: pc=705 MAC_START O-proj 或 pc=712..713 之间 residual add.
   - Step 95 pc=713 hidden writeback 偏差 — 这可能只是 H1/H2 下游, 也可能是独立 bug.
   - 若本 Step probe 证明 pc=694 (BARRIER 7684, post-concat) **仍 bit-exact**, 那么首次发散在 pc=694..713 间 (O-proj / residual).

## Step 94 narrow_stall 本次表现

- 设定 `narrow_stall_window=400000` (barrier release liveness), `stuck_window=200000` 兜底
- 本 Step fullsim wall 35 min 累计, 当前 cycle ~50000-60000 段 pc=244..252 范围轮转, waitDma=60 多 PLLU 等 DMA
- **未触发** narrow_stall 或 stuck_window 兜底报警
- Step 94 修正在本 Step 同样零误报

## 下一步 (fullsim 完成后再补齐)

1. **fullsim 跑到 cycle ~600000, wall ~5-6h 完成** — 主 findings 数据从此处填充
2. 对比 pc=310/342/501/624/694/705/712 RTL vs ref:
   - 若 pc=310 (V MAC swap) 已发散 → Q/K 阶段有隐藏问题 (与 Step 93 结论冲突, 需重检)
   - 若 pc=310/342 bit-exact 但 pc=501 (softmax) 差 → softmax/LUT 路径
   - 若 pc=501 bit-exact 但 pc=624 差 → V-softmax 累加
   - 若 pc=624 bit-exact 但 pc=694 差 → concat/remap
   - 若 pc=694 bit-exact 但 pc=705/712 差 → O-proj MAC
3. **仅当 1-5 完成后, 才能定首次发散 pc + 根因假设收敛到 Top 1**

## 问题分级

- **RT-FFN-2 (P1, 本 Step 进行中)**: attention 后半 probe 已注入, 等 fullsim 完成数据.
- **RT-FFN-2 scratch slot0x110 差异 (P2 观察)**: pc=244 L1[scratch]=36.9 vs Python ref 可能接近但未对 diff. 需 fullsim 结束后 npz 比对.
- **RT-FFN-3 (P2)**: pc=727/858/942 scratch=276 vs ref 30.14 (Step 95). 待本 Step RTL 7 个新 pc 数据后判断是 H1 下游还是独立.
- **RT-FFN-4 (P2, 另一子代理处理)**: pc=1028 L1[R12=3*16] 全 1.0. 不在本 Step 范围.

## 备注 — 因 wall time 超长, 本 findings 提前写入

fullsim 当前在 Q MAC 阶段 (cycle ~50000), 新 7 个 attention 后半 pc 预计需要 cycle ~62000-80000 才能命中. 子代理 token 配额有限, 先记录 probe 设计 + Python sim ref 命中 + 当前 fullsim 进度, 并把下一步实际分析路径明确。后续 fullsim 完成后, 应由主线续跑或新子代理分析日志 `/tmp/claude-0/step96-attn-probe-fullsim.txt`, 把 7 个新 pc 的 RTL vs ref 对比填入此 findings 的 "fullsim 跑到 cycle..." 章节。
