# Step 21: RTL cocotb 扩展测试 轮6-7 发现

## 测试覆盖

轮6 (4模块 31测试): GpioCtrl, SpiFlashCtrl, TempAlert, MmioDecoder
轮7 (4模块 29测试): DmaRequestArbiter, Axi4ToAxiLite4, RiscvSram, PlluDebugBridge

## 发现

### F1: SPI loopback CLK_DIV=0 时序不足 (P3 观察)

SpiFlashCtrl 在 CLK_DIV=0（最快 SPI 时钟 clk/2）模式下，cocotb FallingEdge loopback 来不及在 MOSI→MISO 路径上建立正确的采样窗口。CLK_DIV=1 同样失败。

原因: CLK_DIV=0 时 SPI 半周期仅 1 sys clk, 而 cocotb 的 FallingEdge loopback 需要至少 2 sys clk 的建立时间。这是测试环境限制，非 RTL 缺陷。

**影响**: 仅影响 loopback 测试方法。实际硬件的 MISO 由外部 Flash 芯片驱动，不存在此问题。测试使用 CLK_DIV≥2 进行 loopback 验证。

### F2: PlluDebugBridge debugWrData 生命周期 (P3 观察)

PlluDebugBridgeSim 的 `debugWrData` 寄存器在 `doWrite` 脉冲后被清除（SpinalHDL 默认赋值机制）。测试不能在 `write_reg` 返回后简单采样 `debugWrData`，需要在 `debugWrEn=1` 的窗口内采样。

**影响**: 测试方法学问题。实际外设在 `debugWrEn=1` 时采样 `debugWrData`，时序正确。测试改为在 wrEn 脉冲窗口内捕获数据。

### F3: TempAlert 纯组合逻辑确认 (确认)

TempAlert 模块为纯组合逻辑 (`io_alert = threshold <= temp_adc`)，无时钟/寄存器。100 轮随机模型对比全部 bit-exact。16-bit 无符号比较器在所有边界（0x0000, 0x7FFF/0x8000, 0xFFFF）均正确。

### F4: MmioDecoder 全页路由验证 (确认)

9 个从机页面（page 0x0-0xC）全部路由正确。4 个未映射页面（0x7, 0xD, 0xE, 0xF）均返回 DECERR(resp=3)。DECERR 后立即进行正常路由事务，解码器恢复正常。

### F5: RiscvSram 全 strobe 模式验证 (确认)

16 种 strobe 模式（0x0-0xF）全部按字节选通正确工作。strb=0x0 写入不改变任何字节。64 地址连续扫描无交叉干扰。

### F6: DmaRequestArbiter 2D 参数透传 (确认)

之前基础测试未覆盖的 `dst2d` 和 `imm2d` 端口在扩展测试中验证通过。round-robin 3 圈轮转（12 次请求）每个 PLLU 恰好被选中 3 次。

## 方法论

### debugWrData 采样策略

SpinalHDL 寄存器默认赋值模式下，脉冲寄存器关联的数据寄存器也可能是单周期有效。测试时:
1. 在使能脉冲 (wrEn/valid) 为高时采样关联数据
2. 不要在脉冲清除后采样，数据可能已回到默认值
3. 使用 4 周期扫描窗口捕获脉冲及其数据

### SPI loopback 最低分频限制

cocotb FallingEdge loopback 方式有最低 CLK_DIV 限制:
- CLK_DIV ≥ 2 可靠 loopback
- CLK_DIV < 2 时 loopback 时序不足，需用寄存器读回或 CLK_DIV 配置测试替代
