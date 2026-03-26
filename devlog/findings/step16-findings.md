# Step 16 发现

## global RMSNorm 已打通，单层 layer0 对 global reference 达到 `cos ≈ 0.99995`

这一步的目标不是再修 `FFN/down_proj`，而是把上一轮已经暴露出来的真正主 blocker 收掉：

- `RMSNorm` 仍是 per-PLLU local 统计
- 单层输出虽然对 local ref 已接近
- 但对真正的 global reference 仍明显偏离

### 1. global RMSNorm 的实现路径

这轮在 `RmsNormOp` lowering 里加了显式的全局归约链：

1. 每个 PLLU 先做本地 `sum(x²)`，结果进 `R11`
2. 把该标量写到本地 scratch 的 lane0
3. `L2_STORE_V` 写到共享 L2 窗口 `input_base + pllu_id * 16`
4. `Barrier` 等所有 PLLU 都写完
5. 每个 PLLU 再把全部 `64` 个标量块 `L2_LOAD_V` 回 L1
6. 对每个 16B block 做 `reduce(sum, active=1)` 取 lane0
7. 再做二级 packed reduce，得到 global `sum(x²)`
8. 后续 `rsqrt LUT -> scale -> gamma mul` 继续沿原路径执行

这样后续的 `q/k/v`、`post_attention_layernorm`、`FFN` 都真正吃到了 global RMSNorm 结果。

### 2. 第一个版本一开始为什么炸了

全局归约链第一次落地后，程序虽然能编译、也能跑完，但数值明显发散：

- 第一个 `input_layernorm` shard 与 global ref cosine 其实接近 `1`
- 但整体被统一放大
- 完整 layer0 对 global ref 一度只有 `cos ≈ 0.864`

继续单步 probe 后发现：

- global `sum(x²)` 本身其实已经对了
- 真正错的是 **LUT 预缩放常数**

根因是：

- 旧 local 路径的 `_RMS_LUT_SCALE` 是按 local `sum(x²)` 量级选的
- 改成 global `sum(x²)` 后，LUT 输入大了 `num_pllus` 倍
- 直接把 `rsqrt` LUT 顶到了 `x_max=100`
- 输出退化成接近常数 `rsqrt(100) ≈ 0.1`

### 3. 正确修法：LUT 预缩放按 `num_pllus` 回调

修复方式不是改 LUT 表，而是把预缩放改成：

- `rms_lut_scale = _RMS_LUT_SCALE / num_pllus`

并保持：

- `eps_term = eps * rms_lut_scale * hidden_dim`
- `post_lut_factor = sqrt(rms_lut_scale * hidden_dim)`

这样 global 路径的 LUT 输入量级会回到原来 local 路径附近，不会再打满上界。

### 4. 新 probe 结果

基于重新编译后的 `/tmp/qwen_stage14_compiled`：

- 第一个 `input_layernorm` shard vs global ref：
  - cosine `≈ 0.9999999`
  - `max_abs ≈ 0.0042`
- 完整 layer0 output vs **global reference**：
  - cosine `≈ 0.99995`
  - `max_abs ≈ 0.0996`
- 与旧 `local RMSNorm` reference 的 cosine 反而降到 `≈ 0.9599`

这说明：

- global RMSNorm 不只是“看起来像对了”
- 而是已经真正替代了旧的 local approximation

### 5. 新的主 blocker

单层 layer0 现在已经达到验收量级，下一步不应再停留在单层数值微调。

当前新 blocker 已经转移为：

- **24 层 E2E 长跑中的 overflow / invalid 稳定性问题**

一次 `run_inference.py --prompt Hello --max-tokens 1` 的 smoke run 在 10 分钟窗口内还没跑完，但中途已经能看到：

- `overflow encountered in reduce`
- `overflow encountered in multiply`
- `invalid value encountered in matmul`
- `invalid value encountered in cast`

说明多层累计下仍有深层数值稳定性问题需要继续定位。

## 结论

Step 16 的意义在于：

- 把 `RMSNorm local approximation` 这个长期挂起的问题真正收掉
- 证明单层 layer0 已经能对齐 global reference
- 把调试焦点从“单层语义错误”推进到“多层 E2E 稳定性/overflow”
