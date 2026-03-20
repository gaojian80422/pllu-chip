# Phase 1 Sub4: SoC集成设计

## 概述

Sub4将VexRiscv RISC-V处理器、AXI互联总线、全部外设集成为完整SoC子系统。完成后RISC-V可启动执行C固件，通过MMIO控制64个PLLU、配置DMA、处理中断、与Host通过GbE通信。

## 设计决策

| 决策 | 选择 | 理由 |
|------|------|------|
| VexRiscv集成 | SBT库依赖，SpinalHDL原生构造 | 灵活可配置，与项目技术栈一致 |
| LiteDRAM/LiteEth | Migen生成Verilog完整黑盒 | 验证真实IP接口 |
| AXI互联 | SpinalHDL AxiLite4CrossbarFactory | 成熟可靠，避免手写仲裁 |
| cocotb固件 | 总线级驱动为主 + 真实C固件端到端 | 兼顾速度和完整性 |
| 模块范围 | 全外设一次到位 | 13个Scala模块 + 2个Verilog黑盒 |
| 形式验证 | InterruptCtrl + AXI地址解码 + Watchdog BMC | 高收益低成本 |
| 实现方案 | 自底向上逐模块集成 | 与Sub1-Sub3一致，每模块独立可测 |

## 模块清单

### RISC-V子系统核心（4个模块）

| 模块 | 职责 | 复杂度 |
|------|------|--------|
| RiscvSram.scala | 96KB固件SRAM（AxiLite4 slave），支持hex初始化 | 低 |
| InterruptCtrl.scala | 8源固定优先级中断，pending/enable/clear寄存器，单根irq输出 | 中 |
| Watchdog.scala | 29-bit递减计数器@500MHz(约1秒)，超时触发全局复位 | 低 |
| RiscvSubsystem.scala | 组装VexRiscv + SRAM + 中断 + 看门狗，对外暴露AXI master | 中 |

### 总线（1个模块）

| 模块 | 职责 | 复杂度 |
|------|------|--------|
| AxiInterconnect.scala | CrossbarFactory，1 master → 多slave，地址解码按硬件规格MMIO表 | 中 |

### 外设控制器（6个模块）

| 模块 | 职责 | 复杂度 |
|------|------|--------|
| UartCtrl.scala | TX/RX 8B FIFO，波特率分频，AxiLite4 slave | 低 |
| GpioCtrl.scala | 3 LED输出 + 2输入(卡检测/复位按钮) + 温度ADC接口，方向寄存器 | 低 |
| TimerCtrl.scala | 32-bit自由运行计数器 + 比较匹配中断 | 低 |
| SdController.scala | SD 4-bit模式，命令/数据接口，512B扇区缓冲 | 中 |
| SpiFlashCtrl.scala | SPI Master，单字节收发，CPOL/CPHA可配 | 低-中 |
| AxiCdcBridge.scala | clk_core↔clk_io HandshakeSync桥，每外设独立一个 | 中 |

### 黑盒IP（2个Verilog）

| 模块 | 职责 |
|------|------|
| LiteDramBlackBox | Migen生成LPDDR5控制器，AXI slave + DMA native端口 |
| LiteEthBlackBox | Migen生成GbE MAC，AxiLite4 slave + RGMII物理引脚 |

### MMIO寄存器桥（2个模块）

| 模块 | 职责 | 复杂度 |
|------|------|--------|
| GlobalCtrl.scala | CHIP_ID/CHIP_STATUS/PLLU_ENABLE/PLLU_START/PLLU_STOP/ERROR_MAP/BARRIER_MASK/TEMPERATURE/WDT_RELOAD @ 0x8000_0000 | 中 |
| PlluDebugBridge.scala | 64个PLLU调试寄存器代理，addr[13:8]=pllu_id @ 0x8000_1000 | 中 |

## 地址映射与AXI拓扑

