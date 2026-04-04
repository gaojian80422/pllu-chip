# Step 29: Pythia-70m 最终修复 — fused attention 标量路径 FP32 化

## 根因回顾

Pythia-70m 最后残余的 `','` vs `' of'` 排序差，最终确认来自
fused attention / online softmax 的标量路径仍走 FP16：
- `score`
- `running max`
- `sum_exp`

这会把极接近的高分 token 压到同一/相邻 FP16 bucket，
即使整体 logits cosine 已达 `0.999998+`，top-1 仍可能翻转。

## 正规通用解法

没有再用临时补丁式 prescale，而是直接把 fused attention 的标量状态升级为
**真正的 FP32 L1 标量向量路径**：

### 1. Reduce 指令仿真语义扩展

`REDUCE_OP` 新增 imm 位语义：
- `imm[8]`: `input_fp32` — 从 L1 读 FP32 元素 (4B/elem)
- `imm[9]`: `output_fp32_to_l1` — 标量结果以 FP32 写回 `L1[src_addr]` 的 lane0

实现位置：
- `op_lowering._encode_reduce_imm()`
- `sim/sequencer.py` 解析新 imm 位
- `sim/pllu.py::_on_reduce_op()` 负责原地写回 FP32 标量到 L1
- `sim/reduce.py::reduce_execute()` 支持 FP32 输入/输出

这使 fused attention 不再需要把 `Q·K` 的分数先压成 FP16 寄存器。

### 2. fused attention online softmax 改为 FP32 标量状态

在 `_lower_fused_attention()` 中：
- `Q·K` 的 8-lane FP32 累加后，直接 `REDUCE SUM(input_fp32, output_fp32_to_l1)`
  得到 FP32 `score`
- `running max` / `sum_exp` 用 dedicated FP32 scalar slots（lane0 有效）维护
- `correction = exp(old_max - new_max)` / `weight = exp(score - new_max)`
  走 `LUT_EXEC(input_fp32=1, output_fp32=1)`
- `sum_exp = sum_exp * correction + weight` 用 `VEC_OP(input_fp32=1, output_fp32=1)`
  的 1-lane 标量更新
- `out_acc *= correction` 保持 FP32
- `V * weight` 前把 `weight(fp32)` 降到 FP16 scalar scratch，
  然后用现有 `scale_to_fp32` 路径把 FP16 V chunk 放大到 FP32 再累加
- reciprocal epilogue 只在最后把 `sum_exp(fp32)` 降成 FP16 再复用现有 reciprocal LUT

这个方案的关键点是：
- 真正敏感的 `score/max/sum_exp` 不再先落回 FP16
- 只在最后 reciprocal 之前降精度一次
- 兼容现有 ISA / 仿真 / VEC/LUT FP32 能力

### 3. 配套修正

- `sim/sequencer.py` 新增 `_read_reg_u16()` 已在前一轮完成，地址类指令统一按 unsigned 16-bit 解释寄存器
- `sim/reduce.py` 新增 FP32 路径后，保留原有有限值饱和行为，避免 `inf/NaN`
- 新增测试：
  - `test_sum_fp32_input_fp32_output`
  - `test_max_fp32_input_fp32_output`
  - 旧 callback 签名通过兼容层保持不破坏

## 验证

### 1. 定向测试
- `test_reduce_extended.py` 新增 FP32 reduce 测试通过
- `test_gqa_patterns.py`、`test_op_lowering.py` 通过

### 2. 全量核心回归
- **2851 passed**, 0 failed

### 3. Pythia E2E（与编译一致的 CPU 参考）

编译配置沿用 `use_parallel_residual=False`（这是当前编译路径的语义基准）。

Prompt: `"The capital of France is"`

逐步 greedy decode 对比：
- step1: PLLU = CPU = `,`
- step2: PLLU = CPU = `,`
- step3: PLLU = CPU = `,`

最终：
- PLLU: `',,,'`
- CPU:  `',,,'`

并且三步 logits cosine 仍维持在 `0.999998+`。

## 结论

Pythia-70m 在**当前编译语义基准**（`use_parallel_residual=False`）下，
最后一点 top-1 差异已经被消除。

这次修复不是针对单个模型打补丁，而是给 fused attention 的标量路径
补齐了通用的 FP32 机制，属于可维护的通用方案。
