# PLLU-T1 全仓库审查V2修复设计

**日期**: 2026-03-21
**范围**: Python仿真(~9,800行) + RTL SpinalHDL(~11,100行) + 固件 + 文档
**前置**: 6维度并行审查 → 5并行验证agent确认 → 排除8项误报

## 概述

全仓库审查发现44项问题，经逐一代码验证后排除8项误报，确认38项需修复。按严重性分3批实施：

- **第1批 (P0+P1)**: 10项核心修复 — 阻塞性bug和功能正确性
- **第2批 (P2+P3)**: 10项改进 — 设计债务和防御性增强
- **第3批 (Minor)**: 18项 — 代码质量、文档和测试改进

每批修复后验收：`pytest sim/test/` 全PASS + Verilog全量编译通过。

## 验证结果摘要

| 原编号 | 问题 | 验证结论 | 最终级别 |
|--------|------|---------|---------|
| C1 | PREFIX_SUM写回崩溃 | 确认 | P1 |
| C2 | LUT固定256条目 | 误报(设计约束) | 删除 |
| C3 | L2_STORE_V数据竞争 | 确认 | P1 |
| C4 | IRAM无写保护 | 降级(软件协议) | P2 |
| C5 | AsicTop DRAM stub | 误报(TODO占位) | P3 |
| C6 | UartCtrl RX死代码 | 误报(SpinalHDL MUX) | 删除 |
| C7 | 固件重复 | 降级(迁移遗留) | P3 |
| I1 | DMA_REQ_2D参数反转 | 确认 | P0 |
| I2 | Tile未调sync_error_status | 确认 | P1 |
| I3 | send_busy检查错端口 | 误报(逻辑正确) | 删除 |
| I4 | CAST_F16_I4写int8 | 确认 | P2 |
| I5 | V1 int32ToFp16 32级链 | 确认 | P1 |
| I6 | LUT流水线延迟 | 部分正确 | P3 |
| I7 | ReduceUnit纯组合 | 确认 | P1 |
| I8 | MacArray遗留代码 | 确认 | P2 |
| I9 | 2D DMA dstRowBase错误 | 确认 | P0 |
| I10 | L2 forceRvGrant覆盖DMA | 确认 | P1 |
| I11 | MsgInterface固定优先级 | 有意设计 | P3 |
| I12 | WAIT_DONE mask归零 | 误报(最后赋值正确) | 删除 |
| I13 | AxiCdcBridge多比特 | 误报(toggle安全) | P3 |
| I14 | Crossbar双接受 | 误报(wPendingSlave) | 删除 |
| I15 | TimerCtrl无W1C | 确认 | P1 |
| I16 | DmaReqArb组合信号 | 误报(正常设计) | 删除 |
| I17 | InterruptCtrl 8→9源 | 确认 | P1 |
| I18 | DMA MMIO spec不一致 | 设计选择 | P2 |
| I19 | 面积不一致 | 确认 | P2 |

**排除误报**: C2, C6, I3, I12, I14, I16 (6项删除) + C5, C7降级

---

## 第1批：P0+P1 核心修复 (10项)

### Task 1-1: I1 — DMA_REQ_2D 参数语义修复 (P0, sim)

**问题**: sim/dma.py `transfer_2d()` 使用打包编码（从 dst_val 的 `[15:8]=stride, [7:0]=row_width` 解析），但 spec v2.1 定义三个独立寄存器字段：`R[src1]=行宽, R[src2]=源步长, R[dst]=目标步长`。这不是简单的参数反转，而是从打包编码到独立寄存器的结构性变更。

**文件**:
- `sim/sequencer.py` — DMA_REQ_2D 回调参数
- `sim/dma.py` — `transfer_2d()` 签名从 `(dst_val, src_addr, dst_addr, ...)` 改为 `(row_width, src_stride, dst_stride, num_rows, ...)`
- `sim/pllu.py` — `_on_dma_req_2d` 回调适配
- `sim/test/test_dma.py`, `sim/test/test_bugfix_f4_f5_f6.py` — 测试适配

**修复**:
1. `sequencer.py` DMA_REQ_2D: 回调传 `(read_reg(dst), read_reg(src1), read_reg(src2), imm)`
2. `pllu.py` `_on_dma_req_2d(dst_val, src1_val, src2_val, imm)`: 解析为 `row_width=src1_val*16, src_stride=src2_val*16, dst_stride=dst_val*16`
3. `dma.py` `transfer_2d()`: 签名改为接收显式 `row_width, src_stride, dst_stride, num_rows, base_sel, direction`。不再从 dst_val 打包解析。
4. **基地址继承**: 2D DMA 的起始源/目标地址继承上一次 DMA_REQ 的锁存地址（`self.dma.last_src_addr`, `self.dma.last_dst_addr`），不再由 DMA_REQ_2D 指令提供。这与当前 `pllu.py` 的 `self.dma.last_direction`/`self.dma.last_base_sel` 继承机制一致。

