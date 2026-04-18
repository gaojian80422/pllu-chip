# Step 89 — P2 RT-TEST-1 修复 (`_debug_read_l1_word32` 读 128-bit L1 word 高位字节采样时序 bug)

## Bug 描述

cocotb 辅助 `test/cocotb_tests/test_pllu_unit.py::_debug_read_l1_word32` (原 line 1549) 通过 PlluUnit 的 0x88 / 0x8C 调试端口读 32-bit L1 数据。原实现先写 `0x88` 设 `l1AddrReg = byte_addr`, 然后把 `io_debugAddr` 切到 `0x8C`, **hold 9 个 rising edge** 后采样 `io_debugRdData` 作为返回值。

Step 75 findings (devlog/findings/step75-rt-full-13-verification.md) 已观察到 "读取高位 128-bit word 时存在 RMW 地址自增 bug" 并把它降级为 P2。作者在 `_read_l1_block_fp32` (line 1807) 绕开了该 helper, "直接访问 L1 SRAM 内存, 不经过 debug 端口" — 这就是当前 workaround 的痕迹。

## 复现

本次修复同时加了 3 个新的 cocotb 回归用例 (追加在 `test_pllu_unit.py` 末尾):

| 用例 | 场景 | 修前 | 修后 |
|---|---|---|---|
| `test_debug_read_l1_word32_all_lanes_low_word` | word 0 四个 lane 分别写/读 | PASS (幸运) | PASS |
| `test_debug_read_l1_word32_high_bytes` | word 0 高 64-bit vs 低 64-bit lane | PASS (幸运) | PASS |
| `test_debug_read_l1_word32_cross_word` | word 0 填 0x0A…, word 1 填 0xB5…, 逐 lane 读回 | **FAIL** | **PASS** |

修前失败输出 (Icarus Verilog 12.0):

```
RT-TEST-1 cross_word low =[0xa0a0a0a, 0xa0a0a0a, 0xa0a0a0a, 0xa0a0a0a]
RT-TEST-1 cross_word high=[0xa0a0a0a, 0xa0a0a0a, 0xa0a0a0a, 0xb5b5b5b5]
AssertionError: high word read tainted
```

word 1 的 lane 0/1/2 竟然读到了 word 0 的 `0x0A0A0A0A`, 只有 lane 3 (最后一次采样) 偶然对齐到正确 slot 才读到 `0xB5B5B5B5`。word 0 的 lane 因目标 word 就是 mem[0], 即使采样采到"默认 sramAddr=0"的脏值也恰好等于正确值, 掩盖了 bug — 与 Step 75 观察完全一致。

## 根因

L1Sram 的 debug 读路径契约 (`rtl/src/main/scala/pllu/L1Sram.scala:58-276`):

- 自由运行 3-bit `slotCounter`, slot 7 是 debug 时隙。
- `dbgGrantReg := slotCounter === 7 && io.dbgRdReq && ...` (组合)
- `sramAddr := io.dbgAddr >> 4`  仅在 `dbgGrantReg` 当拍
- `sramRdData := mem.readSync(sramAddr)` — readSync 1 拍延迟
- **其他 slot**: `sramAddr` 默认 = 0, readSync 持续读 mem[0]

因此 `io.debugRdData` (组合 mux `l1AddrReg(3:2)` 从 `sramRdData` 选 32-bit lane) 只在 **slot 7 → slot 0 的那一拍** 输出目标 word 数据; 再下一拍 `sramRdData` 被 mem[0] 覆盖。

原实现 `hold 0x8C 持续 9 个 rising edge 后采样`:

- 9 rising edge 保证 slot 7 至少命中 1 次, 但 hold 结束的 slot 位置由初始 slot 对齐决定, 未必落在 slot 0。
- 读 word 0 时 "采样脏值" == mem[0] == 目标值 → 偶然通过。
- 读非 word 0 时, 如果采样 slot ∈ {1..7}, `sramRdData` = mem[0], 返回错误的 lane 值。

**这不是**地址自增步长 bug (Step 75 命名略偏); **本质是** L1 debug 读路径的 `sramRdData` settle 窗口只有 1 拍, 而辅助函数的"等 N 拍再采样"策略没有与 L1 slot 对齐, 导致采样 slot 漂移后读到 `sramRdData = mem[0]` 的残留值。

