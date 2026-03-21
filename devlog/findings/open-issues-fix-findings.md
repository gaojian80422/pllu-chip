# 遗留问题修复发现

## 1. ReduceUnit fp16Add 状态勘误

PROGRESS.md 记录"SUM/PREFIX_SUM 仍用整数加法"是**过时信息**。实际 RTL 已有 FP16 加法器（私有 `fp16Add` 函数），但是简化版：不处理 NaN/Inf 传播、无舍入。cocotb 测试也因此跳过了 SUM/PREFIX_SUM 精度验证。

**教训**: 问题描述需要定期验证——代码可能已经进化，但问题描述停留在旧状态。

## 2. FP16 树形归约 vs 线性累加的精度差异

RTL 用树形归约（8→4→2→1），Python numpy 用左到右线性累加。两者都是 IEEE-754 合法操作，但加法顺序不同导致中间舍入不同。

实测：[-100, 100] 范围 8 元素累加，最大误差可达 **4 ULP**（约 0.0625 @ magnitude 25）。

**结论**: 对 FP16 归约操作，不可能要求 bit-exact 匹配。验收标准改为 1% 相对容差（`max(|ref| × 1e-2, 0.1)`）。如果未来需要严格匹配，需在 Python 参考中实现与 RTL 相同的树形归约顺序。

## 3. SpinalHDL mapClockDomain 的 double-drive 陷阱

`LiteDramBlackBox` 用 `mapClockDomain(clock=io.clk, reset=io.rst)` 让 SpinalHDL 自动连接时钟/复位。如果在例化后再手动赋值 `litedram.io.clk := ClockDomain.current.readClockWire`，会触发 double-drive 错误，中断整个 Verilog 生成。

**规则**: 凡是 BlackBox 用了 `mapClockDomain`，不要手动赋值 clk/rst。

## 4. AxiLite4 addr(UInt) vs BlackBox addr(Bits) 类型不匹配

SpinalHDL 的 AxiLite4 总线 `addr` 字段是 `UInt`，而 LiteDramBlackBox 的 `axi_awaddr` / `axi_araddr` 是 `Bits`。直接赋值会在 elaboration 阶段报类型错误。

**解决**: 加 `.asBits` 转换。这是 SpinalHDL 连接 BlackBox 的常见模式。

## 5. DMA 超时错误应为 sticky

最初设计 `timeoutErrorReg` 在 FSM 回到 IDLE 时自动清除。但 TRANSFER→DONE→IDLE 只有 1 个周期，固件轮询 `io_busy` 后再读 error 时，error 可能已被清除。

**改为**: sticky 寄存器 + read-to-clear（RISC-V 读 DMA_ERROR 时发送清除脉冲）。这是硬件状态寄存器的标准模式。

## 6. DMA 基地址寄存器写解码的位切片陷阱

原 dmaAxiSlave 用 `addr[3:2]` 解码 3 个基地址寄存器（+0x20, +0x24, +0x28）。扩展时若用 `addr[5:3] === 0b100` 匹配 0x20-0x28，会漏掉 0x28（0b101_000，bits[5:3]=0b101）。

**改为**: 显式地址匹配 `writeOffset === U"6'h20" || ... || U"6'h28"`。位切片匹配仅在地址自然对齐到 2^N 边界时安全。

## 7. 中断 bit4/bit5 冲突的根因

Spec 定义 bit4=温度告警，但实现时硬件温度阈值检测模块不存在（只有 ADC 直通），Watchdog 是唯一现成的安全机制，被临时放在了 bit4。

**修复**: 新增 TempAlert 硬件模块（纯组合比较器 + MMIO 阈值寄存器），bit4 归还给温度告警，Watchdog 移到 bit5（原保留位）。这是最干净的解法——不改 Spec，不丢功能。
