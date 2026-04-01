# 时钟域映射表

**版本**: 2026-04-01  
**参考**: `docs/hardware_spec.md §7`，`rtl/src/main/scala/pllu/soc/PlluSocCore.scala`

---

## 时钟域概览

| 时钟域 | 频率 | 来源 | 用途 |
|--------|------|------|------|
| `clk_core` | 500 MHz | PLL_core | PLLUs / Mesh / L2 / DMA(core侧) / RISC-V / AXI互联 / Barrier / 调试 |
| `clk_io` | 125 MHz | PLL_io | GbE MAC / UART / GPIO / 定时器 / SPI Flash |
| `clk_dram` | PHY驱动 | DRAM PHY | DRAM控制器 DFI 侧 / DMA(dram侧) |

---

## clk_core 域模块清单

| 模块 | Scala 类 | 生成文件 | 说明 |
|------|---------|---------|------|
| PlluUnit × 64 | `PlluUnit` | `PlluUnit.v` | 每个 PLLU 处理单元 |
| PlluCluster | `PlluCluster` | `PlluCluster.v` | 64 PLLU + 8×8 Mesh 集群 |
| MeshInterconnect | `MeshInterconnect` | `MeshInterconnect.v` | 片上 Mesh 互联 |
| L2Sram | `L2Sram` | `L2Sram.v` | 8MB 共享 L2 SRAM |
| DmaController (core侧) | `DmaController` | `DmaController.v` | DMA 描述符队列、FSM |
| DmaRequestArbiter | `DmaRequestArbiter` | `DmaRequestArbiter.v` | 64 PLLU DMA 请求仲裁 |
| RiscvSubsystem | `RiscvSubsystem` | `RiscvSubsystem.v` | RV32IMC 处理器 |
| AxiInterconnect | `AxiInterconnect` | `AxiInterconnect.v` | AXI 主从互联（4从机） |
| MmioDecoder | `MmioDecoder` | `MmioDecoder.v` | MMIO 地址译码（9外设） |
| RiscvSram | `RiscvSram` | `RiscvSram.v` | RISC-V 专用 SRAM (96KB) |
| GlobalCtrl | `GlobalCtrl` | `GlobalCtrl.v` | 全局控制寄存器 |
| InterruptCtrl | `InterruptCtrl` | `InterruptCtrl.v` | 8源中断控制器 |
| BarrierTree | `BarrierTree` | `BarrierTree.v` | 树形屏障同步 |
| PlluDebugBridge | `PlluDebugBridge` | `PlluDebugBridge.v` | PLLU 调试接口 |
| Watchdog | `Watchdog` | `Watchdog.v` | 看门狗定时器 |
| TempAlert | `TempAlert` | `TempAlert.v` | 温度告警 |
| AxiCdcBridge (core侧) | `AxiCdcBridge` | `AxiCdcBridge.v` | AXI CDC 桥 core 侧 |
| Sequencer | `Sequencer` | `Sequencer.v` | 指令序列器（每 PLLU） |
| MacArray | `MacArray` | `MacArray.v` | MAC 阵列（每 PLLU） |
| VecAlu | `VecAlu` | `VecAlu.v` | 向量 ALU（每 PLLU） |
| LutUnit | `LutUnit` | `LutUnit.v` | LUT 查表单元（每 PLLU） |
| ReduceUnit | `ReduceUnit` | `ReduceUnit.v` | 归约单元（每 PLLU） |
| L1Sram | `L1Sram` | `L1Sram.v` | L1 SRAM 64KB（每 PLLU） |
| MsgInterface | `MsgInterface` | `MsgInterface.v` | 消息接口（每 PLLU） |
| FeedbackMux | `FeedbackMux` | `FeedbackMux.v` | 反馈总线 Mux |

---

## clk_io 域模块清单

| 模块 | Scala 类 | 生成文件 | 说明 |
|------|---------|---------|------|
| UartCtrl | `UartCtrl` | `UartCtrl.v` | UART 控制器 |
| GpioCtrl | `GpioCtrl` | `GpioCtrl.v` | GPIO 控制器 |
| TimerCtrl | `TimerCtrl` | `TimerCtrl.v` | 定时器 |
| SpiFlashCtrl | `SpiFlashCtrl` | `SpiFlashCtrl.v` | SPI Flash 控制器 |
| AxiCdcBridge (io侧) | `AxiCdcBridge` | `AxiCdcBridge.v` | AXI CDC 桥 io 侧 |
| GbE MAC | LiteEth (外部IP) | `liteeth*.v` | GbE 以太网 MAC（SKIP） |

---

## clk_dram 域模块清单

| 模块 | 说明 |
|------|------|
| LiteDRAM PHY 侧 | DFI 物理接口，由 LiteDRAM IP 管理（外部 IP，未集成仿真） |
| DmaController (dram侧) | DMA 的 dram 端口，经 AsyncFifo 隔离 |

---

## CDC 边界模块

| 模块 | Scala 类 | 生成文件 | 说明 |
|------|---------|---------|------|
| AsyncFifo | `pllu.cdc.AsyncFifo` | `AsyncFifo.v` | 异步 FIFO，Gray 码指针同步 |
| Sync2FF | `pllu.cdc.Sync2FF` | `Sync2FF.v` | 2 级同步器，单 bit / Gray 码 |
| HandshakeSync | `pllu.cdc.HandshakeSync` | `HandshakeSync.v` | 4 相握手，低速控制信号 |
| PulseSync | `pllu.cdc.PulseSync` | `PulseSync.v` | Toggle 同步脉冲传递 |
| AxiCdcBridge | `pllu.soc.AxiCdcBridge` | `AxiCdcBridge.v` | 内嵌 Sync2FF 的 AXI CDC 桥 |

---

## 注意事项

1. `AxiCdcBridge` 并非复用标准 `HandshakeSync` 模块，而是直接内嵌了 Toggle + 2FF 同步器逻辑（与 HandshakeSync 原理等价）。
2. GbE 外部中断信号（`gbe_irq_rx`/`gbe_irq_tx`）来自 clk_io 域，经 `InterruptCtrl`（clk_core 域）直接采样——当前无显式 Sync2FF；该路径为低速异步中断，metastability 风险低但建议补充 Sync2FF（P2 改进项）。
3. `clk_dram` 域的 DDR PHY 控制器为外部 LiteDRAM IP，未在仿真中集成，CDC 功能验证依赖 IP 自身验证。