## 修复

只改 cocotb 测试 (**不动 RTL** — RTL 契约是权威, Step 86 同样原则):

```diff
 async def _debug_read_l1_word32(dut, byte_addr: int) -> int:
     await _debug_set_l1_addr(dut, byte_addr)
     dut.io_debugAddr.value = 0x8C
     dut.io_debugWrEn.value = 0
-    for _ in range(9):
-        await RisingEdge(dut.clk)
-    return int(dut.io_debugRdData.value) & 0xFFFFFFFF
+    # 推进到 slot 7 (debug slot), 再等 1 拍让 sramRdData settle 到 slot 0.
+    for _ in range(9):
+        await RisingEdge(dut.clk)
+        if int(dut.l1Sram.io_slotCounter.value) == 7:
+            break
+    else:  # pragma: no cover — RTL 契约破坏 fallback
+        raise RuntimeError(...)
+    await RisingEdge(dut.clk)  # slot 0: sramRdData = mem[dbg word]
+    return int(dut.io_debugRdData.value) & 0xFFFFFFFF
```

方案: 直接同步到 `l1Sram.io_slotCounter == 7`, 这意味着当前周期 dbgGrant 已组合为 True 且 `sramAddr` 已 latch 为目标 word; 下一拍 `sramRdData = mem[目标 word]`, `io.debugRdData` 组合 mux 出正确 lane, 立刻采样。采样完即不再 hold, 避免后续 slot 又触发 dbgRdReq 产生多余事务。

`io_slotCounter` 在 RTL 已作为 L1Sram 输出端口暴露 (`L1Sram.v:8`), PlluUnit 内部连为 `l1Sram_io_slotCounter` (`PlluUnit.v:274`), cocotb 可以直接通过 `dut.l1Sram.io_slotCounter` 访问, 不需要改 RTL。

## 测试 / 回归

Icarus Verilog 12.0:

```
TESTS=49 PASS=49 FAIL=0 SKIP=0 (test_pllu_unit, 72498 ns sim-time, ~12.3s real)
  + test_debug_read_l1_word32_all_lanes_low_word    PASS  (新)
  + test_debug_read_l1_word32_high_bytes            PASS  (新)
  + test_debug_read_l1_word32_cross_word            PASS  (新, 修前 FAIL)
  + test_mac_fp16_k1 / k8 / k64                     PASS
  + test_vec_op_fp32_input_fp16_*                   PASS
  + test_vec_scale_fp16_input_fp32_output           PASS
  + test_vec_add_fp32_input_fp32_output             PASS
```

Python 仿真器 (venv 3.11):

```
1816 passed, 40 skipped, 32 warnings in 6.27s
```

## 影响范围

- 改动: `test/cocotb_tests/test_pllu_unit.py` 
  - `_debug_read_l1_word32` (helper, ~1549) 重写, 同步到 slotCounter。
  - 新增 3 个 `@cocotb.test()` 用例覆盖 low / high 64-bit lane + 跨 word 场景。
- 未改动: RTL / Python 仿真器 / 编译器 / 其他 cocotb 测试文件。
- `_read_l1_block_fp32` 内部 "直接访问 L1 SRAM 内存, 不经过 debug 端口" 的 workaround 仍保留 (它走 `dut.l1Sram.mem[w]` 读 128-bit word, 功能完好且不依赖 debug port — 本次不做多余整改)。

## 问题分级更新

- **P2 RT-TEST-1**: ✅ **已解决** — 从 PROGRESS.md P2 列表移除 (留给下次 Step 批量更新 PROGRESS)。

## 方法论观察

- RTL 带固定时隙调度 (slot-wise 分配) 的 debug port, cocotb helper 必须 **同步到 slot** 而不是用"hold N 拍"的经验值; 后者在单点测试中容易通过 (对 mem[0] 的读测试天然幸运), 跨地址或 slot 漂移才暴露。
- 对 "hold N cycles 再采样" 的 helper, 最小 N 值 (覆盖一个 slot 周期) 实际是正确性临界值, 必须给出明确契约 / 注释, 或使用 slot 同步 primitive。
