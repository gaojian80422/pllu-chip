# Step 31: Pythia E2E 回归加固与 CPU 参考基准分离

## 发现

### F1: `generate()+CPU float16` 不是可靠的 GPT-NeoX 参考基准

在把 `compiler/tests/pytest/test_e2e_model_regression.py` 的 Pythia 用例
收紧到真实已验证 case（prompt=`"The capital of France is"`，3 token 100% 对齐）
时，旧的 `_cpu_generate()` 暴露出明显伪失败：

- 旧基准：`model.generate(..., dtype=float16, cpu)` → `[0]` / `[0,0,0]`
- PLLU：`[253, 5347, 273]` → `" the capital of"`
- 逐步 `forward+argmax` 且 `dtype=float32`：`[253, 5347, 273]`

最小对照实验（同一 prompt 单步 argmax）：

- `CPU float16` → `0` (`<|endoftext|>`)
- `CPU float32` → `253` (`" the"`)

结论：`GPT-NeoX/Pythia` 在 CPU `float16` 参考路径下会产生错误 EOS，
不能作为回归金标准。

### F2: “PLLU 采样语义”与 “HF generate 应用层行为” 需要显式分离

PLLU 当前实现的采样语义是：

1. 前向得到最后一个位置 logits
2. `argmax`
3. 把 token 回灌，继续下一步

这等价于 **raw greedy decode**，不等价于 HuggingFace `generate()` 的完整
应用层生成框架。即便已显式关闭 `repetition_penalty`，`generate()` 仍可能因为
模型/框架细节与 raw greedy 产生不同基准。

因此测试工具需要显式支持两种 CPU 参考模式，而不是用一个 helper 混用：

- `generate`: 保留历史 E2E 基线
- `raw_greedy`: 严格对齐 PLLU 的逐步 `forward+argmax`

### F3: 更严格的 raw-greedy 基准还暴露出旧 E2E 矩阵中的历史债

在把 `_cpu_generate()` 全局切成 `raw_greedy + float32` 之后，抽样运行
`SmolLM2-135M` 旧用例时得到：

- CPU: `[7042, 30, 7042]`
- PLLU: `[244, 244, 244]`

这说明旧 `test_e2e_model_regression.py` 中至少部分“通过/半通过”结果依赖的是
不同参考口径，而不是统一的 raw-greedy 金标准。

这不是本 step 继续扩散处理的范围，但需要明确记录为后续回归基线整理项。

## 修复

### 1. Pythia 用例切到真实验证基线

`TestPythia70m` 改为：

- prompt: `"The capital of France is"`
- max_tokens: `3`
- 断言：`match == total`（100%）

### 2. E2E 测试 helper 增加显式 CPU 参考模式

`_cpu_generate()` / `_run_e2e()` 新增：

- `cpu_mode="generate" | "raw_greedy"`
- `cpu_dtype="float16" | "float32"`

其中：

- 历史用例默认保留 `generate + float16`
- Pythia 明确使用 `raw_greedy + float32`

这样既把新修好的 GPT-NeoX 默认 parallel residual 语义锁成正式回归，
又不会在本 step 中把整份旧矩阵一次性全部翻修。

### 3. parallel residual 新基础设施补轻量单测

新增回归覆盖：

- `InputLoadOp` 自定义 `dst_addr`
- `InputLoadOp` 的 `use_pllu_shard_offset + shard_units`
- `Tile.configure_input_refresh(extra_markers=...)` 的自定义 L2 槽写入

## 验证

- `python -m pytest compiler/tests/pytest/test_op_lowering.py -q -k "custom_dst_addr or pllu_shard_offset"` → `2 passed`
- `python -m pytest sim/test/test_input_refresh_extended.py -q -k extra_marker` → `1 passed`
- `python -m pytest compiler/tests/pytest/test_e2e_model_regression.py -q -k Pythia70m --tb=short` → `1 passed`

## 结论

这一步把 Pythia 的“人工验证通过”正式固化成了自动化回归，并确认：

1. GPT-NeoX 的可靠 CPU 参考需要 `raw_greedy + float32`
2. E2E 回归矩阵里仍有历史基线混杂问题，需要单独清理
3. parallel residual 所依赖的新 runtime/lowering 接口现在已有针对性护栏
