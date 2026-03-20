# Phase 1 Sub4 SoC集成 — 发现

## SpinalHDL AxiLite4SlaveFactory API限制

1. **`factory.writeData()` 不存在**: SpinalHDL 1.12.0的AxiLite4SlaveFactory没有`writeData()`方法。W1C等需要写入数据的逻辑，需直接访问`io.axi.w.payload.data`并用AXI握手信号门控。

2. **AxiLite4CrossbarFactory 不存在**: SpinalHDL 1.12.0只有`Axi4CrossbarFactory`（全功能AXI4），没有AxiLite4版本。AxiInterconnect需手写地址解码器+路由FSM。

3. **`readAndWriteMemWordAligned` 不存在**: SRAM模块需手动实现AXI→Mem桥接。RiscvSram用4个独立byte-Mem实现字节选通，避免read-modify-write。

## SpinalHDL 信号命名

- **reset信号**: SpinalHDL生成`reset`（高有效），不是`resetn`。cocotb测试中`dut.reset.value = 1`为复位。
- **`master`关键字冲突**: `io.master`与SpinalHDL Bundle的`master()`方向标记冲突。改用`io.mst`/`io.slv`命名。

## AxiLite4SlaveFactory 脉冲寄存器时序

`AxiLite4SlaveFactory`的AW/W ready是组合逻辑（`factory_writeOccur`直接驱动）。脉冲寄存器（PLLU_START等）用`reg := 0`默认清零+`onWrite`条件赋值实现单周期脉冲。cocotb中握手周期N检测到fire，脉冲在N+1周期可见。

## AXI CDC桥设计

Toggle-based req/ack协议比HandshakeSync更适合双时钟域AXI桥：
- 源域toggle req + 2FF同步到目标域
- 目标域捕获数据 + toggle ack + 2FF同步回源域
- SpinalHDL跨域寄存器需`addTag(crossClockDomain)` + `ASYNC_REG`属性

## UartCtrl FIFO

SpinalHDL的`StreamFifo`接口复杂（Stream协议），对简单UART不适合。手动循环缓冲区（wrPtr/rdPtr/count + Mem）更可控。TX/RX各8字节深度。

## 行为模型测试策略

LiteDRAM/LiteEth等黑盒IP，用Verilog行为模型（简单AXI内存/MMIO寄存器）替代真实IP进行cocotb测试。行为模型只需正确实现AXI协议，不需要功能完整。cocotb通过`VERILOG_SOURCES=`参数指定行为模型路径。

## VexRiscv 集成三要点

1. **总线转换必须在 cpu.rework {} 内**: `setAsDirectionLess()` + `toAxi4*()` 创建 cpu 内部逻辑和新端口。从父组件调用会导致 HIERARCHY VIOLATION。参考 VexRiscvAxi4WithIntegratedJtag demo。

2. **中断端口保持原样、从父组件直接驱动**: `CsrPlugin.timerInterrupt/softwareInterrupt` 和 `ExternalInterruptArrayPlugin.externalInterruptArray` 是 cpu 的 `in()` 端口，不做 `setAsDirectionLess()`，直接通过 plugin 引用赋值。注意: `CsrPlugin.externalInterrupt` 由 ExternalInterruptArrayPlugin 内部驱动，父组件不需要也不能连接。

3. **IBus AR 需 m2sPipe() 打断组合环路**: VexRiscv 内部 `dBus.ready → pipeline hazard → iBus.cmd.valid` 与仲裁器 `forceFair(ibusWantRead) → dbusAwReady` 形成组合环路。在 IBus AR 通道加 m2sPipe() 寄存 valid/payload 即可打断（增加1拍取指延迟，不影响正确性）。

## 形式验证 past() 与 reset 的交互

SpinalHDL `past(io.xxx)` 内部生成的 `_zz_` 寄存器**不受reset控制**。reset期间采样到的输入值会在reset释放后的第一周期触发 `past()` 条件，导致断言假失败。所有使用 `past(signal)` 的形式断言均需加 `!past(clockDomain.isResetActive)` 守卫条件。

## Axi4Config 可选信号控制

SpinalHDL `Axi4Config` 默认启用所有AXI4可选信号（useId/useBurst/useLen/useSize/useLock/useCache/useQos/useProt/useRegion全为true）。对于不需要这些字段的适配器（如Axi4ToAxiLite4），显式设为false可使生成的Verilog极简（纯assign，无时钟）。

## riscv64-linux-gnu-gcc 编译RV32 bare-metal

系统没有 `riscv32-unknown-elf-gcc`，但 `riscv64-linux-gnu-gcc` (apt安装) 加 `-march=rv32imc -mabi=ilp32 -nostdlib -ffreestanding` 可正确编译RV32 bare-metal固件。链接器需 `-melf32lriscv` 指定32位ELF格式。