```
VexRiscv (IBus+DBus)
    | AxiLite4 Master
    v
AxiInterconnect (CrossbarFactory)
    +-- 0x0000_0000 --> RiscvSram (96KB)
    +-- 0x2000_0000 --> L2Sram (8MB, 已有模块AXI端口)
    +-- 0x4000_0000 --> LiteDramBlackBox (LPDDR5)
    +-- 0x8000_0000 --> MMIO总线
                          +-- 0x8000_0000 --> GlobalCtrl
                          +-- 0x8000_1000 --> PlluDebugBridge (64x256B)
                          +-- 0x8000_5000 --> DmaController (已有MMIO端口)
                          +-- 0x8000_6000 --> LiteEthBlackBox        [经AxiCdcBridge]
                          +-- 0x8000_7000 --> SdController           [经AxiCdcBridge]
                          +-- 0x8000_8000 --> SpiFlashCtrl           [经AxiCdcBridge]
                          +-- 0x8000_9000 --> UartCtrl               [经AxiCdcBridge]
                          +-- 0x8000_A000 --> GpioCtrl               [经AxiCdcBridge]
                          +-- 0x8000_B000 --> InterruptCtrl          [clk_core域，无需CDC]
                          +-- 0x8000_C000 --> TimerCtrl              [经AxiCdcBridge]
```

## 时钟域分配

| 时钟域 | 频率 | 模块 |
|--------|------|------|
| clk_core | 500MHz | VexRiscv, RiscvSram, AxiInterconnect, L2Sram, DmaController, InterruptCtrl, Watchdog, GlobalCtrl, PlluDebugBridge |
| clk_io | 125MHz | UartCtrl, GpioCtrl, TimerCtrl, SdController, SpiFlashCtrl, LiteEthBlackBox |
| clk_dram | PHY驱动 | LiteDramBlackBox (DMA侧已有CDC-1 async_fifo) |

### CDC路径

- **CDC-2 (clk_core<->clk_io)**: 每个io域外设独立一个AxiCdcBridge，内部用HandshakeSync处理AXI请求/响应。
- **中断CDC**: io域外设的中断信号经Sync2FF同步到clk_core后接入InterruptCtrl。

## 关键模块接口

### InterruptCtrl

```
寄存器: INT_PENDING(RO), INT_ENABLE(RW), INT_CLEAR(W1C)
io:
  axi     : AxiLite4 Slave        // MMIO @ 0x8000_B000
  sources : Bits(8 bits) input     // 8个中断源，电平触发
  irq     : Bool output            // (pending & enable) =/= 0
```

中断源映射: 0=DMA完成, 1=GbE接收, 2=GbE发送, 3=SD完成, 4=温度告警, 5=UART接收(原规格保留位，Sub4分配), 6=定时器, 7=PLLU异常。

### Watchdog

```
io:
  reload  : Bool input             // GlobalCtrl WDT_RELOAD写脉冲
  timeout : Bool output            // 超时 -> 全局复位
```

复位后自动使能，WDT_RELOAD写入时重置计数器。硬件规格无独立WDT_ENABLE寄存器。

29-bit递减计数器，2^29 / 500MHz ≈ 1.07秒。

### GlobalCtrl

```
寄存器 @ 0x8000_0000 (与hardware_spec.md §5完全对齐):
  +0x000 CHIP_ID       (RO,  32-bit) 硬编码常量
  +0x004 CHIP_STATUS   (RO,  32-bit) [0]=running,[1]=error
  +0x008 PLLU_ENABLE   (RW,  64-bit, 低32位+0x008/高32位+0x00C，写高位触发)
  +0x010 PLLU_START    (W,   64-bit, 写1脉冲)
  +0x018 PLLU_STOP     (W,   64-bit, 写1停止Sequencer)
  +0x020 ERROR_MAP     (RO,  64-bit)
  +0x028 BARRIER_MASK  (RW,  64-bit)
  +0x030 TEMPERATURE   (RO,  16-bit, °C×16，来自GpioCtrl温度ADC)
  +0x034 WDT_RELOAD    (W,   写任意值触发喂狗)
```

### PlluDebugBridge

```
io:
  axi         : AxiLite4 Slave    // 0x8000_1000, 64x256B=16KB
  debugAddr   : UInt(14 bits)     // [13:8]=pllu_id, [7:0]=reg_offset
  debugWrData : Bits(32 bits)
  debugWrEn   : Bool
  debugRdData : Bits(32 bits)
```

### AxiCdcBridge

```
io:
  axiIn  : AxiLite4 Slave  (clk_core域)
  axiOut : AxiLite4 Master (clk_io域)
```

内部: 写通道2对HandshakeSync，读通道2对HandshakeSync。延迟约4-8个clk_core周期。

### RiscvSram

```
io:
  axi : AxiLite4 Slave    // 96KB = 24K x 32-bit，支持hex初始化
```

