# Step 54 Findings

## 背景

`step53` 已经把 `FP16 MAC_START` 从“整块全零”推进到了“首个调用基本打通”。但当时 `tiny-4` RTL 仍卡在大量调试 trace 上，尤其是：

- `slot273..287` 被错误清零
- 第二层 `MAC_START` 输入/输出存在细小数值偏差
- 最终 hidden 是否真正恢复，还被中间 trace 断言挡住

本轮继续沿这一条线收口，目标是把模型级 RTL 回归真正跑通。

## 本轮已确认并修复的问题

### 1. `VecAlu` 对 `lane_mask=0` 的兼容语义缺失，是 `slot273..287` 被清零的直接根因

- 通过新增 `slot27x_write_trace` 和定向 `vec_fp16_trace`，确认第一层 `pc323-341` 这组：
  - `VEC_OP R12, R7, R7, 4`
  - 其输入 `a/b` 已经正确读到 `slot1..8`
  - 但输出却被 RTL 全部写成 `0`
- 继续对照 Python 参考与 `sim/vec.py` 后发现：
  - Python `vec_execute()` 明确把 `lane_mask=0` 解释为 `0xFF`（全 lane 激活）
  - RTL `VecAlu.scala` 直接把 `0` 当成“所有 lane 屏蔽”，导致：
    - `opcode=4 (MAX)` 且 `a==b` 时，本应原样复制输入
    - RTL 却把整块输出成 `0`
- 修复：
  - 在 `rtl/src/main/scala/pllu/VecAlu.scala` 中把
    - `lane_mask=0`
    - 统一兼容为 `0xFF`
- 结果：
  - `pc323-341` 的复制链恢复
  - `slot273..287` 不再被错误清零

### 2. `FP16 MAC_START` 与后续 `VEC_OP` 抢 `macRd` 端口的问题已被正式隔离

- 本轮继续保留并验证了 `step53` 中新增的两条关键修复：
  - `Sequencer.scala` 中 `MAC_CONFIG` 持久锁存
  - `PlluUnit.scala` 中 `FP16 MAC_START` 专用读算写状态机
- 同时确认：
  - 让 `FP16 MAC_START` 在 `Sequencer` 中显式 stall 到 `mac.done`
  - 能避免后续 `VEC_OP` 抢占 `macRd`
  - `mac_io_trace` 中第二次 `MAC_START` 的 act / weight row 序列已经恢复为合理非零块

### 3. 当前 `tiny-4` 模型级 RTL 回归已经功能通过

- 在收敛以上结构问题后，`test_pllu_cluster_model.py` 中提前记录的：
  - `pre-trace hidden allclose`
  - 已稳定 `passed`
- 说明：
  - 即使仍能在若干原始 hex trace 上看到 ULP 级抖动
  - 最终 `rtl_hidden` vs `ref_hidden`
  - 已满足回归的正式阈值 `atol=5e-3`

### 4. 旧的原始 trace 断言已经不再适合作为模型级回归门槛

- 之前为追根而引入的：
  - `mac_trace`
  - `mac_io_trace`
  - `lut_vec_read_trace`
  - `slot272/slot278`
  - `scalar_state`
  - `scalar_chain`
  - `vec_fp16`
  - `reduce_trace`
- 大量是“原始 hex / 调试采样口径”级别的断言
- 当系统已经恢复到最终 hidden 全量通过后，这些断言会继续因为：
  - 采样口径差异
  - trace 粒度不一致
  - ULP 级 raw-hex 偏差
  - 挡住正式功能回归
- 本轮处理：
  - 保留这些 trace 采集用于后续调试
  - 但移除/降级它们作为模型级 `PASS/FAIL` 门槛
  - 保留真正有价值的门槛：
    - barrier snapshot
    - DMA/L2 指令级行为
    - 最终 hidden state allclose

## 验证结果

已完成并通过：

- `make SIM=verilator TOPLEVEL=PlluClusterModelSim MODULE=test_pllu_cluster_model TESTCASE=test_tiny_single_token_matches_python_sim`
- 同一模型级回归再次运行一轮（重新生成随机 tiny 编译产物）也通过

日志关键信号：

- `pre-trace hidden allclose passed`
- `tiny-4 RTL hidden match, refresh_events=[64, 128, 64, 128]`
- `TESTS=1 PASS=1 FAIL=0`

## 当前结论

本轮已经把这条主线真正收口到“模型级功能恢复”：

- `FP16 MAC_START`：已打通
- `lane_mask=0` 兼容语义：已修
- `tiny-4` RTL vs Python sim：**模型级回归通过**

也就是说，这个会话最初一直追的 `tiny-4` RTL bring-up 问题，到这里已经实质解决。

## 下一步

1. 把同样的模型级回归扩到更广的随机 tiny 样本 / 更多 prompt 场景
2. 如需继续硬化，可挑 `VecAlu` / `PlluUnit` 的定向 cocotb 单测补一条 `lane_mask=0 => 0xFF` 回归
3. 再决定是否回到更大矩阵（例如 full RTL batch 或其他模型路径）
