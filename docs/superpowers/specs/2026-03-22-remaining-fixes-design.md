# 剩余问题修复设计 — 去SD+syncReset+PQ+DMA+MAC双缓冲

**日期**: 2026-03-22
**前置**: 全仓库审查V2(38项)+cocotb适配完成
**目标**: 修复剩余6项待解决问题，清理SD控制器

## 概述

6项修复按风险递增排序实施：

1. **syncReset使用** (P1, 低复杂度) — CDC基础修复，2行改动
2. **去掉SD控制器** (中复杂度) — 简化系统，删除为主
3. **PQ k编码验证** (低复杂度) — 确认RTL/sim一致性
4. **2D DMA溢出检测** (低复杂度) — 防御性增强
5. **DmaController 1D/2D去重** (中复杂度) — 代码质量重构
6. **MAC权重双缓冲** (高复杂度) — 性能优化

## 1. syncReset使用 (P1)

**问题**: PlluFpgaTop和PlluAsicTop中2FF同步复位器(syncReset_0/1)已构建但未接入coreClockDomain，当前使用异步复位，硅上复位释放有亚稳态风险。

**修复**:

**PlluFpgaTop.scala**: coreClockDomain的reset从resetRaw改为syncReset_1
```scala
val coreClockDomain = ClockDomain(
  clock = coreClk,
  reset = syncReset_1,  // 原: resetRaw
  config = ClockDomainConfig(resetKind = SYNC, ...)  // 原: ASYNC
)
```

**PlluAsicTop.scala**: 同理改用syncReset_1，同时rst_io_n也改用同步版:
```scala
val coreClockDomain = ClockDomain(
  clock = io.clk_core,
  reset = syncReset_1,  // 原: !io.rst_n
  config = ClockDomainConfig(resetKind = SYNC, ...)
)
// ...
socCore.io.rst_io_n := !syncReset_1  // 原: io.rst_n
```

## 2. 去掉SD控制器

**设计决策**: SD卡唯一用途是模型权重离线存储。GbE已是必须通道(推理数据流)，且GbE加载速度(~90MB/s)远快于SD(~20MB/s)。去掉SD简化系统。

**权重加载新路径**: Host PC → GbE TCP → RISC-V固件 → DMA → DRAM

**删除文件**:
- `rtl/src/main/scala/pllu/soc/SdController.scala`
- `test/cocotb_tests/test_sd_controller.py`

**修改文件**:

| 文件 | 改动 |
|------|------|
| `PlluSocCore.scala` | 删SdController实例化+AXI连接+中断源(原bit3) |
| `MmioDecoder.scala` | 删SD页面(0x7)路由，该地址返回DECERR |
| `PhysicalPorts.scala` | 删SdPort bundle |
| `PlluSimTop.scala` | 删SD IO端口 |
| `PlluFpgaTop.scala` | 删SD IO端口 |
| `PlluAsicTop.scala` | 删SD IO端口 |
| `GenerateVerilog.scala` | 删SdController生成行 |
| `Config.scala` | numIntSources: 9→8 |
| `GenerateVerilog.scala` | InterruptCtrl独立生成改回numSources=8 |
| `firmware/include/mmio.h` | 删SD相关宏定义 |
| `docs/hardware_spec.md` | 更新中断映射+启动流程+删SD寄存器表+面积微调 |

**中断源重新映射** (8源):
```
原: 0=DMA, 1=GbE_rx, 2=GbE_tx, 3=SD, 4=TempAlert, 5=Watchdog, 6=Timer, 7=PLLU_error, 8=UART
新: 0=DMA, 1=GbE_rx, 2=GbE_tx, 3=TempAlert, 4=Watchdog, 5=Timer, 6=PLLU_error, 7=UART
```

**PlluSocCore Cat()更新**:
```scala
interruptCtrl.io.sources := Cat(
  uartCtrl.io.irq,        // bit 7
  plluAnyError,            // bit 6
  timerCtrl.io.irq,        // bit 5
  watchdog.io.timeout,     // bit 4
  tempAlert.io.alert,      // bit 3
  io.gbe_irq_tx,           // bit 2
  io.gbe_irq_rx,           // bit 1
  dmaController.io.done    // bit 0
)
```