**验收**: 现有2D DMA测试全部通过。

### Task 1-2: I9 — 2D DMA dstRowBase 初始化修复 (P0, RTL)

**问题**: DmaController.scala SETUP_2D 中方向01(L1→DRAM)和11(L1→L2)的 dstRowBase 错误初始化为 latchedL1Addr。

**文件**: `rtl/src/main/scala/pllu/DmaController.scala`

**修复**:
- 方向01 (L1→DRAM): `dstRowBase := latchedDramAddr.resize(16)` (原 `latchedL1Addr`)
- 方向11 (L1→L2): `dstRowBase := latchedL2Addr.resize(16)` (原 `latchedL1Addr`)

**关于dstRowBase宽度(16-bit)**: `dstRowBase` 是 `UInt(16 bits)`。对方向01，DRAM地址32位但实际存储的是偏移量（相对于DMA基地址寄存器），16位偏移×16粒度可寻址1MB，足够覆盖L1(64KB)范围内的行步进。ROW_CHECK中 `dramAddrReg := (dstRowBase + dstStrideReg).resize(32)` 会自动零扩展到32位再加基地址。对方向11，L2地址23位截断到16位同理——单次2D传输的行步进范围不超过1MB。若未来需要更大范围的2D传输，需扩展dstRowBase到32位。

**验收**: Verilog编译通过。

### Task 1-3: C1 — PREFIX_SUM 写回路径修复 (P1, sim)

**问题**: reduce_execute PREFIX_SUM 返回 `(np.ndarray,)` 元组，Sequencer 的 `_write_reg(dst, result[0])` 对 ndarray 执行 `val & 0xFFFF` 触发 TypeError。

**文件**:
- `sim/sequencer.py` — REDUCE_OP 处理增加 PREFIX_SUM 分支
- `sim/pllu.py` — 添加 `reduce_prefix_write` 回调

**修复**:
1. `sequencer.py` REDUCE_OP 处理中，检测 `isinstance(result[0], np.ndarray)` 时，调用 `reduce_prefix_write` 回调而非 `_write_reg`
2. PREFIX_SUM 不写寄存器（`_write_reg(dst, ...)` 不调用），结果数组通过回调写回L1
3. 写回地址为 `src1_addr`（与输入数据相同的L1地址，即原地覆写前缀和结果）
4. `pllu.py` 中 `reduce_prefix_write(addr, data_array)` 回调将 FP16 ndarray 转 bytes 写入 L1

**验收**: 新增 PREFIX_SUM 通过 Sequencer 执行的集成测试，验证 L1 中数据为正确的前缀和。

### Task 1-4: C3 — L2_STORE_V 数据竞争修复 (P1, RTL)

**问题**: L2写请求在L1数据锁存前发出，若L2先授予grant会写入脏数据。

**文件**: `rtl/src/main/scala/pllu/Sequencer.scala`

**修复**: stall期间L2请求添加guard:
```scala
io.l2.req := l2ReqReg && (!l2WrReg || l2WrDataLatched)
```

**验收**: Verilog编译通过。

### Task 1-5: I2 — Tile.run() 同步 error_status (P1, sim)

**问题**: Tile主循环未调用 sync_error_status()。

**文件**: `sim/tile.py`

**修复**: `run()` 每轮循环末尾对所有PLLU调用 `sync_error_status()`。

**验收**: 现有测试不退化。

### Task 1-6: I5 — int32ToFp16 CLZ 提取到 Fp16Ops (P1, RTL)

**问题**: V1的int32ToFp16用32级when链，V2已有CLZ优化版。

**文件**:
- `rtl/src/main/scala/pllu/Fp16Ops.scala` — 添加 int32ToFp16 方法
- `rtl/src/main/scala/pllu/MacArrayV1.scala` — 删除本地实现，调用 Fp16Ops
- `rtl/src/main/scala/pllu/MacArrayV2.scala` — 删除本地实现，调用 Fp16Ops

**修复**: 将V2的 `clz4/clz8/clz16/clz32 + int32ToFp16` 提取到 Fp16Ops object，V1/V2共用。

**验收**: Verilog编译通过，cocotb test_mac_array通过。

