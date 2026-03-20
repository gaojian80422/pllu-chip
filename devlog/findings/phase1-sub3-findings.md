# Phase 1 Sub3 存储系统 RTL 开发发现

## 形式验证

### SRAM 导致 z3 超时
含 `Mem` 的模块（即使 1KB/64×128-bit）会让 z3 在 step 0 卡住 >5 分钟。
**对策**: 为 grant 互斥等纯控制逻辑断言，使用不含 SRAM 的等价轻量 Verilog 包装器进行形式验证（L1Sram 采用此方案）。

### GenerateVerilogFormal NPE 修复
原有 `GenerationFlags.formal { formalConfig.generate(...) }` 模式在 SpinalHDL 1.12.0 + Scala App trait 下抛出 NullPointerException。
**解法**: 改用 `SpinalConfig(...).includeFormal` 后所有 formal 生成正常。

### assumeInitial 必须性
Gray 码 FIFO 等多寄存器不变量断言，需要 `assumeInitial(clockDomain.isResetActive)` 确保形式验证从复位状态开始，否则 BMC 在 step 1 即因任意初始状态失败。

### boolector Ubuntu 包太旧
Ubuntu 24.04 包的 boolector 是 1.5.118（2013年），不兼容现代 SymbiYosys 的 SMT-LIB 2 格式。需要 boolector 3.x 源码编译。

## cocotb 时序

### readSync 采样时机
SpinalHDL `mem.readSync(addr)` 在 posedge clk 采样地址，同周期 FallingEdge 数据稳定。cocotb 测试中在 RisingEdge 后的 FallingEdge 读取即可。

### 测试间 SRAM 状态泄漏
SRAM 内容在 reset 后不清零（正确的硬件行为）。cocotb 测试不能假设初始值为零，需显式写入已知数据后再验证。

## 设计决策

### BarrierTree 释放延迟
规格要求 6 周期释放延迟。实现为 5 级移位寄存器 + 1 级 arrivedReg latch = 精确 6 周期。初版用 6 级导致 7 周期延迟，调试后修正。

### L1Sram Seq 16-bit 读写跨时隙
Sequencer 的 16-bit read-modify-write 操作跨越 slot 6（读 128-bit）和 slot 7（修改+写回），利用了 Debug slot 的空闲周期。

### L2Sram Phase 1 简化
Phase 1 用全局固定优先级单端口仲裁（DMA>PLLU>RV），不做 bank 级并行。Phase 2 升级。

## 工具升级
- Verilator: 5.020 → 5.047 (源码编译最新版)
- boolector: 新安装 (1.5.118, Ubuntu 包，不兼容 SymbiYosys)
- bitwuzla: 新安装 (0.9.0 Python 模块，无 CLI)