**启动流程更新**:
```
Stage 1 (0-20ms):   硬件上电 + PLL锁定 + DRAM初始化
Stage 2 (10-200ms): SPI Flash bootloader → RISC-V固件加载
Stage 3 (200-260ms): GbE lwIP/DHCP初始化
Stage 4 (Host连接后): Host通过GbE下载权重到DRAM (~45秒/4GB)
Stage 5:            推理循环
```

## 3. PQ k编码验证

**问题**: PriorityQueue RTL用 `kReg := io.k.resize(4) + 1`（编码0→k=1, 7→k=8），需确认sim层是否一致。

**方案**: 先读取sim/priority_queue.py确认k参数含义。如一致只补文档；如不一致统一为RTL的"编码值+1"约定。同时在hardware_spec.md的PQ_RESET说明中明确编码: "imm[2:0]=k编码值(0-7)，实际k=编码值+1(1-8)"。

## 4. 2D DMA溢出检测

**文件**: `rtl/src/main/scala/pllu/DmaController.scala`

**修复**: ROW_CHECK状态中，计算下一行地址后检查是否超范围:
```scala
// ROW_CHECK: 检测地址溢出
val nextSrcAddr = srcRowBase + srcStrideReg.resize(32)
val nextDstAddr = dstRowBase + dstStrideReg
when(rowCounter < numRowsReg) {
  // 检查L1地址溢出 (16-bit, 64KB)
  val l1Overflow = (方向涉及L1时) nextAddr > U(0xFFFF)
  when(l1Overflow) {
    errorReg := True  // 置error flag
    state := IDLE     // 中止传输
  }.otherwise {
    // 正常继续下一行
  }
}
```

具体溢出条件按方向判断：DRAM地址32位不会溢出，L1地址16位>64KB、L2地址23位>8MB时报错。

## 5. DmaController 1D/2D去重

**文件**: `rtl/src/main/scala/pllu/DmaController.scala`

**修复**: 将1D TRANSFER/WAIT_DATA和2D ROW_TRANSFER/ROW_WAIT_DATA中重复的方向switch逻辑提取为共享方法:

```scala
def doTransferStep(isWrite: Bool, direction: UInt,
                   dramAddr: UInt, l1Addr: UInt, l2Addr: UInt): Unit = {
  switch(direction) {
    is(U"2'b00") { /* DRAM→L1 */ ... }
    is(U"2'b01") { /* L1→DRAM */ ... }
    is(U"2'b10") { /* L2→L1 */  ... }
    is(U"2'b11") { /* L1→L2 */  ... }
  }
}
```

1D和2D的TRANSFER状态都调用此方法，消除~200行重复。

## 6. MAC权重双缓冲

**文件**: `rtl/src/main/scala/pllu/MacArrayV2.scala`, `rtl/src/main/scala/pllu/PlluUnit.scala`

**当前**: MacArrayV2有weightRegs(8×8)但只有一组。LOAD_WEIGHT必须在COMPUTE之前完成，不能overlap。

**修复**:
- MacArrayV2: 增加shadowWeightRegs(8×8) + activeBuf标志
- COMPUTE期间: 计算使用activeBuf指向的权重组，同时接受weightWr写入shadow组
- COMPUTE完成+kRemaining>0时: swap activeBuf，下一轮COMPUTE立即开始（无需等LOAD_WEIGHT）
- PlluUnit: MAC驱动逻辑适配——L1 MAC时隙在COMPUTE期间为下一个k块预加载权重到shadow

**接口变化**: 新增 `io.weightWrToShadow: Bool` 信号，区分写入active还是shadow。

**降级方案**: 如实施复杂度过高（PlluUnit时隙调度改动大），降级为只在MacArrayV2内部添加双缓冲寄存器+swap逻辑，PlluUnit的预加载时序留作后续优化。

## 验收标准

1. `pytest sim/test/` 全PASS（331测试不退化）
2. `sbt "runMain pllu.GenerateVerilog"` 编译通过
3. SD相关文件全部删除，grep -r "SdController\|sd_controller\|SdPort" 无残留
4. hardware_spec.md中断映射(8源)、启动流程(GbE下载权重)、面积一致
5. syncReset接入后resetKind=SYNC
6. PQ k编码RTL/sim一致，spec明确编码约定
