# Step 77: RT-FULL-12b ReduceUnit FP32 输入/输出实施

## 背景
attention score seq_len>1 的 Q·K 累加需要 FP32 精度。前序 Step 76 定位 fullSim 残差 (max_diff=5.34) 归因于 REDUCE 无 FP32 路径。spec `2026-04-16-reduce-fp32-design.md` 完成, plan `2026-04-16-reduce-fp32.md` 执行。

## 实施要点

### RTL 变更
- **ReduceUnit**: 新增 `inputFp32`/`outputFp32`/`in_data_hi`/`result_fp32` 4 个端口。
  - 统一输入源 `fp32Elems` (Mux: inputFp32 ? 直接 FP32 : fp16_to_fp32(sumElems))
  - SUM 和 PREFIX_SUM FP32 树改用 `fp32Elems`（加 valid mask 变 `sumFp32Inputs`）。
  - 新增独立 FP32 MAX/MIN 3 级归约树（8→4→2→1, 用 `Fp16Ops.fp32_gt` 比较, ±FP32_INF 掩码）。
  - `sumResult` mux 修复：`inputFp32 || fp32_accum` 触发 FP32 路径（否则 FP16 SUM 树读到 FP32 位模式垃圾）。
  - `prefixOut` mux 同样 `inputFp32 || fp32_accum` 保护。
  - FP16 resultVal/Idx 在 inputFp32=1 时改用 FP32 树结果 + fp32_to_fp16 转换。
  - 输出寄存器 `resultFp32Reg` 与 `resultReg` 同时 latch。

- **PlluUnit FSM**: `ReduceState` 扩展为 `{IDLE, READ, READ_HI, COMPUTE, WRITE_BACK}`.
  - `READ_HI`: inputFp32 时读第 2 个 L1 word (byte 偏移 +16) 获取 FP32 elem 4-7.
  - `WRITE_BACK`: outputFp32ToL1 时等待 seqWrVec grant, 把 FP32 标量写回 `srcAddr`, lane 0 = scalar, 其余清零.
  - 新寄存器: `reduceInputFp32Reg`, `reduceOutputFp32ToL1Reg`, `reduceInputHiReg`, `reduceResultFp32Reg`, `reduceWritebackDone`.
  - done 信号: `Mux(outputFp32ToL1, writebackDone, reduceUnit.io.done)` — outputFp32ToL1 时推迟到 L1 写回后拉高。
  - 新增 WRITE 优先级: `reduceWrActive` 放在 LUT 写路径之后, 与其他写操作互斥。

- **SeqInterfaces/Sequencer**: `ReduceInterface` 增加 `skipRegWrite` (in Bool), 驱动为 `reduceOutputFp32ToL1Reg`. Sequencer reduce done 处理块包裹 `when(!io.reduce.skipRegWrite)` guard, 避免把 FP32 bit 模式截断写入 regfile。

### 关键坑点

1. **前向引用**: `reduceWrGrantPrev` 依赖 `reduceWrActive`, 后者依赖 `vecFp32WrActive` 等下方定义的变量。FSM switch 内直接引用 → SpinalHDL null pointer panic。解决: FSM 中 `WRITE_BACK` 状态为空（注释说明），state 跳转和 `writebackDone` 置位放在 seqWrVec 路径后的独立 `when(reduceWrGrantPrev)` 块中，照搬 LUT `lutWriteWordGrantPrev || lutWriteVecGrantPrev` 模式。

2. **FP16 SUM/PREFIX_SUM 树污染**: 之前 `sumResult` 只在 `fp32_accum=1` 时走 FP32 路径。inputFp32=1 时 FP16 sumElems 收到 FP32 位模式（拆分后前 16 bits 往往不是有效 FP16），做 fp16_add 是垃圾。修复: 显式 `io.fp32_accum || io.inputFp32` 触发 FP32 路径。同理 prefixOut mux。

3. **Python sim 写入尺寸**: sim 原本写 32 字节 (8×FP32)，RTL WRITE_BACK 只写 1 word (16 字节, lane0=scalar)。对齐后 1795 tests 全过。

### 验证
- cocotb PlluUnit: **46/46 PASS** (新增 8 个 REDUCE FP32 测试 + 38 个既有)
- Python sim 回归: 1795 passed, 0 failed
- RTL Verilog 生成: SpinalHDL 两个 GenerateVerilog App 均 success

### 新增 cocotb 测试覆盖
| 测试 | 路径 | 结果 |
|---|---|---|
| test_reduce_sum_fp32_in_fp32_out | inputFp32=1, outputFp32=1, SUM | RTL/PY 误差 <5e-7 |
| test_reduce_max_fp32_in_fp32_out | inputFp32=1, outputFp32=1, MAX | bit-exact |
| test_reduce_min_fp32_in_fp32_out | inputFp32=1, outputFp32=1, MIN | bit-exact |
| test_reduce_argmax_fp32_in | inputFp32=1, outputFp32=0, ARGMAX | idx=5, val=10.0 正确 |
| test_reduce_sum_fp32_in_fp16_out | inputFp32=1, outputFp32=0, SUM | FP16 截断误差 <0.02 |
| test_reduce_sum_fp16_in_fp32_out | inputFp32=0, outputFp32=1, fp32_accum=1 | bit-exact |
| test_reduce_max_fp32_in_fp16_out | inputFp32=1, outputFp32=0, MAX | fp32_to_fp16 误差 <0.01 |
| test_reduce_prefix_sum_fp32_in | inputFp32=1, PREFIX_SUM, 反馈总线 | halt OK |

## 下一步
- fullSim 64-PLLU attention 残差重新测量 (RT-FULL-12b 解除后 max_diff 应回到 ~1e-3 量级)
- 如 fullSim 仍有残差, 调查 pc=234 L1[0] embed 级小残差
