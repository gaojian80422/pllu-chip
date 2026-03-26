# Step 13 发现

## attention-phase 已从“Q/K/V 分布错误”推进到“value dynamic gemm 只算出局部输出 shard”

这一步没有把 attention 全部修完，但把 blocker 明显收窄了。

### 1. head-local 输入/缓存链路已经基本打通

新加入的几部分基础设施：

1. `attention_layout.py`
   - 定义 attention remap barrier marker
   - 定义 per-PLLU ACT L2 head buffer 布局
2. `Tile.configure_attention_phase()`
   - 在 barrier release 时执行：
     - `Q` full vector → per-PLLU `Q head` buffer
     - `K/V` full vector → per-PLLU `KV head` buffer
     - attention head outputs → L2 `input_base` concat
3. `run_inference.py`
   - layer params 改成 per-PLLU 定制
   - `KV_K_HEAD_OFFSET / KV_V_HEAD_OFFSET` 现在按 PLLU 对应的 KV head 填入
   - 旧 lowering 才继续预写 `R10/R11`
4. `op_lowering.py`
   - `bias_add` 现在显式重装 `R4` scratch 基址
   - `DmaLoadWeightOp` 在 `m` loop 外显式清零 `R11`
   - 避免跨 projection 残留的 `R11` M-tile 偏移污染 `k/v` 权重 DMA
5. `linalg_to_pllu_high.py`
   - `attention_full` 改成 `q/k/v barrier remap -> head buffer reload -> qk/value`

### 2. 数值 probe 结果

对 `/tmp/qwen_func_check23` 的单步探针：

- `Q head buffer`:
  - cosine `≈ 0.99998`
  - `max_abs ≈ 0.223`
- `K cache`:
  - cosine `≈ 0.999999`
  - `max_abs ≈ 0.25`
- `V head buffer`:
  - 抽样 `pllu0/pllu7` 对各自 ref head cosine `≈ 0.984 / 0.983`
- `V cache`:
  - cosine `≈ 0.9834`
  - `max_abs ≈ 0.0123`

也就是说：

- `Q` 不再是 stale local shard
- `K/V cache` 不再在写入时就彻底坏掉
- 这轮修完后，attention 的输入分布和 cache 地址链路已经大体回到正确语义

### 3. 新的最小剩余 blocker

虽然 `Q/K/V cache` 已接近参考，但 `attention concat` 仍然很差：

- cosine `≈ 0.034`
- `max_abs ≈ 35.8`

继续往前探发现：

- 在 `attention output concat barrier` 前
- 活跃 PLLU 的 head 输出只有前 `1~2` 个元素非零
- 后面的 `62+` 个元素基本全零

这说明当前剩余问题不再是 head remap / KV cache，而是：

## `score @ V` 的 dynamic gemm 仍按 generic symbolic gemm 路径工作，只产出 tiny local output shard，没有产出完整 `64` 维 head 输出

### 证据链

1. `qk` 前的 `Q head` 已对
2. `K/V cache` 已对
3. 但 `value` 后单 head 输出不是一个完整 `64` 维向量，而像是只算了 local shard
4. 当前 symbolic gemm lowering 只围绕 `k_symbolic/m_symbolic` 做单层循环
5. `_lower_dynamic_gemm()` 根本不消费 `m_size`

所以这条路径现在仍然缺：

- head-local value 输出的 M/N 维完整展开
- 或等价的 head-local dynamic value lowering

### 4. 结论

Step 13 的核心意义不是“attention 已修完”，而是把问题从先前那个模糊的大 P0：

- 调度
- live-range
- cache 地址
- runtime packing

收敛成了一个明确的 compile/runtime 交界问题：

- **head-local `value` dynamic gemm 缺少完整输出维度支持**

下一轮应该直接修这件事，而不是再回头追 `Q/K/V` remap 或 KV cache。
