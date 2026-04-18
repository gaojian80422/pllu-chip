# Step 90 — RT-FIXTURE-1 调查 + 修复

## 结论

**确证不对齐,已修复**。`prepare_rtl_fixture.py` 原实现在 `pos_idx == len(token_ids) - 1`
(Pythia-70m 5-token prompt "The capital of France is" 下 = 4) 捕获 `ref_layer_hidden_states`,
而 RTL fullsim 以 `position=0` / `token_ids[0]` / 空 KV cache 启动。历史上 Step 69 已登记此错位为
P2/P3 观察 (即 RT-FIXTURE-1 来源)。Step 70 走过的弯路条目 3 也再次提到。

Step 90 修复: 将 per-layer 参考捕获条件从 `pos_idx == len(token_ids) - 1` 改为
`pos_idx == 0`, 使 ref_tile 与 RTL init_tile 在同一 (position, token, KV cache) 三元组
下捕获逐层 hidden state。

## 现状对照 (修复前)

### Python sim 参考侧 — `scripts/prepare_rtl_fixture.py` (修改前 L94-114)

```
has_attn_runtime = ...
total_positions = len(token_ids) + max_tokens - 1  # = 5 (prompt 5 tok, max_tokens=1)
for pos_idx in range(total_positions):   # 0,1,2,3,4
    tok = token_ids[pos_idx]
    embedding = model["embed"][tok]
    capture = has_attn_runtime and (pos_idx == len(token_ids) - 1)  # pos_idx==4
    if capture:
        hidden, _, _, layer_states = _run_single_token_attention(
            ref_tile, model, embedding, pos_idx, capture_per_layer=True)
        ref_layer_hidden_states = layer_states
    else:
        hidden, _, _ = run_single_token(ref_tile, model, embedding, pos_idx)
```

在 `_run_single_token_attention(position=4)` 内部 (`scripts/run_inference.py:986`):

```
pllu.sequencer.regs[2] = position   # R2 = 4
prepare_pllu_l1(tile, model, embedding=embed[token_ids[4]], position=4)
```

因为 `ref_tile` 逐个 pos_idx 顺序跑, 到 pos_idx=4 时 **KV cache 已经写入 pos 0..3 的 K/V**,
并且 L1 的 embedding 是 `token_ids[4]` ("is" for Pythia tokenizer), R2=4。这份 state 下捕获
的 6 个 layer hidden state (Pythia-70m num_layers=6) 存入 `ref_hidden_layer_{0..5}.npy`。

### RTL init_tile 侧 — `scripts/prepare_rtl_fixture.py:130-133`

```
init_tile = setup_tile(model)                       # 全新 Tile, 空 KV
first_tok = token_ids[0]                            # = 510 "The"
first_embed = model["embed"][first_tok]
prepare_pllu_l1(init_tile, model, first_embed, 0)   # position=0, R2=0
```

随后导出 `regs_{i}.npy` (内含 R2=0), `l1_{i}.bin` (内含 token_ids[0] 的 embedding 分片),
`l2.bin` (空 KV cache)。

### RTL fullsim 侧 — `test/cocotb_tests/test_model_rtl.py`

- `preload_regs` (L1031-1052): 从 `fixture["regs"][i]` 加载每 PLLU 的 R1..R15
  到 `rf.regs_r` (SeqRegFile)。R2 初值 = fixture `regs_{i}.npy`[2] = 0。
- fullsim 主循环 (L1687-1705): 只有 per-layer 循环
  (`for layer in range(run_layers)`), 每层 reset sequencer state (L168 `reset_pllu_state_for_next_layer`
  显式**不触碰 regFile**, 仅清 PC/barrier/stall/loopStack), 然后 start/wait_halt。
- **R2 在整个 fullsim 过程中恒为 0**, cocotb 从未改写 R2。
- 逐层比对 (L1708-1728): `ref_h = ref_layer_hidden[layer]` (来自 `ref_hidden_layer_{layer}.npy`)
  vs `rtl_hidden = read_hidden_state(...)`。

### 不对齐的具体表现

| 侧 | R2 | L1 embedding token | KV cache state |
|---|----|--------------------|----------------|
| Python sim ref (修复前) | **4** | token_ids[4] ("is") | 已填 pos 0..3 的 K/V |
| RTL init_tile 导出 | **0** | token_ids[0] ("The") | 空 |

下游 RoPE (查 cos/sin 用 R2*stride 索引 L2 rope 表), KV cache 地址 (用 R2 偏移到当前 pos slot),
attention score 循环上界 (`R11 = R2+1`, 见 `attention-pos1-debug.md:72`) 全部依赖 R2。两侧语义
对应的根本就是不同位置的 token 推理, layer hidden state `max_diff` 自然不可信。

Step 69 findings L113-117 原文:
> fixture per-layer ref 与 RTL 初始 state 不一致: prepare_rtl_fixture.py 的 Python sim
> 跑到 pos_idx=4 才做 capture_per_layer=True, 但 RTL fixture 把 init_tile 复位回 pos=0
> 才 dump 各 PLLU 状态。**也就是说 cocotb 的 per-layer hidden state 比对很可能本来就是
> 错位**: RTL 跑 token0/pos0, ref 是 token4/pos4。