## 外设控制器

### UartCtrl

```
4个寄存器 @ 0x8000_9000 (clk_io域, 与hardware_spec.md对齐):
  +0x000 UART_TX_DATA  (W)
  +0x004 UART_RX_DATA  (R)
  +0x008 UART_STATUS   (R, [0]=tx_ready,[1]=rx_valid)
  +0x00C UART_BAUD_DIV (RW)
io:
  axi, uart_tx, uart_rx, irq(rx_valid → 中断源#5)
```

8B TX/RX FIFO。默认115200 @ 125MHz -> BAUD_DIV=1084。

### GpioCtrl

```
3个寄存器 @ 0x8000_A000 (clk_io域):
  GPIO_OUT(RW), GPIO_IN(RO), GPIO_DIR(RW)
io:
  axi, gpio_out(3 bits), gpio_in(2 bits), temp_adc(16 bits input)
```

无中断，纯轮询。温度ADC输入经GpioCtrl采集后通过内部信号送到GlobalCtrl的TEMPERATURE寄存器。

### TimerCtrl

```
3个寄存器 @ 0x8000_C000 (clk_io域):
  +0x000 TIMER_COUNT (RO, 32-bit)
  +0x004 TIMER_CMP   (RW, 32-bit, 比较值→中断6)
  +0x008 TIMER_CTRL  (RW, [0]=使能,[1]=自动重装)
io:
  axi, irq(比较匹配)
```

注: hardware_spec.md中TIMER_COUNT标注"自由运行@500MHz"与时钟域表(clk_io=125MHz)存在矛盾。
本设计选择clk_io域(与时钟域表一致)，1ms tick → CMP=125000 @ 125MHz。需回填hardware_spec修正。

### SdController

```
7个寄存器 @ 0x8000_7000 (clk_io域, 与hardware_spec.md对齐):
  +0x000 SD_STATUS    (R,  [0]=card_detect,[1]=busy,[2]=error)
  +0x004 SD_CMD       (W,  SD命令)
  +0x008 SD_ARG       (RW, 参数)
  +0x00C SD_RESP      (R,  响应)
  +0x010 SD_DATA_ADDR (RW, 数据DMA地址)
  +0x014 SD_DATA_LEN  (RW, 16-bit长度)
  +0x018 SD_DATA_CTRL (W,  [0]=读,[1]=写)
io:
  axi, sd_clk, sd_cmd, sd_dat(4 bits), irq(传输完成)
```

4-bit模式，时钟初始化400kHz/正常25MHz，内部512B扇区缓冲。

### SpiFlashCtrl

```
4个寄存器 @ 0x8000_8000 (clk_io域, hardware_spec仅标注"标准SPI Flash控制器"，以下为Sub4补全定义):
  +0x000 SPI_DATA     (RW, 收发数据)
  +0x004 SPI_STATUS   (RO, [0]=busy,[1]=rx_valid)
  +0x008 SPI_CTRL     (RW, [0]=cs_n,[1]=cpol,[2]=cpha)
  +0x00C SPI_CLK_DIV  (RW, 时钟分频)
io:
  axi, spi_clk, spi_mosi, spi_miso, spi_cs_n
```

SPI Master，单字节收发，无中断。

## 验证策略

### cocotb单元测试（约73个）

| 模块 | 测试用例 | 数量 |
|------|---------|------|
| InterruptCtrl | 单源触发、多源优先级、enable屏蔽、W1C清除、全源并发 | ~8 |
| Watchdog | 正常喂狗不超时、停止喂狗超时复位、复位后立即递减、reload重置计数器 | ~4 |
| GlobalCtrl | 寄存器读写、64-bit分次写入原子性、PLLU_START/STOP脉冲、TEMPERATURE读取 | ~8 |
| PlluDebugBridge | 地址解码(PLLU 0/31/63)、读写往返 | ~5 |
| RiscvSram | AXI读写、字节使能、hex初始化 | ~4 |
| AxiCdcBridge | 跨域正确性、背靠背事务、复位恢复 | ~6 |
| AxiInterconnect | 地址解码全覆盖、非法地址SLVERR、并发仲裁 | ~8 |
| UartCtrl | TX波形、RX解析、波特率、FIFO满/空 | ~6 |
| GpioCtrl | 输出读回、输入采样 | ~3 |
| TimerCtrl | 自由计数、比较中断、清零 | ~4 |
| SdController | 命令响应、4-bit数据、时钟分频 | ~6 |
| SpiFlashCtrl | SPI时序、CPOL/CPHA、片选 | ~5 |
| LiteDramBlackBox | AXI读写、DMA并发 | ~4 |
| LiteEthBlackBox | MMIO访问、loopback | ~4 |

