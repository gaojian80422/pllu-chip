# Step 52 Findings

## 背景

`step51` 已把 `pc367 / LUT_EXEC count=128` 的输入异常收口到 `R5[0x0000..]` 的低半块。此轮继续沿 `R5` 上游写回链追根，目标是区分：

- 是 LUT 读错；
- 还是 DMA 广播错；
- 还是更上游的本地 shard 生产链本身就没生成正确数据。

## 本轮已确认的关键结论

### 1. `pc367` 读到的坏数据只是传播结果，首个坏写入不在 LUT

- 新增 `output256_write_trace` 后可确认：
  - `pc367 LUT_EXEC` 之前，`R5[0x0000..0x00FF]` 的最后一轮显式写入来自 `DMA_REQ pc307`
  - 该 DMA 把 `L2_DIRECT offset=0` 的 8 个 16B block 广播回 `L1[0x0000..0x0070]`
- 进一步结合地址模式可看出：
  - `0x0000/0x0020/0x0040/0x0060` 是 4 个 PLLU local shard 的低 16B
  - `0x0010/0x0030/0x0050/0x0070` 是对应 shard 的高 16B
- 说明此前观察到的“每 32B 低半块损坏、高半块正常”并不是 LUT 自己造出来的，而是 **barrier refresh 前 local shard 就已经错了**。

### 2. Python 参考里同一阶段的 local shard 低半块来自 `MAC_START` 写回

- 在 Python 参考中补 `mac_trace` 后确认：
  - 首个相关 MAC 写回出现在 `stage=4 / pc=317 / input_addr=0`
  - 写回内容是非零 16B block，例如：
    - `1a31df37963828ba74b66326a92c06bc`
- 这条写回正是后续 `pc367 LUT_EXEC` 输入 block0 的上游来源。
- 因此当前问题已经不再是 `LUT_EXEC` 或 `DMA_REQ`，而是 **`MAC_START` 的 L1 写回链在 RTL 中没有产出与 Python 一致的 16B 结果块**。

### 3. `MAC_START` 的两个直接语义缺口已定位并部分修复

- 先前 RTL 中：
  - `Sequencer` 只在 `MAC_CONFIG` 当拍驱动 `io.mac.mode/outputMode`
  - `MAC_START` 当拍这些字段已经回到默认值 `0`
  - `PlluUnit` 的 MAC 写回条件 `macWriteEnableReg` 因而始终为 `0`
- 本轮修复：
  - 在 `Sequencer.scala` 中把 `MAC_CONFIG` 改为持久配置寄存器
  - 在 `PlluUnit.scala` 中补 `MAC_START -> input_addr` 的 slot6 L1 写回路径
  - `mac_trace` / `mac_event_trace` 可见：
    - `macArray.io.done` 已出现
    - `macWriteEnableReg=1`
    - `macWriteDone` 已能触发

### 4. 当前新的 P1 根因：`PlluUnit` 的 MAC 取数调度与 Python 参考的 FP16 `MAC_START(k=8)` 语义不一致

- 修复配置锁存与写回后，RTL 的 `mac_trace` 已不再缺失，但写回数据仍是：
  - `00000000000000000000000000000000`
- 这说明当前剩余问题不在“没写回”，而在“MAC 本体算出来就是错的”。
- 继续对照 `PlluUnit.scala` 与 `MacArrayV2.scala` 后确认，现有 RTL 仍有更深一层的结构性不匹配：

1. `PlluUnit` 直到本轮前仍直接用瞬时 `seq.io.mac.weightAddr/inputAddr` 驱动 `macRdAddr`，已先补锁存。
2. 即便地址锁存后，`mac_trace` 仍为全零，说明问题不只是一拍脉冲丢失。
3. `MacArrayV2` 的 FP16 路径要求在 `LOAD_WEIGHT` 状态逐行接收 8 行、每行 16B 的权重。
4. 但 `PlluUnit` 当前 MAC 读口调度仍然按旧假设只在固定 slot 上读少量固定地址，没有把 `FP16 k=8` 所需的连续权重/激活 block 正确流入 `MacArrayV2`。

- 当前直接证据：
  - `mac_event_trace=[[3, 338, 1, 0, 0], ...]`
  - `mac_trace=[[3, 338, 0, '00000000000000000000000000000000'], ...]`
  - 即：MAC 完成了，但产出为全零。

## 当前结论

本轮已经把 `pc367` 之前的 local shard 低半块异常，进一步收口到一个更上游、也更核心的 RTL 语义缺口：

- **`MAC_START` 的 FP16 取数/权重装载链没有按 Python 参考的 `k=8` 语义工作**

换句话说：

- `LUT_EXEC count=1`：已对齐
- `SET_LUT`：已对齐
- `DMA broadcast`：只是传播上游坏数据
- 当前 P1：**FP16 `MAC_START` 在 RTL 中虽然已经会 done + writeback，但实际读权重/激活并形成 8xFP16 结果的路径仍然错误**

## 下一步

1. 继续围绕 `pc317 MAC_START` 补 `mac_input/weight trace`，确认当前 `MacArrayV2` 在 FP16 模式下究竟读到了哪些 block
2. 在 `PlluUnit` 中实现与 Python 参考一致的 FP16 `MAC_START` 取数调度（至少覆盖 `k=8` 的连续权重/激活块）
3. 回归 `tiny-4`，目标是让 `mac_trace stage=4/pc=317` 先恢复非零并与 Python 对齐，再继续观察 `pc367 LUT_EXEC`
