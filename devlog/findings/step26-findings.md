# Step 26: Pythia-70m 深层诊断续 — 从结构修复到 decode 第 3 步 NaN

## F1: LayerNorm refresh 缺失导致 Q/K/V 读到旧 embedding

`input_refresh_insertion_pass` 只给 `RmsNormOp` 和高维 `ElementwiseOp(add/mul)` 插 refresh barrier，
没有覆盖 `LayerNormOp`。GPT-NeoX/Pythia 使用 `LayerNorm`，导致 LN1 后没有 `refresh_dim512`。

结果：q/k/v projection 前的 `InputLoadOp` 从 L2 input base 重新加载的仍是旧 embedding，
不是 LN1 输出。barrier 捕获显示：
- `attn_q_proj` / `attn_k_proj` / `attn_v_proj` 与 CPU 不符
- 且几乎精确等于各自 bias 向量（MAC 本体读错输入后只剩 bias）

修复：`input_refresh_insertion_pass` 新增 `LayerNormOp -> BarrierHighOp(mask=hidden_dim)`。

修复后：
- `refresh_dim512_#0` vs CPU `normed1`: cos=0.999988
- `attn_q_proj`: cos=0.999990
- `attn_k_proj`: cos=0.999995
- `attn_v_proj`: cos=0.999987
- `attn_output_concat` vs CPU pre-O attention context: cos=0.999987

## F2: LayerNorm pattern 仍会从 O bias / residual add 开始，吞掉 O bias + residual

此前只禁止从 `matmul/truncf/empty/RoPE` 起匹配，
但 `_try_match_layer_norm` 仍允许从普通 `addf` 开始。

Pythia 序列中：
- O projection bias = `addf`
- residual add = `addf`
- 真正 LayerNorm 的第一步 = reduction `addf`

旧逻辑会从 O bias 的 `addf` 起步，把 `O bias + residual add + LN2` 整段吞成一个 `LayerNorm`。
结果：
- O bias 丢失
- residual add 丢失
- LN2 beta 误用 `attention.dense.bias` 的参数表 slot

修复：`_try_match_layer_norm` 起始 op 必须是 `has_reduction=True` 且 body 含 `arith.addf`。

修复后主程序序列恢复为：
- O gemm
- O bias add
- residual add
- refresh_dim512
- LN2 mean_sub/rmsnorm CALLs
- gamma/beta

## F3: standalone GELU 结果原先留在 scratch，down_proj 读不到

`_lower_activation` 统一把结果写到 scratch 区，仅适合 SwiGLU/GEGLU
这种“后面还有 elementwise mul 消费 scratch”的模式。

GPT-NeoX 的 GELU 是 standalone 激活，后续 `down_proj` 需要从 output buffer 读取完整 2048 维向量。
旧逻辑下 `refresh_dim2048` 抓到的不是 GELU 输出，FFN 路径严重偏离。

修复：
- `linalg_to_pllu_high.py`: 仅当 `activation -> gemm -> elementwise mul` 模式时给 `ActivationOp`
  打 `result_in_scratch=1`
- `op_lowering.py`: standalone activation 在 scratch 里算完后，显式 copy 回 output buffer
- `input_refresh_insertion_pass`: 高维 `ActivationOp(vector_dim >= 128)` 后也插 refresh barrier

## 验证结果

### 单 token / pos=0

Pythia-70m 单 token 逐层对比（token='The'）:
- layer0: cos=0.999848
- layer1: cos=0.999657
- layer2: cos=0.999377
- layer3: cos=0.999720
- layer4: cos=0.999739
- layer5: cos=0.979582

说明：单 token / 首位置主路径已基本打通。

### 多 token prefill / decode

使用与编译一致的 CPU 参考（`use_parallel_residual=False`）:
- decode step1: PLLU top1 = CPU top1 = `,` (token 13)
- decode step2: PLLU top1 = CPU top1 = `,` (token 13)
- decode step3: PLLU logits 变 NaN，输出 EOS；CPU 仍输出 `,`

逐层定位显示：
- prompt + `,,` 后，`pos=7`（第 3 个 decode step）
- layer0-layer4 均 finite
- **layer5 首次出现 NaN**

## 当前结论

Pythia-70m 已从“结构完全错误”推进到：
- 单 token / pos0 几乎精确
- 多 token decode 前两步与编译参考 CPU 一致
- 剩余问题收敛为：**decode 第 3 步、layer5 的数值稳定性**
