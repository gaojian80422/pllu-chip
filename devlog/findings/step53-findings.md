# Step 53 Findings

## 背景

`step52` 已经把 `pc367` 前的异常收口到 `FP16 MAC_START(k=8)`。当时 RTL 已经能看到 `macArray.io.done` 和 `macWriteDone`，但 `mac_trace` 仍然全零，说明问题在 MAC 本体取数/执行链。

本轮继续围绕 `pc317 MAC_START` 追根，目标是把 FP16 MAC 从“有写回骨架”推进到“首个真实调用对齐 Python 参考”。

## 本轮已完成的修复

### 1. `MAC_CONFIG` / `MAC_START` 的控制语义已正式打通

- 在 `Sequencer.scala` 中把 `MAC_CONFIG` 改为持久锁存寄存器，后续 `MAC_START` 不再掉回默认 `mode=0/outputMode=0`
- 在 `PlluUnit.scala` 中继续保留 `MAC_START -> input_addr` 的 slot6 写回路径

### 2. 给 FP16 `MAC_START` 新增了独立于 `MacArrayV2` 的正式状态机

- 现有 `MacArrayV2` 对 W4A4/W4A8 的逐行装权接口是成立的，但与 `PlluUnit + L1Sram` 固定时隙在 FP16 `k=8` 路径上存在结构性错位
- 本轮在 `PlluUnit.scala` 中新增了专用 FP16 MAC 读算写状态机：
  - 逐个 `k` 读取 activation block
  - 逐行读取 8 条 FP16 weight row
  - 用 `Fp16Ops.fp16_to_fp32/fp32_mul/fp32_add` 做逐行 dot + FP32 累加
  - 最终把 8 lane 结果截断为 FP16 写回 `input_addr`

### 3. 明确禁止 FP16 MAC 与后续 `VEC_OP` 抢 `macRd` 端口

- 通过 `mac_req_trace` 确认：
  - `pc317 MAC_START` 后紧跟的 `pc319 VEC_OP` 会启动 `vhState`
  - `vhState === READ` 在 slot0/1 覆写 `l1Sram.io.macRdAddr`
  - 直接导致 `FP16 MAC row1` 读成 `addr=0/16` 的激活块
- 修复：
  - `Sequencer.scala` 对 `FP16 MAC_START` 显式进入 `stallWait=2`，等待 `mac.done`
  - 这样后续 `VEC_OP` 不再与自定义 FP16 MAC 并发抢口

## 本轮已确认的新结论

### 1. 第一个 `pc317 MAC_START` 已基本打通

- `mac_io_trace` 显示第一个 MAC 调用的：
  - activation block
  - 8 条 weight row
- 都已不再出现“row1 读成 act block / 全零”的问题
- `mac_trace` 的第一个条目也已不再是全零，说明：
  - FP16 MAC 的基础取数
  - 逐行累加
  - 写回到 `input_addr`
- 这三条主链已经通了

### 2. 当前最早的功能级差异已进一步前移到 `stage=3 / pc=368`

在临时按执行先后重排 trace 比较顺序后，可确认：

- 第一个 `MAC_START` 不再是最早的阻塞点
- 当前更早的差异收口到：
  - `stage=3`
  - `pc=368`
  - `LUT_EXEC count=128` 之前 / 之中的输入读块序列

当前现象：

- `lut_vec_read_trace` 在 stage3 就开始与 Python 参考分叉
- `output256_write_trace` 的首个内容差异也已经前移到 stage3 的 `pc368` 写回块
- 之后 `stage=4 / pc=475` 的第二次 `MAC_START` 输入全零，更多像是 stage3 差异继续向后传播的症状，而不是新的最早根因

### 3. 第二次 `MAC_START` 的 `act=0` 是后续症状，不再是最早根因

- 当前日志中仍可看到：
  - `stage=4 / pc=475` 的 `mac_trace` 为全零
  - 对应 `mac_io_trace` 的 act block 也为全零
- 但在本轮的时间线重排后，已经能看到 stage3 的 `LUT` 输入/输出先失配
- 因此 `pc475` 现在应视为**下游传播结果**，而不是继续盯的最早点

## 当前结论

本轮把问题从“FP16 MAC 自己全零”推进到了一个更精确的状态：

- **第一个 `FP16 MAC_START` 已基本打通**
- 当前新的最早根因已推进到 **`stage=3 / pc=368` 的 `LUT_EXEC count=128` 输入/输出链**

也就是说，之前困住 bring-up 的大块缺口已经被拆掉一层：

- `MAC_CONFIG` 控制锁存：已修
- `FP16 MAC_START` 基本取数/写回：已修
- `FP16 MAC` 与 `VEC_OP` 抢 `macRd`：已修
- 当前 P1：**`pc368` 前后的 `R5` block 序列仍与 Python 参考有早期分叉，需要继续沿 `lut_vec_read_trace / output256_write_trace` 往上游收口**

## 下一步

1. 重点检查 `stage=3 / pc=368` 前的 `R5` block 序列，确认 `lut_vec_read_trace` 的分叉是输入块生产错误还是 trace 记录粒度问题
2. 沿 `pc318 -> pc368` 之间的 `VEC_OP` 链继续回溯，找出第一个与 Python 不一致的 block 生产指令
3. 等 stage3 `pc368` 对齐后，再回看 `stage=4 / pc=475` 的第二次 `MAC_START` 是否自然恢复
