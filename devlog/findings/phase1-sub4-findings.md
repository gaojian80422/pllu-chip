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