## 是否真不对齐: 不对齐 (证据确凿)

静态证据链完整, 不需要额外实验。

## 修复

### 改动

`scripts/prepare_rtl_fixture.py` capture 触发条件:

```
-        # 第一个 decode position 捕获逐层 hidden state
-        capture = has_attn_runtime and (pos_idx == len(token_ids) - 1)
+        # RTL init_tile 以 pos=0 / token_ids[0] / 空 KV cache 启动 (见下方 prepare_pllu_l1),
+        # 因此 per-layer 参考必须在 pos_idx==0 时捕获, 才能与 RTL 的 num_layers 次执行语义一致。
+        capture = has_attn_runtime and (pos_idx == 0)
```

注释同步: `ref_layer_hidden_states` 说明改为 "pos=0 / first token, 与 RTL init_tile 状态对齐"。

### 修复后状态对照

| 侧 | R2 | L1 embedding token | KV cache state |
|---|----|--------------------|----------------|
| Python sim ref (修复后) | 0 | token_ids[0] ("The") | 空 |
| RTL init_tile 导出 | 0 | token_ids[0] ("The") | 空 |

### 副作用

- 不再能用 fixture 验证 decode 阶段 (pos>0) 的 per-layer ref。但 RTL fullsim 当前只跑一次
  num_layers 循环 (等价于单 token 推理), 没有 per-token 外循环驱动 R2 更新, 所以本来就不能
  验证 decode。Trade-off 接受。
- 最终 `ref_hidden_0.npy` (用于 L1761 的 top-level assert) 不受影响 — 它来自 L116
  `ref_hidden_states.append(hidden...)`, 每个 pos_idx 都会写入, pos=0 仍然是 first_tok 的
  最终 hidden state。
- `ref_tokens` 生成逻辑 (L122 `if pos_idx >= len(token_ids) - 1`) 不受影响, 仍按完整 prefill
  后 argmax 产出。

## 验证

### 静态验证 (已做)

1. `_run_single_token_attention(position=0)` 内部 `prepare_pllu_l1(tile, embedding, 0)` 的
   产物 (L1 embedding + R2 值 + 空 KV cache) 与 prepare_rtl_fixture.py L130-133 的 init_tile
   初始化**调用完全相同的函数、相同参数**, 必然产生 bit-exact 相同的 tile state。
2. capture 切到 pos_idx=0 后, `ref_tile` 位置上的 embed/R2/KV 三元组与 init_tile 一致,
   `layer_hidden_states` 因此等同于 RTL 从 init state 跑 num_layers 层各层输出的 oracle。

### 运行时验证 (建议, 未做)

- 受限于 fullsim 单层 ~2h (RT-FULL-9), 不跑 full 6 层比对。
- 建议下一次 RT-FULL-9 加速后或做部分层 (`FULLSIM_MAX_LAYERS=1`) 快跑时, 观察 layer 0
  的 `max_diff` 是否从历史 `5.3379` (Step 78) 显著下降。若仍然接近 `5.34`, 说明 Step 78
  报告的 max_diff 反映的也是 pre-fix 错位, 需对照 Step 82 (Phase 4 Fp16Ops RNE 修复) 后的
  数据重新评估。
- 建议跑一次 `FULLSIM_MAX_LAYERS=1` 的 layer 0 比对, 作为 RT-FIXTURE-1 修复生效的 smoke test。

## PROGRESS.md 条目建议

将 P2 第 4 项:
> RT-FIXTURE-1: prepare_rtl_fixture.py pos_idx=4 vs RTL pos=0 不对齐待确认

改为 "已完成" 列表:
> RT-FIXTURE-1 已修复 (Step 90): fixture per-layer ref 捕获点从 pos_idx=len(token_ids)-1
> 改到 pos_idx=0, 与 RTL init_tile (R2=0, first_tok, 空 KV) 对齐。静态证据链完整, 建议
> 下次 fullsim 单层快跑复测 max_diff。详见 devlog/findings/step90-rt-fixture-1-investigation.md。

或若希望更保守 (未 runtime 验证前不关单), 留在 P3 观察:
> RT-FIXTURE-1 (Step 90 部分修复): fixture per-layer ref 捕获点已改到 pos_idx=0, 静态对齐
> RTL init_tile。runtime 验证 pending: 需 layer 0 单层 fullsim 跑到 barrier 看 max_diff 从
> 5.3379 是否下降。

推荐降级到 P3 观察, 待 runtime 数据再关闭。

## 涉及文件

- 修改: `/root/gaojian/working/pllu-chip/scripts/prepare_rtl_fixture.py` (capture 条件 + 注释)
- 新增: `/root/gaojian/working/pllu-chip/devlog/findings/step90-rt-fixture-1-investigation.md` (本文件)
- 未改动但关键: `/root/gaojian/working/pllu-chip/scripts/run_inference.py` (R2 赋值位置 L986, L1238)
  `/root/gaojian/working/pllu-chip/test/cocotb_tests/test_model_rtl.py`
  (preload_regs L1031-1052, reset_pllu_state_for_next_layer L168-208 — 未触 regFile, 确认 RTL R2 恒=0)
- 历史记录: `devlog/findings/step69-findings.md:105-117` (观察源头),
  `devlog/findings/step70-findings.md:93-95` (复述)
