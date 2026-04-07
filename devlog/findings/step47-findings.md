# Step 47: tiny-4 RTL bring-up 从控制流/地址分叉推进到数值分叉

## 本轮目标

把 `tiny-4` 的首个问题点从“控制流/地址链怀疑”继续收敛，确认 RTL 是否已经和 Python 参考在关键数据搬运事件上对齐。

## 本轮修复

### 1. 修正 tiny 参考路径的 attention 误分类

发现 `tiny` 虽然 header 中带 `num_kv_heads=2`，但模型本身 **没有 attention**。

原先 `run_inference.py` 用 `num_kv_heads > 0` 直接判定 attention 路径，导致：

- `tiny` 被错误走到 `_run_single_token_attention()`
- 再叠加外层层循环，Python 参考事件序列被平白放大

修复：

- `scripts/compile_model.py` 在 metadata 中显式写入 `has_attention`
- `scripts/run_inference.py` 用 `_has_attention_runtime(meta)` 决定是否走 attention 特殊路径
- `tiny` 明确标记为 `has_attention=False`

结果：

- Python 参考的 `L2_STORE_V`/barrier 次数恢复到与静态程序结构一致

### 2. 规范化 `L2_STORE_V` 的 RTL 握手

`rtl/src/main/scala/pllu/Sequencer.scala` 中，`L2_STORE_V` 现在改为：

- stall 期间持续申请 L1 向量读
- 命中 `seqGrant` 后再等一拍锁存 `readSync` 数据
- 数据锁存完成后才向 L2 发写请求

### 3. 规范化 Sequencer 直连 L1 的 `readSync` / slot6 写握手

新增统一 pending 机制：

- `LOAD_L1`
- `LOAD_L1_R`
- `LOAD_L1_V`
- `POP`

改为：持续请求直到命中 `seqGrant`，下一拍再写回寄存器。

同时把：

- `STORE_L1`
- `STORE_L1_R`
- `PUSH`

改为：持续请求直到命中 `seqGrant` 才算提交。

这修复了此前 `R8` 在 `PUSH/POP` 链上恢复失败的问题。

## 关键验证结果

### F1: `R8` 恢复链已对齐

此前第一个 `DMA_REQ@PC301` 上：

- Python：`R8 = 512`
- RTL：`R8 = 0`

修复后：

- Python 与 RTL 的 `dma_instr_trace` 已对齐到 `R8 = 512`

说明：

- `PUSH/POP` 相关的 Sequencer→L1 时隙握手问题已被打通

### F2: 关键事件 trace 已对齐

当前已对齐的 trace：

- `barrier_request_imms`
- `barrier_release_count`
- `refresh_events`
- `l2_store instruction trace`
- `dma instruction trace`
- `dma_req` 参数链
- `R8` 写回值序列

这意味着：

> 目前 `tiny-4` 的 **控制流、层循环、主要 DMA/L2 地址形成链** 基本已经对齐到 Python 参考。

### F3: 剩余问题已推进到“纯数值分叉”

在上述 trace 对齐后，测试不再卡在控制流或参数分叉，而是直接落到最终 hidden state 数值失配：

- trace 已对齐
- hidden state 仍显著不同

当前最合理的结论是：

> 剩余问题已从“程序流/地址流”推进到 **算子数值 / 中间数据内容** 层面。

## 当前判断

下一步应优先怀疑：

1. `MAC / VEC / LUT / REDUCE` 中至少有一个 RTL 数值行为仍与 Python sim 不一致
2. 或者某个未纳入 trace 的中间 L1 数据更新时机（例如 barrier 边界前后）仍有内容级偏差

但无论哪种，都已经不是“程序没走到那”这类控制问题。

## 下一步

1. 在 barrier 边界记录 Python sim 与 RTL 的中间 L1 shard 快照
2. 找到**第一处内容级偏差**落在哪个 barrier 段
3. 再下钻到该段涉及的算子（MAC/VEC/LUT/REDUCE）
