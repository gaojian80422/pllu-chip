# Step 27: Pythia-70m 收敛到 decode top-1 边缘差

## F1: KV head offset 以 signed16 解释，导致高 head KV 读写错位

`KV_K_HEAD_OFFSET` / `KV_V_HEAD_OFFSET` 存的是 16B 单位偏移。
对 Pythia (8 heads, head_dim=64) 的 head4-7：
- head4 K offset = 32768
- head7 K offset = 57344
- head7 V offset = 61440

这些值超过 signed16 上限 32767。Sequencer 以前在地址类指令里直接用
`_read_reg()` 的 signed16 结果形成 DMA/L2 地址，导致：
- head7 K offset 57344 被当成 -8192
- head7 V offset 61440 被当成 -4096

修复：`sim/sequencer.py` 新增 `_read_reg_u16()`，地址类指令统一按无符号 16-bit 解释寄存器：
- DMA_REQ
- L2_LOAD_V / L2_STORE_V
- LOAD_L1_V
- MAC_START / VEC_OP / LUT_EXEC / REDUCE_OP / SET_LUT / MAC_SET_SCALE

验证：
- 新增 `test_dma_req_uses_unsigned_reg_offsets`
- layer4/pos6 的 head4-7 K/V cache cosine 全部恢复到 `0.995~0.999`

## F2: partial RoPE 表生成公式与 HF GPT-NeoX 不一致

此前 `generate_rope_tables()` 对 `rope_dim=16` 仍按：
- 分母使用 `head_dim=64`
- 生成 16 个独立频率

而 HF GPT-NeoX `rotary_ndims=16` 的真实语义是：
- 分母使用 `rope_dim=16`
- 只生成 8 个独立频率，后半维重复前半维（配合 `rotate_half`）

修复：
- `rope_gen.py`: 频率指数分母改为 `rope_dim`
- 角度表改为 `angles = [angles_half, angles_half]`
- `prepare_pllu_l1()` 真正使用 `.pllu` 中的 `cos_table/sin_table`
- `compile_model.py` 从 `attention.rotary_ndims` 提取真实 `rope_dim=16`
- `test_rope_gen.py` 更新为新语义并新增“后半维重复前半维”断言

验证：
- HF `rotary_emb()` vs 编译表：`max_abs < 2.3e-4`
- 当前总测试数：`2847 passed`

## F3: Reduce SUM(fp32_accum) 直接 cast 到 float16 产生 inf，online softmax 首轮即 NaN

`sim/reduce.py` 中：
```python
np.float16(np.sum(d.astype(np.float32)))
```
对 `head2/layer4/pos6/token0`：
- score0 = `66116.87`
- 超过 FP16 最大值 `65504`
- numpy cast 产生 `inf`
- online softmax 中 `score - new_max = inf - inf = NaN`
- `sum_exp` 第一轮更新就变 NaN

修复：
- `reduce_execute(SUM/CUSTOM, fp32_accum=True)` 改为硬件语义的有限值饱和：
  `clip([-65504, 65504])` 后再转 float16
- 新增 `test_sum_fp32_accum_saturates_finite_overflow`

## 验证结果

### NaN 消除

修复前：
- decode step3: logits NaN → EOS
- `pos=6` 当前 token `,` 时，layer4 首次出现 NaN

修复后：
- decode step1: finite, top1=`273 (' of')`
- decode step2: finite, top1=`13 (',')`
- decode step3: finite, top1=`273 (' of')`
- `pos=6` 当前 token `,` 时，layer0-layer5 全部 finite

### 当前与编译一致 CPU 参考的差距

使用 `use_parallel_residual=False` 的 CPU 参考：
- logits cosine 三步都在 `0.9999985` 左右
- 当前 top-1:
  - PLLU: `[' of', ',', ' of']`
  - CPU:  `[',', ',', ',']` (float32)

### 结论

Pythia-70m 已从“结构错误 + NaN 崩溃”推进到：
- 全流程 finite
- 单 token / pos0 逐层高相似度
- 多 token decode 不再出现 NaN
- 剩余问题收敛为 **top-1 边缘排序差**（`' of'` vs `','`）
