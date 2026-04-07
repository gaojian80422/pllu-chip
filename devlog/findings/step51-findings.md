# Step 51 Findings

## 背景

`step50` 已确认 `SET_LUT` 缺失正式装表通路，并且 `LUT_EXEC` 原先没有显式的 L1 读/写状态机。本轮继续沿该问题收口，目标是把 RTL 从“能触发 LUT”推进到“按编译器/参考实现完整执行 LUT 数据流”。

## 本轮已完成的修复

### 1. `SET_LUT` 的正式装表语义已接入 RTL

- 在 `PlluUnit.scala` 中新增 `LutLoadState`：
  - 从 L1 读取 LUT header
  - 锁存 `range_min/range_max/range_inv`
  - 通过 `lutUnit.io.load_en/load_addr/load_data` 把表项逐项装入 `lutUnit.ramMem`
- 在 `Sequencer.scala` 中让 `SET_LUT` 进入 `stallWait=7`，等待 `io.lut.done` 后再继续执行。

### 2. 运行时/编译器的 LUT 地址分配已统一

- 之前的关键错配：
  - 编译器把 `l1.lut_addr` 统一分配到 `L1Layout().lut_start = 0x7000`
  - runtime 却仍把 rsqrt/sigmoid LUT 写到旧地址 `0x0090/0x0100`
- 本轮修复：
  - `L1Layout` 新增 `lut_table_stride()` / `lut_addr_for(index)`
  - `l1_allocation_pass` 为同一层内的多个 LUT 调用顺序分配独立槽位
  - `run_inference.py` 改为按 `get_lut_sequence_for_model()` 的顺序把 LUT 写入对应 `lut_addr_for(i)`
- 结果：`SET_LUT` 的 header 与表项在 RTL trace 中已不再是全零。

### 3. 标量 `LUT_EXEC (count=1)` 已与 Python 参考对齐

- 通过 `lut_trace` 可确认：
  - `pc250 / count=1` 的输入和输出已经对齐
- 这说明：
  - `SET_LUT` 装表
  - `LUT_EXEC` 的标量 L1 读/写
  - header/range 参数锁存
 这三条基础链路已经打通。

## 当前最新首差

当前新的第一处功能级差异已经推进到：

- `pc367`
- `LUT_EXEC R5, R5, 128`
- 即 `count>1` 的向量 LUT 路径

### 已确认现象

通过新增 `lut_vec_trace / lut_lane_trace / lut_vec_read_trace`，确认：

1. `SET_LUT` header 和前 8 个表项在 RTL 中与参考一致
2. `count=128` 时，RTL 读入的输入块从第一个 block 开始就已异常
3. 异常模式非常稳定：
   - 地址 `0x0000, 0x0020, 0x0040, ...` 这些 block 只读到第 1 个 16-bit word，后 7 个 lane 全为 `0`
   - 地址 `0x0010, 0x0030, 0x0050, ...` 这些 block 读到的 128-bit 数据则是正常的
4. 因此 `lut_lane_trace` 中会出现：
   - lane0 输入非零，输出正常
   - lane1-lane7 输入全是 `0x0000`，输出退化成查表后的固定值（约 `0x3800`）

### 当前结论

剩余根因已不再是 LUT 单元本身，而是 **`pc367` 之前写入 `R5` 输入区的数据在 RTL 中已经呈现“每 32B 低半块损坏、高半块正常”的模式**。

这说明下一步需要继续沿 `R5[0x0000..]` 的上游生产链回溯，重点排查：

- 谁在 `pc367` 之前最后写入了这些 block
- 为什么 `0x0000/0x0020/...` 这些低半块只保留了 lane0，而 `0x0010/0x0030/...` 的高半块是完整的

## 结论

本轮已经把系统性 LUT 缺口从“根本没装表/没执行”推进到了“`count>1` 向量 LUT 的输入块在进入 LUT 前就已部分损坏”。

也就是说：

- `SET_LUT`：已打通
- `LUT_EXEC count=1`：已对齐
- 当前 P1：`pc367` 之前的 `R5` 输入区低半块内容错误，需要继续向更上游的写回路径收口
