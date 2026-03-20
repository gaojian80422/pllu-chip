# RiscvSubsystem 设计

## 概述

RiscvSubsystem是VexRiscv RV32IMC CPU的薄封装，对外暴露单个AxiLite4 master端口。内部包含CPU核心、IBus/DBus合并仲裁器、AXI4→AxiLite4适配器、中断控制器和看门狗。RiscvSram和所有外设通过外部AxiInterconnect连接。

## 设计决策

| 决策 | 选择 | 理由 |
|------|------|------|
| 总线协议 | B方案：Axi4ToAxiLite4 adapter | 不改动15个已有AxiLite4模块，0延迟组合逻辑 |
| 封装范围 | 薄封装：只含CPU+arbiter+adapter+IntCtrl+WDT | 与硬件规格层次一致，RiscvSram/外设在外部 |
| VexRiscv配置 | Simple plugins(无缓存) | 控制面固件不需缓存，推理计算在PLLU侧 |
| IBus/DBus合并 | 手写Axi4SimpleArbiter | VexRiscv无内置合并器，DBus优先策略 |

## 新增模块

### Axi4ToAxiLite4 — AXI4→AxiLite4适配器

纯组合逻辑，0延迟。剥离AXI4的id/burst/len/size/qos/cache/prot信号，直连addr/data/strb/resp和valid/ready。

```
输入: Axi4 (32-bit addr, 32-bit data, id/burst/len/size/qos等)
输出: AxiLite4 (32-bit addr, 32-bit data, 只有strb)

映射:
  AW: addr直传, 丢弃id/burst/len/size/qos/cache/prot/region/lock
  W:  data/strb直传, 丢弃last
  B:  resp直传, 丢弃id
  AR: addr直传, 丢弃同AW
  R:  data/resp直传, 丢弃id/last

仿真断言: assert(len === 0) 确认无burst
```

### Axi4SimpleArbiter — 2-to-1 AXI4仲裁器

合并IBus(read-only)和DBus(read-write)为单个AXI4 master。

```
port0: IBus (只用AR/R通道)
port1: DBus (全部5通道)

仲裁策略: DBus优先，一次一个事务
状态机:
  IDLE → 检查DBus AW/AR → 检查IBus AR
  DBUS_WR → 转发DBus AW/W/B
  DBUS_RD → 转发DBus AR/R
  IBUS_RD → 转发IBus AR/R
  完成后回IDLE
```

### RiscvSubsystem — CPU薄封装

```
内部组件:
  VexRiscv (RV32IMC, Simple plugins, ExternalInterruptArray=8)
  Axi4SimpleArbiter (IBus+DBus → Axi4)
  Axi4ToAxiLite4 (Axi4 → AxiLite4)
  InterruptCtrl (8源, AxiLite4 slave) — 内部MMIO未连，irq直连CPU
  Watchdog (29-bit)

对外接口:
  axiMaster    : AxiLite4 Master → 连AxiInterconnect
  irqSources   : Bits(8 bits) input → 外部中断源
  wdtReload    : Bool input → 来自GlobalCtrl
  wdtTimeout   : Bool output → 全局复位

内部连线:
  VexRiscv.iBus → toAxi4ReadOnly() → arbiter.port0
  VexRiscv.dBus → toAxi4()         → arbiter.port1
  arbiter.output → Axi4ToAxiLite4 → io.axiMaster
  irqSources → InterruptCtrl.sources
  InterruptCtrl.irq → VexRiscv.externalInterruptArray(0)
  wdtReload → Watchdog.reload
  Watchdog.timeout → io.wdtTimeout
```

注意: InterruptCtrl的AXI slave端口在RiscvSubsystem内部未连接MMIO总线。RISC-V通过外部AxiInterconnect路由到0x8000_B000访问InterruptCtrl。这意味着InterruptCtrl实际应该放在外部而非内部。

**修正**: InterruptCtrl和Watchdog都放在外部（由Sub5 PlluTileTop连线）。RiscvSubsystem只含：VexRiscv + Arbiter + Adapter。

```
最终对外接口:
  axiMaster  : AxiLite4 Master → 连AxiInterconnect
  irq        : Bool input → 来自外部InterruptCtrl.irq
  timerIrq   : Bool input → 来自外部TimerCtrl（VexRiscv的machine timer中断）
```

## VexRiscv Plugin配置

```
IBusSimplePlugin(resetVector=0x00000000, cmdForkPersistence=true)
DBusSimplePlugin(catchAddressMisaligned=false, catchAccessFault=false)
CsrPlugin(CsrPluginConfig.smallest)
DecoderSimplePlugin
RegFilePlugin(SYNC)
IntAluPlugin
SrcPlugin(separatedAddSub=false)
FullBarrelShifterPlugin
HazardSimplePlugin(bypassExecute=true, bypassMemory=true, bypassWriteBack=true)
BranchPlugin(earlyBranch=false)
MulPlugin
DivPlugin
ExternalInterruptArrayPlugin(arrayWidth=8)
```

## 验证策略

### 单元测试

| 模块 | 测试 | 数量 |
|------|------|------|
| Axi4ToAxiLite4 | 写穿透、读穿透、burst断言 | 3 |
| Axi4SimpleArbiter | DBus写优先、IBus读、交替访问、并发仲裁 | 4 |

### 集成测试

| 测试 | 方式 | 描述 |
|------|------|------|
| CPU启动 | hex预加载 | RiscvSram预置NOP指令，验证axiMaster有AR请求 |
| 看门狗 | 无固件 | 不喂狗→wdtTimeout拉高 |
| MMIO写读 | C固件(Task17后) | 固件MMIO写→axiMaster输出正确地址/数据 |
| 中断响应 | C固件(Task17后) | 触发irq→CPU跳转中断向量 |

### 验收标准

1. Axi4ToAxiLite4: 写读穿透正确，burst=0断言不触发
2. Axi4SimpleArbiter: DBus优先仲裁，IBus不饿死
3. RiscvSubsystem: VexRiscv从地址0取指（axiMaster有AR请求）
4. 全部cocotb通过 + Sub1-Sub4回归不破坏
