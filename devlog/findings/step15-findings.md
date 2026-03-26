# Step 15 发现

## post-attention 的最小 P0 已从 `down_proj readback` 收敛到 `global RMSNorm`

这一步的核心不是“整层已经完全对齐 HF”，而是把 `post-attention` 链路里最难缠的地址/寄存器问题彻底钉死了。

### 1. `down_proj` readback 真正的根因不是 L2 被覆盖，而是 output base 来源失效

前一轮看到的现象是：

- `pllu0` 的 `m0/m1` 本地输出已经不是全零
- 但 `L2_STORE_V/L2_LOAD_V` 之后拼回来的 `down14` 明显不对
- 追踪时一度怀疑是共享 L2 被其他 PLLU 覆盖

这次把真实地址 trace 补齐后，根因更直接：

- `TileLoop(dim="m")` 虽然已经把输出写指针迁到了 `R15`
- 但 `R15` 的来源仍是 `MOVE R15, R13`
- 而 `R13` 在程序前半段早已被 `LOOP_START` 当作硬件 loop counter 改写
- 所以到了 `down_proj` 的 M-loop 入口，`R13` 已经不是推理驱动最初塞进去的 per-PLLU output base

结果就是：

- `L2_STORE_V/L2_LOAD_V` 实际访问的是 `0x0 / 0x10`
- 而不是预期的 `0x780000 + per-PLLU offset`

### 2. 正规修法：把 per-PLLU output base 放进参数表，而不是放在易失寄存器里

这轮没有继续靠“换一个寄存器”硬顶，而是把 output base 变成显式 runtime 参数：

- `ParamTableLayout` 新增 `OUTPUT_BASE_UNITS`
- `run_inference._layer_params_for_pllu()` 现在为每个 PLLU 写入自己的 `pllu_output_offset() // 16`
- `op_lowering._lower_tile_loop(dim="m")` 改为从参数表 `LoadL1 R15`

这样以后：

- `R13-R15` 可以继续由硬件 loop 使用
- `StoreTileResult/readback` 每次需要 output base 时都能稳定重装
- 不再依赖“程序开头某个寄存器初值后来还刚好没被污染”

### 3. 修复后的 probe 结果

基于重新编译后的 `/tmp/qwen_stage14_compiled`、`position=0`：

- `pllu0` 两次 `L2_STORE_V`：
  - 命中 `0x780000`
  - 命中 `0x780010`
- 两次 `L2_LOAD_V`：
  - 从同一 output window 正确读回
- `down_proj` 的 `14` 维本地 readback：
  - 与 local numpy 参考已基本一致
- 最终 residual add：
  - 与 `down_local + x_attn_local` bit-exact

也就是说，`down_proj MAC -> L2 store -> readback -> residual add` 这整条链已经不再是当前最小 blocker。

### 4. 整层输出的新定位

在 `down_proj` 和最终残差加法都打通后，再看整层输出：

- sim layer0 output vs **local RMSNorm reference**
  - cosine `≈ 0.99977`
  - `max_abs ≈ 0.174`
- sim layer0 output vs **global RMSNorm reference**
  - cosine `≈ 0.96385`
  - `max_abs ≈ 0.954`

这说明：

- `o_proj`
- post-attention residual
- FFN (`gate/up/mul/down`)
- `down_proj` readback
- 最终 residual add

这些块已经基本回正。

当前真正还挡在验收标准前面的主问题，已经明显收敛为：

- **`RMSNorm` 仍是 per-PLLU local 统计，不是 tensor-parallel 全 hidden 维统计**

## 结论

Step 15 的意义在于：

- 把 `post-attention` 里“看起来像 L2/store/readback 的问题”收敛成了一个明确的寄存器来源 bug
- 用参数表把 per-PLLU output base 正式化，避免后续再被 loop counter 类问题反复击穿
- 证明 `post-attention` 链路本身已经基本打通
- 把新的主 blocker 收敛到 `global RMSNorm`
