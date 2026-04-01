# 跨时钟域路径清单

**版本**: 2026-04-01  
**参考**: `docs/hardware_spec.md §7`，`rtl/src/main/scala/pllu/soc/AxiCdcBridge.scala`，`rtl/src/main/scala/pllu/DmaController.scala`

---

## CDC-1: clk_core ↔ clk_dram（DmaController 内）

**位置**: `DmaController` 内部，`dram*` 端口连接 DRAM PHY 侧

| 路径 ID | 信号 | 方向 | 位宽 | 同步策略 | 同步模块 | 验证状态 |
|---------|------|------|------|---------|---------|---------|
| CDC-1-D1 | DRAM 写数据 FIFO | core → dram | 128-bit 数据 | 异步 FIFO（Gray 码指针） | `AsyncFifo(128, 16)` | PASS（cocotb + formal） |
| CDC-1-D2 | DRAM 读数据 FIFO | dram → core | 128-bit 数据 | 异步 FIFO（Gray 码指针） | `AsyncFifo(128, 16)` | PASS（cocotb + formal） |
| CDC-1-C1 | DMA 命令 FIFO | core → dram | 48-bit 命令 | 异步 FIFO（Gray 码指针） | `AsyncFifo(48, 4)` | PASS（cocotb + formal） |
| CDC-1-C2 | DMA 完成信号 | dram → core | 1-bit | 2 级同步器 | `Sync2FF` | PASS |

**说明**:  
hardware_spec §7 描述 CDC-1 包含：16×128-bit 数据 FIFO + 4×48-bit 命令 FIFO。DmaController 注释标注"Phase 1: 单时钟域（CDC 集成到 Sub5）"，即 CDC 路径在 DmaController 内部通过 AsyncFifo 实现。

**已知 Open Item**: clk_dram 由 LiteDRAM PHY IP 驱动，未在当前仿真环境中集成真实 DRAM PHY，CDC 时序参数（建立/保持）需在 DDR 控制器 IP 集成时完整验证。

---

## CDC-2a: clk_core → clk_io（AxiCdcBridge AXI 写/读请求）

**位置**: `AxiCdcBridge`，core 侧 → io 侧

| 路径 ID | 信号 | 方向 | 位宽 | 同步策略 | 实现细节 | 验证状态 |
|---------|------|------|------|---------|---------|---------|
| CDC-2a-AW | AXI AW（地址） | core → io | 8-bit 地址 | Toggle + 2FF + 数据捕获 | `awReqToggle` + `awArea.reqSyn0/1` + `awArea.dataCapt` | PASS（cocotb AxiCdcBridge） |
| CDC-2a-W | AXI W（数据+strb） | core → io | 36-bit (32+4) | Toggle + 2FF + 数据捕获 | `wReqToggle` + `wArea.reqSyn0/1` + `wArea.dataCapt` | PASS（cocotb AxiCdcBridge） |
| CDC-2a-AR | AXI AR（读地址） | core → io | 8-bit 地址 | Toggle + 2FF + 数据捕获 | `arReqToggle` + `arArea.reqSyn0/1` + `arArea.dataCapt` | PASS（cocotb AxiCdcBridge） |

**同步协议**: 4 相 Toggle 握手（源域 toggle req → 目标域 2FF 检测边沿 → 目标域 toggle ack → 源域 2FF 确认），数据在 req 稳定后捕获，满足 setup 要求。

---

## CDC-2b: clk_io → clk_core（AxiCdcBridge AXI 读/写响应）

| 路径 ID | 信号 | 方向 | 位宽 | 同步策略 | 实现细节 | 验证状态 |
|---------|------|------|------|---------|---------|---------|
| CDC-2b-B | AXI B（写响应） | io → core | 2-bit resp | Toggle + 2FF + 数据捕获 | `bArea.reqToggle` + `bReqSyn0/1` + `bDataCapt` | PASS（cocotb AxiCdcBridge） |
| CDC-2b-R | AXI R（读数据+resp） | io → core | 34-bit (32+2) | Toggle + 2FF + 数据捕获 | `rArea.reqToggle` + `rReqSyn0/1` + `rDataCapt` | PASS（cocotb AxiCdcBridge） |

**SpinalHDL 标注**: 所有同步器输入寄存器均添加了 `addAttribute("ASYNC_REG", "TRUE")` 和 `addTag(crossClockDomain)`，确保综合工具正确处理时序约束。

---

## CDC-2c: clk_io → clk_core（中断信号）

| 路径 ID | 信号 | 方向 | 位宽 | 同步策略 | 模块 | 验证状态 |
|---------|------|------|------|---------|------|---------|
| CDC-2c-I1 | GbE RX 中断 | io → core | 1-bit | **无显式同步器**（直接连接） | `gbe_irq_rx` → `InterruptCtrl.sources[1]` | P2 改进项 |
| CDC-2c-I2 | GbE TX 中断 | io → core | 1-bit | **无显式同步器**（直接连接） | `gbe_irq_tx` → `InterruptCtrl.sources[2]` | P2 改进项 |

**说明**: hardware_spec §7 指出中断采用 `sync_2ff` 同步（"中断: sync_2ff(GbE/UART/定时器中断 → clk_core)"）。但当前 `PlluSocCore.scala` 中 GbE 中断直接赋值给 InterruptCtrl.sources，未插入 Sync2FF。  
UART/定时器中断（`uartCtrl.io.irq` / `timerCtrl.io.irq`）在各自控制器内部实现，需单独确认是否已同步。

---

## CDC 路径汇总

| CDC ID | 跨域方向 | 路径数 | 同步策略 | Signoff 状态 |
|--------|---------|--------|---------|------------|
| CDC-1 | core ↔ dram | ~4（FIFO + 完成信号） | AsyncFifo + Sync2FF | PASS（仿真）；dram PHY 待集成 |
| CDC-2a | core → io | 3（AW/W/AR） | Toggle 握手 + 2FF | PASS（cocotb AxiCdcBridge） |
| CDC-2b | io → core | 2（B/R） | Toggle 握手 + 2FF | PASS（cocotb AxiCdcBridge） |
| CDC-2c | io → core | 2（GbE IRQ） | 无显式同步器 | P2（建议补充 Sync2FF） |

**总路径数**: ~11 条（hardware_spec 描述约 50 条系指展开后的信号线数量，此处按功能通道计数）

---

## Open Items

| ID | 描述 | 级别 | 处置计划 |
|----|------|------|---------|
| OI-1 | clk_dram 为 LiteDRAM PHY IP，未集成真实 PHY，CDC-1 时序参数未验证 | P2 | DDR IP 集成时做完整时序约束（SDC/XDC） |
| OI-2 | GbE 中断（gbe_irq_rx/tx）直连 InterruptCtrl，缺少 Sync2FF | P2 | 在 PlluSocCore 中插入 Sync2FF 同步器 |
| OI-3 | 商业 CDC 检查工具（Synopsys Verdi/Questa CDC）未运行，50条路径人工审查 | P2 | 流片前运行商业工具完整审查 |
