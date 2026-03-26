# Step 8 发现

## P0 已修: `peephole` 不再把真实 `load_imm` 误杀成自拷贝 `move`

### 现象

- `op_lowering` 生成的 low IR 在 `q_proj` bias 前明确是：
  - `pllu_low.load_imm 12, 2320`
  - `pllu_low.vec_op 5, 5, 12, 0`
- 但最终 `model.pllu` 里同一位置却变成：
  - `MOVE R12, R12`
- 结果是：
  - bias scratch 区内容正确
  - `VEC_ADD` 读不到 scratch
  - `q/k` post-bias 仍等于 pre-bias

### 根因

`peephole._mrule1_duplicate_load_imm()` 维护了两张表：

- `reg_const: reg -> imm`
- `imm_to_reg: imm -> reg`

当同一个寄存器先后装入两个不同常量时，规则只更新了 `reg_const`，**没有删掉旧的 `imm_to_reg` 映射**。于是后续再次遇到旧常量时，会错误地认为“这个常量仍然在原寄存器里”，把真实 `load_imm` 替换成：

- `move dst, dst`

这在语义上通常是 no-op，不等价于重新装载常量。

### 修复

在处理新的 `load_imm dst, imm_new` 前：

- 先查 `dst` 之前是否绑定了 `imm_old`
- 若 `imm_old != imm_new` 且 `imm_to_reg[imm_old] == dst`，先删除旧映射

### 证据

- 新增回归测试：
  - `test_duplicate_load_imm_same_dst_reassigned`
- 重新编译 Qwen 后：
  - `pc85/87` 已恢复成真实 `LOAD_IMM`
  - `q_post` cosine ≈ `0.9999`
  - `k_post` cosine ≈ `0.99995`

## P0 新 blocker: attention tail matcher 虽已接上，但当前 attention lowering 仍不保真

### 先修掉的前置问题

原先 `linalg_to_pllu_high._try_match_attention()` 要求：

- `softmax` 后面立刻就是第二个 `batch_matmul`

但 Qwen 实际 linalg IR 是：

- `bmm1`
- `truncf`
- `scale`
- `extf`
- `softmax`
- `truncf`
- `bmm2`

也就是 **softmax 后多一条 `truncf`**。修复后：

- `softmax -> truncf -> bmm2` 已能匹配为 attention composite
- 新增回归测试：
  - `test_attention_with_truncf_before_second_bmm`

### 修复后观测到的新事实

重新编译 Qwen 后，ISA 已不再是旧的 generic：

- attention 段出现了 `kv_store`
- 出现了 `BRANCH_IF` 动态循环
- value apply 的 `MAC_START` 不再是 `imm=0`

但单步探针显示：

- `softmax` 后 `R5` 近似全 `1.0`
- `barrier 209` 释放后的 gathered attention output 仍全 `0`
- `o_proj` 输入因此也全 `0`

### 更深层根因

这不是单纯的“softmax 数值精度”问题，而是 **attention lowering 结构仍不完整**：

1. `linalg_to_pllu_high` 目前只匹配了 `qk-softmax-value` **tail**
   - 没有保住 `q/k/v` 三路张量的独立 live-range
2. 当前 attention composite 发出的两条：
   - `pllu_high.dma_store_result ... kv_store=1`
   - `pllu_high.dma_store_result ... kv_store=2`
   在 low ISA 中都从同一个 `R5/L1[0x0000]` 源地址发 DMA
   - 也就是说，**K/V cache 现在写入的是同一份当前工作缓冲**
3. `dma_insertion_pass` 仍会在 dynamic attention `TiledGemmOp` 前额外插入：
   - generic `InputLoadOp`
   - generic `DmaLoadWeightOp`
   - `DmaWaitHighOp + SwapBufferHighOp`
   这与 attention 自己的 KV 路径发生了语义冲突

### 结论

当前 blocker 已明确不是“late-stage 数值误差”这种泛问题，而是：

- **attention composite 只吞掉了 tail，没把前面的 q/k/v 数据生存期一起编对**
- **后续 DMA insertion 仍按普通投影 GEMM 的规则处理 attention dynamic gemm**

下一步应优先修的是：

- attention high IR 生成 / lowering 的数据生存期与 DMA 语义

而不是继续在：

- `softmax LUT`
- `o_proj`
- `FFN` 数值

这些更后段现象上打转。
