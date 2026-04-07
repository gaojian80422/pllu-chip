# Step 44: RTL 模型 bring-up 基础设施搭建（tiny-4）

## 目标

让编译产物能在真实 RTL `PlluCluster` 路径上执行，不再只停留在 Python `sim/tile.py`。

## 已完成

### 1. 补齐 RTL bring-up 缺口

- `L1Sram` 新增 debug 32-bit 写入口（原始物理地址 + RMW）。
- `PlluUnit` 新增：
  - `L1_ADDR/L1_DATA` debug 寄存器；
  - 停机态寄存器写入（R1/R2/R3 等可从 debug 总线装载）。
- `firmware/include/mmio.h` 补齐 `REG_PLLU_L1_ADDR/L1_DATA` 宏。

### 2. 补齐 tiny 微程序实际使用但 RTL 缺失的 ISA

- `PUSH/POP`
- `LOAD_IMM16`
- `LOAD_L1_R`
- `STORE_L1_R`

这些指令在 `tiny` 编译产物中真实出现；未补齐前，RTL 模型 bring-up 不可能成功。

### 3. 新增模型级 RTL DUT 和 cocotb harness

- 新增 `PlluConfig.modelSim`：`4 PLLUs + 64KB L1`，避免现有 `sim` 配置的 `32KB L1` 与模型运行时固定布局冲突。
- `GenerateVerilog` 生成：
  - `PlluClusterModelSim`
  - `PlluSimTopModelSim`
- 新增 `test/cocotb_tests/test_pllu_cluster_model.py`
  - `test_debug_bootstrap_smoke`
  - `test_tiny_single_token_matches_python_sim`

### 4. 补齐现有 RTL 回归对新接口的兼容

- `test/cocotb_tests/test_l1_sram.py` 适配新 debug 端口。
- 新增 `test_debug_write_read_roundtrip`，验证 `L1Sram` debug write/read 正常。

## 实验结果

### 通过

- `python -m py_compile test/cocotb_tests/test_pllu_cluster_model.py`
- `make SIM=verilator SIM_BUILD=sim_build_l1sram TOPLEVEL=L1Sram MODULE=test_l1_sram TESTCASE=test_debug_write_read_roundtrip`
- `make SIM=verilator TOPLEVEL=PlluClusterModelSim MODULE=test_pllu_cluster_model TESTCASE=test_debug_bootstrap_smoke`

### 当前状态

- `tiny(num_pllus=4)` 已可在 `PlluClusterModelSim` 上：
  - 完成程序装载；
  - 执行到 `HALT`；
  - 跑出完整 barrier 序列。
- 但最终 hidden state 仍 **未与 Python sim 对齐**。

## 关键发现

### F1: 现有 `sim` 配置不能直接承载模型运行

`PlluConfig.sim` 的 `L1=32KB`，而运行时固定使用 `0x7E00` 参数表等 64KB 布局地址。
因此必须引入独立 `modelSim` 配置，而不能复用现有单元/集成回归配置。

### F2: 模型级 RTL bring-up 的首要缺口不是测试，而是装载入口

在 Step 44 前，RTL 侧缺少：

- L1 debug write
- 寄存器写
- 模型运行所需扩展 ISA

不先补这几项，任何 cocotb “模型测试”都会停在假 bring-up。

### F3: `tiny` 路径确实依赖 barrier 驱动的 full-input refresh

模型执行过程中能观测到 barrier request marker：

- `0x1E10`（RMS global reduce sync）
- `64`
- `128`
- `0`

其中 `64/128` 对应 Python `Tile` 中的 full-input refresh 触发点，testbench 已按 request 边沿补入 gather -> `L2 input_base`。

## 问题识别与分级

### P1 — OI-RTL-MODEL-1: tiny 模型 RTL 执行到 HALT，但 hidden state 仍与 Python sim 明显失配

**现象**

- `tiny` 模型在 `PlluClusterModelSim` 上能执行完整程序并停机；
- barrier request 序列与编译产物一致；
- full-input refresh (`64/128`) 已被 testbench 捕获并注入；
- 但最终 hidden state 仍与 Python sim 参考显著偏离。

**已排除**

- 模型装载入口缺失
- `PUSH/POP/LOAD_IMM16/LOAD_L1_R/STORE_L1_R` 缺失
- DMA `src/dst` 重复乘 `16`
- L1 debug write 不生效
- full-input refresh 完全未触发

**当前怀疑方向**

1. `L2_LOAD_V / L2_STORE_V / DMA_WAIT` 的 RTL vs testbench 时序语义仍有偏差
2. 仍存在一个或多个 Python sim 与 RTL 的执行语义差异（非缺失 opcode，而是已实现 opcode 的行为细节）
3. `0x1E10` 对应的 RMS global reduce 路径，虽然 Python `Tile` 无额外 glue，但 RTL 路径里仍可能存在某个系统级假设未满足

## 下一步建议

1. 在 `test_pllu_cluster_model.py` 中记录每次 `L2_LOAD_V/L2_STORE_V/DMA_REQ` 的地址序列，与 Python sim 的同 token trace 对齐。
2. 先收敛 `tiny token0 / layer0` 的首个偏差点，再决定是继续补 testbench glue，还是回到 RTL 模块级语义修正。
