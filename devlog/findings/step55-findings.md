# Step 55 Findings

## 背景

`step54` 已确认 `tiny-4` 模型级 RTL 回归通过，但还缺两件事：

1. 把 `lane_mask=0 => 0xFF` 的兼容语义固化成定向单元回归
2. 确认同步修正 Python 参考后，模型级主线仍稳定通过

## 本轮完成的收口

### 1. Python 参考 `sim/vec.py` 已与 RTL 对齐

- 之前虽然 RTL `VecAlu.scala` 已修成：
  - `lane_mask=0` 视为 `0xFF`
- 但 Python 参考 `sim/vec.py` 仍把 `lane_mask=0` 当成“全部屏蔽”
- 本轮修复：
  - `sim/vec.py` 中新增 `effective_mask = 0xFF if lane_mask == 0 else lane_mask`
  - 同步作用于：
    - 普通向量结果写回
    - `SCATTER` 特殊路径

### 2. 已补两条定向单元回归

- `test/cocotb_tests/test_vec_alu.py`
  - 新增 `test_lane_mask_zero_means_all_enabled`
- `test/cocotb_tests/test_vec_alu_fp32.py`
  - 把原先冲突的 `test_fp32_lane_mask_all_zero`
  - 改为 `test_fp32_lane_mask_zero_means_all_enabled`

它们分别验证：

- FP16 路径：`lane_mask=0x00` 时，`VecOp.MAX` 仍应全 lane 激活
- FP32 路径：`lane_mask=0x00` 时，`VecOp.ADD` 仍应全 lane 激活

### 3. 定向单测 + 模型级回归均已通过

已验证通过：

```bash
make SIM=verilator TOPLEVEL=VecAlu MODULE=test_vec_alu TESTCASE=test_lane_mask_zero_means_all_enabled SIM_BUILD=sim_build_vecalu_mask0

make SIM=verilator TOPLEVEL=VecAlu MODULE=test_vec_alu_fp32 TESTCASE=test_fp32_lane_mask_zero_means_all_enabled SIM_BUILD=sim_build_vecalu_fp32_mask0

make SIM=verilator TOPLEVEL=PlluClusterModelSim MODULE=test_pllu_cluster_model TESTCASE=test_tiny_single_token_matches_python_sim
```

其中模型级回归再次显示：

- `pre-trace hidden allclose passed`
- `tiny-4 RTL hidden match`
- `PASS=1 FAIL=0`

## 当前结论

到本轮为止，这条 bring-up / 硬化链已经完成了从：

- 结构性失效
- 到模型级恢复
- 再到定向单元回归固化

的完整闭环。

也就是说：

- `tiny-4` RTL 模型级路径：通过
- `lane_mask=0` 兼容语义：RTL + Python 参考 + 定向 cocotb 单测，全部对齐

## 下一步

1. 若继续硬化，可把 `tiny-4` 回归再扩到不同 token / position 组合
2. 若切回主线，可继续更大矩阵或 FPGA 方向推进
