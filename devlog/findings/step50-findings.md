# Step 50 Findings

## 背景

`step49` 结束时，`tiny-4` RTL vs Python sim 的首个数值分叉被收口到 `stage=3 / pc=295 / VEC_OP imm=18`。本轮继续沿 `slot272 -> slot278 -> LUT_EXEC` 数据链向上游追根，并在 `PlluUnit` 中补了 `LUT_EXEC` 的显式 L1 读/写路径。

## 本轮已确认的关键结论

### 1. `pc252` 前的首差不在整数 ALU，而在前一条 `LOAD_L1`

- 通过新增 `scalar_state_trace`，确认 `pc252` 执行前：
  - `R11/R12/R15` 与 Python 参考一致
  - 只有 `R10` 已经错误
- 结合反汇编，`R10` 的来源是：
  - `pc251: LOAD_L1 R10, R0, 2224`
- 说明 `pc252-257` 的整数链不是首犯，问题要继续回溯到 `slot278` 的内容生产。

### 2. `slot278` 的错误值来自 `pc250 LUT_EXEC`

- 继续追 `slot278` 后确认：
  - `pc248: STORE_L1 R11, R0, 2224` 先把 `R11` 写到 `slot278`
  - `pc250: LUT_EXEC R15, R15, 1`（此时 `R15=278`）应把 LUT 结果写回同一位置
  - `pc251` 再把 `slot278` 读回到 `R10`
- Python 参考在 `pc252` 前读到的是 LUT 结果；RTL 原先读到的却是旧的 `R11` 值，证明 RTL 之前根本没有实现 `LUT_EXEC` 的正式 L1 读/写语义。

### 3. 已补 `LUT_EXEC` 的 RTL 读算写状态机，验证它确实改变了失效模式

- 在 `PlluUnit.scala` 中新增了 `LutState`，实现：
  - `L1[srcAddr]` 读输入
  - 驱动 `lutUnit.exec_en`
  - `slot6` 上把结果写回 `L1[outAddr]`
- 回归后，`pc252` 前的 `R10` 不再保留旧 `R11` 值，而是变成了 `0`
- 这说明：
  - 新增的 `LUT_EXEC` 写回路径已经实际生效
  - 当前剩余问题不再是“没写回”，而是“LUT 自己算出来就是 0”

### 4. 当前 P1 根因：`SET_LUT` 只锁存了范围寄存器，根本没有把 LUT 表装进 `lutUnit.ramMem`

- 通过新增 `lut_trace`，抓到首个明确失配：
  - Python：`pc250`, 输入 `0x6241`, 输出 `0x38e0`
  - RTL：`pc250`, 输入 `0x6241`, 输出 `0x0000`
- 输入已经对齐，输出却为零，说明问题在 LUT 配置/表内容，而不是输入地址或写回地址。
- 进一步检查 RTL 发现：
  - `Sequencer` 会发出 `io.config.setLut`，并带 `lutAddr/lutCount`
  - 但 `PlluUnit` 当前并**没有**消费 `lutAddr/lutCount` 去流式读取 L1 并装载 `lutUnit.ramMem`
  - 现有实现只在 `SET_LUT` 当拍从 `l1Sram.io.macRdData` 锁存 `range_min/max/inv`
  - `lutUnit.io.load_en` / `load_addr` / `load_data` 没有形成真正的“遍历 count 个表项并装 RAM”的路径
- 因此，`LUT_EXEC` 虽然现在会执行，但查到的仍是全零/未初始化表项，输出自然变成 `0`

## 当前结论

本轮已经把 `stage=3 / pc=295` 的数值分叉进一步收口到一个明确、单点的 RTL 语义缺口：

- **`SET_LUT` 缺失正式的 L1 → LUT RAM 装表通路**

它是当前阻止 `tiny-4` RTL 与 Python sim 数值对齐的 P1 问题。下一步需要做的不是继续追 `slot272`/`slot278`，而是给 `SET_LUT` 实现完整的流式装表与完成握手，并统一 LUT 头部格式与 `range_inv` 语义。
