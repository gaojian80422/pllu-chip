# Step 48: tiny-4 RTL bring-up 首个内容级偏差固定在 stage1 / imm=7696

## 本轮目标

在控制流、DMA、L2、R8 恢复链都基本对齐后，继续把问题前移到**首个内容级偏差**。

## 已确认对齐

### 1. 参考路径语义已修正

- `tiny` 现已明确 `has_attention=False`
- Python 参考不再错误走 attention 特殊路径

### 2. 关键 trace 已对齐

- barrier request / release / refresh
- `L2_STORE_V` 指令级 trace
- `L2_LOAD_V` 指令级 trace
- `DMA_REQ` 指令级 trace
- `DMA_REQ` 参数链
- `R8` 恢复链（值序列）

### 3. Sequencer L1/L2 握手已系统化

本轮前已经补齐：

- `LOAD_L1 / LOAD_L1_R / LOAD_L1_V / POP` 统一 readSync pending
- `STORE_L1 / STORE_L1_R / PUSH` 统一 seqGrant 提交
- `L2_STORE_V` 统一 stall 内读取 L1 向量、锁存后再发 L2 写请求

## 关键发现

### F1: 首个内容级偏差现在稳定出现在 barrier snapshot

当前测试最先失败在：

- `stage = 1`
- `imm = 7696 (0x1E10, RMS global reduce marker)`
- `pllu = 0`

对比：

- 16 维 local shard 中
  - **前 8 个元素**不一致
  - **后 8 个元素**仍与 Python sim 对齐

这把问题进一步收口为：

> **只影响低 128-bit（前 8×FP16）的一条内容生成路径。**

### F2: 该偏差发生在 barrier 64 / 128 之前

因为当前首个失配点在第二个 `7696` barrier 之后，
而 `64/128` refresh 之后的内容还没有进入比较，
所以当前应优先排查：

- 第一个 RMSNorm 路径后半段
- 特别是 `PC≈17 -> 172` 区间内、第二个 `0x1E10` 之前后的内容生成

### F3: `pllu0` output shard 的显式写入序列没有解释这次偏差

新增 `output_write_trace`（包含 DMA 到 output shard 的写）后发现：

- 在出问题的 `stage=1` 之前，
- 没有观测到能直接解释这前 8 个 lane 被改坏的 output-shard 显式写入

这说明偏差更可能来自：

1. **内部计算结果经反馈/向量路径落点内容不对**
2. 或某个隐式内容来源（不是普通 `STORE_L1`/DMA 写）

### F4: 只坏前 8 个元素，强烈指向低 128-bit 路径

这一模式与以下嫌疑高度匹配：

- `VecAlu` / `PlluUnit` 的低 128-bit 写回路径
- 或某条只作用于 chunk0（前 8 元素）的 reduce / vector 流

与之相对，
整块都同比例错的“全局标量错误”已经不太像当前主因。

## 当前判断

当前最值得优先怀疑的方向：

1. `PlluUnit` 中低 128-bit 的向量内容生成/写回路径
2. 第一段 RMSNorm 后半程、第二个 `0x1E10` 周围的 chunk0 专属处理
3. Python sim 中 `MAC_START` 自动写回 `input_addr` 与 RTL 实际 feedback 语义差异
   是否在该区间被微程序隐式依赖

## 下一步

1. 继续给 `stage=1` 之前的 low-128b 数据来源加 trace
2. 重点检查：
   - `PlluUnit` 低 128-bit 路径
   - `VEC FP32` 双字写回
   - `MAC_START` 结果使用语义
3. 争取把“哪次 low-128b 内容生成第一次错”定位到具体 PC
