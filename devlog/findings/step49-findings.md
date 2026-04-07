# Step 49 Findings

## 背景

在 `step48` 中，`tiny-4` RTL vs Python sim 的首个内容级偏差被固定在 `stage=1 / imm=0x1E10 / pllu0`。本轮继续沿事件轨迹向上游收敛，目标是把偏差从 barrier 快照推进到具体计算/搬运指令。

## 已确认并已修复的问题

### 1. 普通 FP16 `VEC_OP` 写回路径不完整

- 现象：Python 参考在早期 `VEC_OP` 会把 `out=L1[R[dst]*16]` 写回；RTL 仅 FP32 路径有成体系的读算写状态机，普通 FP16 `VEC_OP` 缺少正式 L1 写回语义。
- 修复：在 `PlluUnit.scala` 中补齐 FP16 `VEC_OP` 的 `L1 READ -> VecAlu -> slot6 writeback` 状态机，并把 `opcode/laneMask/outAddr` 一并锁存。
- 结果：首个内容偏差不再卡在 `stage=1` 的前 8 lane 残值问题。

### 2. `Fp16Ops` 的 subnormal 语义与 Python 参考不一致

- 现象：RTL 原实现采用 FTZ，`0x0003 * 1.0` 被冲成 `0`；Python / numpy 参考保持 subnormal。
- 修复：`Fp16Ops.scala` 中补齐 `fp16_to_fp32` / `fp32_to_fp16` 的 subnormal 路径，并让 `fp16_mul/add/sub` 统一通过 FP32 核心路径回落到 FP16。
- 结果：之前由 subnormal 导致的 `VEC_OP` 数值分叉已消除。

### 3. `REDUCE_OP` 的 RTL 语义与规格/参考实现不一致

- 规格：`REDUCE_OP dst,src1,imm` 的输入应为 `L1[R[src1]*16]`，结果在 `done` 后写回 `R[dst]`。
- 原 RTL 问题：
  - `PlluUnit` 把 `reduceUnit.io.in_data` 错接到 `fbReduceIn`，`seq.io.reduce.srcAddr` 实际未参与取数。
  - `Sequencer` 在发起 `REDUCE_OP` 同拍就使用 `io.reduce.result` 做寄存器写回，但 `ReduceUnit` 自身是 `start -> 下一拍 done` 的 2 拍单元。
- 修复：
  - 在 `PlluUnit.scala` 中新增 `ReduceState`，显式从 L1 读取 `srcAddr` 对应 128-bit 数据，再启动 `ReduceUnit`。
  - 在 `Sequencer.scala` 中把 `REDUCE_OP` 改为 stall，等待 `io.reduce.done` 后再把结果写回 `R[dst]`；`ARGMAX/ARGMIN` 的 `R[dst+1]` 延迟写回也迁移到 `done` 路径。
- 结果：大量 `REDUCE_OP` 的全零输入/全零结果被修复。

### 4. `L2_LOAD_V` 的 L1 写回可能丢拍

- 现象：原实现仅在 `io.l2.done` 当拍脉冲一次 `io.l1.writeVec`。若该拍不是 `slot6`，则写回静默丢失，后续紧跟 `REDUCE_OP` / `VEC_OP` 会读到 `0`。
- 修复：在 `Sequencer.scala` 中新增 `l2LoadDataReg`，`L2_LOAD_V` 在 `done` 后先锁存返回数据，持续等待 `io.l1.seqGrant`，拿到 `slot6` 后再真正写入 L1 并解除 stall。
- 结果：`L2_LOAD_V -> REDUCE_OP` 链路的大部分全零输入问题被消除。

## 当前最新首差

完成以上修复后，首个上游数值分叉进一步收口到：

- `stage=3`
- `pc=295`
- 指令：`VEC_OP R4, R4, R12, 18`
- 语义：`opcode=2(MUL), lane_mask=1`

当前对比结果：

- Python 参考：`A=d139...`, `B=0030...`, `result=d12d...`
- RTL：`A=913f...`, `B=0030...`, `result=9133...`

这说明：

- 控制流、barrier、DMA/L2 请求、`REDUCE_OP` 主体语义已经比 `step48` 明显更靠拢。
- 最新首差不再是“数据完全丢失”，而是更局部的 `slot272` 标量链在 `pc293-297` 附近生成了不同内容。

## 结论

本轮已经确认并修复了 4 个结构性根因：

1. FP16 `VEC_OP` 缺失正式写回路径
2. FP16 subnormal/FTZ 语义偏差
3. `REDUCE_OP` 输入源与 done 写回语义错误
4. `L2_LOAD_V` 写回 L1 丢拍

剩余问题已缩小到 `stage=3 / pc=295` 的 `slot272` 标量生产链，是进一步的局部数值差而非先前的系统级语义缺失。