### Task 1-7: I7 — ReduceUnit 流水线化 (P1, RTL)

**问题**: 纯组合逻辑，3级FP16树形加法在500MHz下时序紧张。

**文件**: `rtl/src/main/scala/pllu/ReduceUnit.scala`

**修复**: 添加1级输出寄存器，所有归约操作变为2周期完成。`io.done` 延迟1拍（RegNext(io.start)）。

**Sequencer兼容性**: Sequencer的REDUCE_OP执行后通过WAIT_DONE(mask bit[3])等待done信号，因此从1周期变为2周期不影响Sequencer逻辑。**前提条件**: 所有使用REDUCE_OP的微程序必须在读取结果前有WAIT_DONE指令。实施时需grep所有.pllu测试程序和微码模板确认此约束。

**验收**: Verilog编译通过，cocotb test_reduce_unit通过。

### Task 1-8: I10 — L2 SRAM 优先级修正 (P1, RTL)

**问题**: forceRvGrant覆盖DMA优先级，违反spec "DMA>PLLU>RV"。

**文件**: `rtl/src/main/scala/pllu/L2Sram.scala`

**修复**:
```scala
val dmaGrant  = dmaHit                                          // DMA无条件最高
val plluGrant = plluHit && !dmaHit && !forceRvGrant
val rvGrant   = rvHit && !dmaHit && (!plluHit || forceRvGrant)
```

**设计理由**: DMA不受forceRvGrant影响，因为DMA传输是时间关键且长度有界的（最大16KB/次），不会导致RV无限饥饿。forceRvGrant仍保护RV免受PLLU连续访问的饥饿。

**验收**: Verilog编译通过，cocotb test_l2_sram通过。

### Task 1-9: I15 — TimerCtrl W1C 机制 (P1, RTL)

**问题**: matched标志只能通过disable清除，无W1C。

**文件**:
- `rtl/src/main/scala/pllu/soc/TimerCtrl.scala`
- `docs/hardware_spec.md` — 补充TIMER_CTRL bit[2]=W1C

**修复**: AXI-Lite写TIMER_CTRL时，若写入数据bit[2]=1则清除matched:
```scala
when(doWrite && writeOffset === 0 && axiWData(2)) {
  matched := False
}
```

**验收**: Verilog编译通过。

### Task 1-10: I17 — InterruptCtrl 源数修正 (P1, RTL)

**问题**: 默认参数numSources=8，但系统实际9源。GenerateVerilog独立生成用默认值。

**文件**:
- `rtl/src/main/scala/pllu/GenerateVerilog.scala` — 独立生成传 `InterruptCtrl(numSources = 9)`

**注**: 不修改InterruptCtrl的默认参数（保持8），仅在GenerateVerilog中显式传9。原因：默认值是通用组件的基线，PLLU-T1的9源是项目特定配置，应通过显式传参而非改默认值。PlluSocCore已正确传cfg.numIntSources。

**验收**: Verilog编译通过。

---

## 第2批：P2+P3 改进 (10项)

### Task 2-1: C4 — IRAM 写保护 (P2, RTL)

**文件**: `rtl/src/main/scala/pllu/Sequencer.scala`
**修复**: `when(io.iramWr && !running)` guard。

### Task 2-2: I4 — CAST_F16_I4 packed INT4 (P2, sim)

**文件**: `sim/pllu.py`
**修复**: INT4打包为4字节（每字节2 nibble）：
```python
packed = np.zeros(4, dtype=np.uint8)
for i in range(0, 8, 2):
    packed[i//2] = (result[i] & 0x0F) | ((result[i+1] & 0x0F) << 4)
self.l1.write_block(out_addr, packed.tobytes())
```

### Task 2-3: I8 — MacArray 遗留删除 (P2, RTL)

**文件**: `rtl/src/main/scala/pllu/MacArray.scala`, `rtl/src/main/scala/pllu/GenerateVerilog.scala`
**修复**: 删除MacArray.scala，移除GenerateVerilog中其生成行。

### Task 2-4: I18 — DMA MMIO spec 更新 (P2, doc)

**文件**: `docs/hardware_spec.md`
**修复**: DMA_REQ_SRC/DST/LEN/CTRL标记为"由ISA DMA_REQ指令触发，非RISC-V MMIO暴露"。

### Task 2-5: I19 — 面积数据统一 (P2, doc)

**文件**: `docs/hardware_spec.md`
**修复**: Section 1 面积更新为 ~40.8 mm² (6.4mm×6.4mm)。

### Task 2-6: C7 — 固件文件清理 (P3, firmware)

