# Step 88: RT-ICARUS-XINIT 修复 — Icarus X 初值测试加固

## 任务

Step 85 识别出 P2 `RT-ICARUS-XINIT`: ~29 个 cocotb case 在 Icarus 失败 (Verilator 全 PASS), 错误形态 `ValueError: Can't convert LogicArray to int: it contains non-0/1 values`。根因: Icarus 默认 reg/wire 'X' 初值, Verilator 默认 0 初值掩盖了测试侧的未驱动输入问题。

本 Step 按"先 T (测试侧)、R (RTL) 类先停"原则处理。

## 复现 (修复前, Icarus)

| 模块 | Icarus 结果 | Verilator 对照 |
|------|-------------|----------------|
| `test_reduce_unit` | **1/15 (14 fail)** | 15/15 |
| `test_reduce_unit_extended` | **2/16 (14 fail)** | 16/16 |
| `test_l1_sram` | 12/13 (`test_debug_write_read_roundtrip` 1 fail) | 13/13 |
| `test_dma_controller` | **19/19 (已由 Step 87 同时修好 Icarus-only case)** | 19/19 |

`test_dma_controller` 的 Icarus-only 第 7 fail 在 Step 85 时已存在; Step 87 对 `test_dma_controller.py` 做的 shared-case 修复 (`_test_with_write_protection` 等) 一并覆盖了 Icarus-only case (两仿真器现在都是 19/19)。本 Step 保留 Step 87 的改动, 不再重做。

## 分类 (T vs R)

| 模块 / case | 根因 | 分类 |
|-------------|------|------|
| `test_reduce_unit` 全部 14 fail | `reset_reduce` 只驱动 `start/op/length/in_data`, 未驱动 `io_fp32_accum` / `io_inputFp32` / `io_outputFp32` / `io_in_data_hi`。Icarus 下这些输入 X → 组合路径上 `Mux(io.inputFp32, …)` 产出 X → `when(io.start) { resultReg := … }` 捕获 X → 测试 `safe_to_unsigned` 掩蔽为 0, 被后续数值断言打死 | **T** |
| `test_reduce_unit_extended` 同 | 同上, 共用 `reset_reduce` 模板 | **T** |
| `test_l1_sram::test_debug_write_read_roundtrip` | Icarus 对 SRAM memory 默认 'X'; 测试 `debug_write_32(0x200, …)` / `debug_write_32(0x204, …)` 只对 128-bit word 的 lane0/lane1 做 RMW, lane2/lane3 保持 X; `debug_read_128` 用 `int(dut.io_dbgRdData.value)` 直接转换整词, 被 lane2/lane3 的 X 触发。测试逻辑只检查 lane0/lane1, X 属于测试覆盖范围之外 | **T** |
| `test_dma_controller` Icarus-only 1 | 被 Step 87 的 shared-case 改动一并修好 (`test_dma_controller.py` 已通过) | **已覆盖 (Step 87)** |

RTL 侧 `ReduceUnit.scala` 的 `resultReg / resultFp32Reg / prefixOutReg / doneReg` 已全部 `init(…)`, 属于正确行为; `L1Sram.scala` 的 SRAM 是 memory 模型, Icarus 不初始化 memory 是正常语义, 测试不应假设读出未写入的 lane 有确定值。两个都不需要改 RTL。**无 R 类项**。

## 修复清单

### 1. `test/cocotb_tests/test_reduce_unit.py::reset_reduce`
在 reset 阶段显式驱动 `io_in_data_hi`, `io_fp32_accum`, `io_inputFp32`, `io_outputFp32` = 0。

### 2. `test/cocotb_tests/test_reduce_unit_extended.py::reset_reduce`
同上 (两个文件共用 reset helper 模板)。

### 3. `test/cocotb_tests/test_l1_sram.py::debug_read_128`
新增 `_safe_unsigned_bits` 辅助函数, 将 Icarus 的 'X' 位视为 0。`debug_read_128` 改用此辅助函数替代 `int(…)` 直转。caller 的断言只检查两个已 RMW 写过的 32-bit lane (`word0` / `word1`), X 仅出现在未写过的 lane2/lane3, 不影响测试意图。

## 验证 (修复后)

### Icarus (RED → GREEN)

```
test_reduce_unit           TESTS=15 PASS=15 FAIL=0   (14 → 0)
test_reduce_unit_extended  TESTS=16 PASS=16 FAIL=0   (14 → 0)
test_l1_sram               TESTS=13 PASS=13 FAIL=0   (1 → 0)
test_dma_controller        TESTS=19 PASS=19 FAIL=0   (Step 87 已修)
```

### Verilator (回归确认, 保持 GREEN)

```
test_reduce_unit           TESTS=15 PASS=15 FAIL=0
test_reduce_unit_extended  TESTS=16 PASS=16 FAIL=0
test_l1_sram               TESTS=13 PASS=13 FAIL=0
```

### 未修清单

无。本 Step 识别出的 Icarus-only X-init 问题全部在 T (测试侧) 层面解决, 无 RTL (R) 类问题上报。

## 改动文件清单

- `test/cocotb_tests/test_reduce_unit.py` — `reset_reduce` 补齐未驱动输入 (+11 行注释+驱动)
- `test/cocotb_tests/test_reduce_unit_extended.py` — 同上 (+10 行)
- `test/cocotb_tests/test_l1_sram.py` — 新增 `_safe_unsigned_bits` 辅助, `debug_read_128` 改用 (+26 行)
- `devlog/findings/step88-rt-icarus-xinit-fix.md` — 本文件

Step 87 的 `test_dma_controller.py` 改动保留不变 (本 Step 未再碰)。

## 问题分级更新

- P2 **RT-ICARUS-XINIT**: **已解决**, 可以从 PROGRESS.md "待解决 P2" 移除 (或标记 "Step 88 resolved")。

## 方法论要点

1. Icarus 'X' 初值暴露的真实问题是"**测试未驱动全部输入**", Verilator 默认 0 掩盖了。最佳工程实践: cocotb reset helper 必须枚举 RTL io bundle 的全部输入信号并显式置 0, 不要依赖仿真器默认行为。
2. memory (`Mem[…]`) 的 Icarus 'X' 初值是**正确语义**, 不应期待 RTL 给 memory 加复位; 测试若需要确定值应显式先写后读, 或用 safe-conversion 掩蔽未覆盖区域。
3. 调试双仿真器差异的通用套路: 先比对哪个仿真器 PASS, 再看 cocotb 报错 (ValueError vs AssertionError), 再读 RTL 确认 reg 是否有 init / 是 memory 还是普通 reg, 三步判定 T/R 类。
