# Step 86 — RT-TESTPORT-1 修复 (`test_l1_sram_extended` 端口名对齐)

## 问题

P1 **RT-TESTPORT-1** (Step 85 识别): `test_l1_sram_extended` 8 个用例在 Verilator + Icarus 全部 fail:

```
AttributeError: L1Sram contains no child object named io_dbgRdAddr. Did you mean: 'io_dbgAddr'?
```

`test_l1_sram_extended.py:34` 的 `reset_dut()` 写 `dut.io_dbgRdAddr = 0`, 但当前 RTL `rtl/src/main/scala/pllu/L1Sram.scala` 的 debug 端口已合并, 不再存在 `io_dbgRdAddr`。

## 根因

L1Sram 的 debug 端口契约在历史某次重构中统一:

| 老契约 (HEAD `dd96854e` 附近) | 新契约 (当前, L1Sram.scala:58-64) |
|------|------|
| `io_dbgRdAddr` (只读地址) | `io_dbgAddr` (读/写共用 16-bit 原始物理字节地址) |
| 无独立 WrReq/WrData | `io_dbgWrReq` + `io_dbgWrData [31:0]` (slot 7 支持 32-bit RMW 写) |

同目录 `test_l1_sram.py` 在重构时被同步更新 (已 PASS), 但 `test_l1_sram_extended.py` 被遗漏。

## 修复

只改 cocotb 测试, **不动 RTL** (RTL 是权威)。`test_l1_sram_extended.py::reset_dut()` 的 debug 端口初始化对齐新契约:

```diff
     dut.io_dbgRdReq.value = 0
-    dut.io_dbgRdAddr.value = 0
+    dut.io_dbgWrReq.value = 0
+    dut.io_dbgAddr.value = 0
+    dut.io_dbgWrData.value = 0
```

该测试文件内没有其他 debug 端口引用,扩展用例只是 reset 后便不触碰 debug 端口,所以仅需 reset 初始化同步即可。

## 验证

**RED** (修前):
```
cd test/cocotb_tests
make SIM=verilator TOPLEVEL=L1Sram MODULE=test_l1_sram_extended
# TESTS=8 PASS=0 FAIL=8 (每个用例均 AttributeError)
```

**GREEN** (修后):
```
make SIM=verilator TOPLEVEL=L1Sram MODULE=test_l1_sram_extended
# TESTS=8 PASS=8 FAIL=0 (419.01 ns sim-time)

make SIM=icarus    TOPLEVEL=L1Sram MODULE=test_l1_sram_extended
# TESTS=8 PASS=8 FAIL=0 (419.01 ns sim-time)
```

跨仿真器共享回归消除。

## 影响范围

- 改动: `test/cocotb_tests/test_l1_sram_extended.py` (`reset_dut()` 初始化块 4 行)
- 未改动: RTL / 其他 cocotb 测试 / Python 仿真器 / 编译器
- PROGRESS.md 的 "RTL cocotb 双仿真: Verilator 81/81, Icarus 81/81" 表需把 l1_sram_extended 从 P1 列移除 (留给下次 Step 整体更新)

## 问题分级更新

- P1 **RT-TESTPORT-1**: **已解决**
- P2 / P3 未触及