**文件**: `firmware/` 目录
**修复**:
- 将 `firmware/main.c` 内容合并到 `firmware/src/main.c`，删除顶层main.c
- 删除 `firmware/mmio.h`，保留 `firmware/include/mmio.h`
- 更新Makefile使用 `src/main.c` + `-I include/`
- `include/mmio.h` 寄存器类型统一为 `uint32_t*`

### Task 2-7: I6 — LUT 流水线注释修正 (P3, RTL)

**文件**: `rtl/src/main/scala/pllu/LutUnit.scala`
**修复**: 文件头注释从"2拍延迟"改为"3拍延迟(P0+RAM readSync+P1)"。

### Task 2-8: I11 — MsgInterface 仲裁文档化 (P3, RTL)

**文件**: `rtl/src/main/scala/pllu/MsgInterface.scala`
**修复**: 添加注释说明RX使用固定优先级（port 0最高）是有意设计。

### Task 2-9: I13 — AxiCdcBridge 协议断言 (P3, RTL)

**文件**: `rtl/src/main/scala/pllu/soc/AxiCdcBridge.scala`
**修复**: formal块添加 `assert(awBusy |-> stable(awDataHold))`。

### Task 2-10: C5 — PlluAsicTop stub 防御 (P3, RTL)

**文件**: `rtl/src/main/scala/pllu/platform/PlluAsicTop.scala`
**修复**: DRAM AXI stub的B通道补即时DECERR响应，R通道同理。

---

## 第3批：Minor 改进 (18项)

实施时逐一验证（审查agent可能有误判），确认后修复。

### Task 3-1: M1 — LUT inv_range 类型 (sim)
`sim/lut.py`: `__init__` 中 inv_range 改为 `np.float32`。

### Task 3-2: M2 — Loader 边界检测 (sim)
`sim/loader.py`: 添加显式层分隔标记字节，替代启发式peek检测。

### Task 3-3: M3 — barrier error sticky (sim)
`sim/pllu.py`: 添加 `clear_error()` 方法。

### Task 3-4: M4 — VecAlu 并行计算注释 (RTL)
`VecAlu.scala`: 添加注释说明综合器可优化未选路径。

### Task 3-5: M5 — LutUnit RAM 互锁断言 (RTL)
`LutUnit.scala`: formal块添加 `assert(!load_en || !exec_en)`。

### Task 3-6: M6 — Fp16Ops FTZ 文档 (RTL)
`Fp16Ops.scala`: 文件头添加flush-to-zero说明。

### Task 3-7: M7 — DmaController 1D/2D 去重 (RTL)
提取共享transferStep Area，减少~200行重复。

### Task 3-8: M8 — 2D DMA 地址溢出检测 (RTL)
ROW_CHECK添加溢出检测+error flag。

### Task 3-9: M9 — gbeAxiStub 去重 (RTL)
提取到 `pllu.soc.AxiStubs` object，三平台共用。

### Task 3-10: M10 — syncReset 使用 (RTL)
PlluFpgaTop/PlluAsicTop用syncReset_1作同步复位源。

### Task 3-11: M11 — Watchdog 文档修正 (RTL)
注释改为"触发中断，由软件决定是否复位"。

### Task 3-12: M12 — L2Sram 命名冲突 (RTL)
GenerateVerilog sim版改为 `L2SramSim`。

### Task 3-13: M13 — axi_helpers 超时 (cocotb)
`axi_helpers.py` 添加timeout参数，默认1000周期。

### Task 3-14: M14 — Makefile 工具链注释 (firmware)
添加 `CROSS ?=` 可覆盖 + 注释说明。

### Task 3-15: M15 — link.ld 命名统一 (doc)
`dev_guide.md` 中 `linker.ld` 改为 `link.ld`。

### Task 3-16: M16 — np.random.seed 迁移 (test)
6个文件迁移到 `default_rng()`。

### Task 3-17: M17 — 测试文件归位 (test)
7个测试从test_sequencer.py迁移到正确文件。

### Task 3-18: M18 — host runtime 注释 (meta)
`pyproject.toml` 添加Phase 2-3说明。

---

## 全局约束

1. **每批验收**: `pytest sim/test/ -v` 全PASS + `sbt "runMain pllu.GenerateVerilog"` 编译通过
2. **向后兼容**: 不引入新公开接口或改变测试语义
3. **文档同步**: 行为变更同步更新 hardware_spec.md
4. **RTL修改**: 相关cocotb测试通过
5. **Minor验证**: 第3批在修复前先确认问题是否真实存在