### cocotb集成测试（约8个）

| 测试场景 | 方式 | 描述 |
|---------|------|------|
| RISC-V启动 | 总线级 | VexRiscv从0x0取指执行NOP循环 |
| MMIO读写全覆盖 | 总线级 | 遍历所有MMIO地址验证读写 |
| 中断端到端 | 总线级 | 中断源->InterruptCtrl->VexRiscv irq |
| DMA配置->传输->中断 | 总线级 | MMIO写DMA_BASE->触发->完成中断 |
| PLLU启动序列 | C固件 | 写R2->PLLU_START->等待HALT中断 |
| GbE收发 | C固件 | lwIP初始化->TCP echo |
| UART echo | C固件 | 收发字节验证 |
| Watchdog复位 | C固件 | 不喂狗->验证系统复位 |

### 形式验证BMC（3个模块）

| 模块 | 属性 | 预计 |
|------|------|------|
| InterruptCtrl | pending只被sources置位/clear清除; irq=(pending&enable)!=0; 无丢中断 | depth=20, <10秒 |
| AxiInterconnect | 地址区间无重叠; 合法地址恰好命中一个slave; 非法地址SLVERR | depth=15, <30秒 |
| Watchdog | enable后计数器单调递减; reload重置最大值; 计数器=0时timeout拉高 | depth=20, <5秒 |

## 实现顺序

```
第1批（无依赖，可并行）:
  InterruptCtrl, Watchdog, RiscvSram, GlobalCtrl
  UartCtrl, GpioCtrl, TimerCtrl, SdController, SpiFlashCtrl

第2批（依赖第1批）:
  PlluDebugBridge, AxiCdcBridge

第3批（依赖第1-2批）:
  LiteDram/LiteEth Verilog生成 + BlackBox封装

第4批（依赖全部）:
  AxiInterconnect, RiscvSubsystem

第5批（验证收尾）:
  C固件工具链 + 集成测试 + 形式验证
```

## 文件组织

```
rtl/src/main/scala/pllu/soc/      # Sub4新增
  RiscvSubsystem.scala
  AxiInterconnect.scala
  AxiCdcBridge.scala
  RiscvSram.scala
  InterruptCtrl.scala
  Watchdog.scala
  GlobalCtrl.scala
  PlluDebugBridge.scala
  UartCtrl.scala
  GpioCtrl.scala
  TimerCtrl.scala
  SdController.scala
  SpiFlashCtrl.scala
  LiteDramBlackBox.scala
  LiteEthBlackBox.scala

test/cocotb_tests/                 # Sub4测试
  test_interrupt_ctrl.py
  test_watchdog.py
  test_global_ctrl.py
  test_pllu_debug_bridge.py
  test_riscv_sram.py
  test_axi_cdc_bridge.py
  test_axi_interconnect.py
  test_uart_ctrl.py
  test_gpio_ctrl.py
  test_timer_ctrl.py
  test_sd_controller.py
  test_spi_flash_ctrl.py
  test_litedram.py
  test_liteeth.py
  test_riscv_subsystem.py

test/formal/                       # Sub4 BMC
  interrupt_ctrl.sby
  axi_interconnect.sby
  watchdog.sby

external/                          # 外部IP
  litedram/generate.py + build/
  liteeth/generate.py + build/

firmware/                          # C固件
  Makefile, link.ld, start.S, main.c, mmio.h
```

## 验收标准

1. SoC可启动: VexRiscv从RiscvSram取指执行C固件
2. MMIO全通: 读写所有MMIO寄存器(全局控制/PLLU调试/DMA/中断/外设)
3. 中断链路: 8源中断触发->InterruptCtrl->VexRiscv，中断处理可执行
4. GbE连通: LiteEth loopback收发
5. UART连通: echo测试通过
6. Watchdog有效: 超时触发复位
7. 形式验证: InterruptCtrl + AxiInterconnect + Watchdog 三个BMC PASS
8. 全部cocotb通过: ~81个测试 + Sub1-Sub3回归不破坏
