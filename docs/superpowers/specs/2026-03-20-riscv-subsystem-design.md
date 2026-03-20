# RiscvSubsystem 设计

## 概述

RiscvSubsystem是VexRiscv RV32IMC CPU的薄封装，对外暴露单个AxiLite4 master端口。内部只含CPU核心、IBus/DBus合并仲裁器、AXI4→AxiLite4适配器。InterruptCtrl/Watchdog/RiscvSram及所有外设均在外部，由Sub5 PlluTileTop通过AxiInterconnect连接。

## 设计决策

| 决策 | 选择 | 理由 |
|------|------|------|
| 总线协议 | B方案：Axi4ToAxiLite4 adapter | 不改动15个已有AxiLite4模块，0延迟组合逻辑 |
| 封装范围 | 薄封装：只含CPU+arbiter+adapter | InterruptCtrl/Watchdog需通过MMIO访问，必须在外部AxiInterconnect |
| VexRiscv配置 | Simple plugins(无缓存) | 控制面固件不需缓存，推理计算在PLLU侧 |
| IBus/DBus合并 | 手写Axi4SimpleArbiter | VexRiscv无内置合并器，DBus优先+公平性保护 |

## 时钟与复位

- 时钟域：clk_core (500MHz)，RiscvSubsystem全部在此域
- 复位：异步复位，高有效（SpinalHDL默认）
- 外部中断CDC：irq和timerIrq来自外部，如果源在clk_io域则需经Sync2FF后再输入RiscvSubsystem。CDC由PlluTileTop负责，RiscvSubsystem假定输入已同步到clk_core

## 新增模块

### Axi4ToAxiLite4 — AXI4→AxiLite4适配器

纯组合逻辑，0延迟。剥离AXI4的id/burst/len/size/qos/cache/prot信号，直连addr/data/strb/resp和valid/ready。

```
输入: Axi4 (32-bit addr, 32-bit data, id/burst/len/size/qos等)
输出: AxiLite4 (32-bit addr, 32-bit data, 只有strb)

映射:
  AW: addr直传, valid/ready直连, 丢弃id/burst/len/size/qos/cache/prot/region/lock
  W:  data/strb直传, valid/ready直连, 丢弃last
  B:  resp直传, valid/ready直连, 丢弃id
  AR: addr直传, valid/ready直连, 丢弃id/burst/len/size/qos/cache/prot/region/lock
  R:  data/resp直传, valid/ready直连, 丢弃id/last

  IBus端toAxi4ReadOnly()只产生AR/R通道，AW/W/B自动不活跃（valid=0）

仿真断言: assert(aw.len === 0 && ar.len === 0) 确认无burst
```

### Axi4SimpleArbiter — 2-to-1 AXI4仲裁器

合并IBus(read-only)和DBus(read-write)为单个AXI4 master。

```
port0: IBus (只用AR/R通道，AW/W/B悬空)
port1: DBus (全部5通道)

仲裁策略: DBus优先 + 公平性保护
  - DBus有请求时优先服务
  - 连续授权DBus超过4次后，强制授权IBus一次（防饿死）
  - 一次只服务一个完整事务(no interleaving)

状态机:
  IDLE → 检查DBus AW/AR → 检查IBus AR (含公平性计数器)
  DBUS_WR → 转发DBus AW/W → 等B响应 → IDLE
  DBUS_RD → 转发DBus AR → 等R响应 → IDLE
  IBUS_RD → 转发IBus AR → 等R响应 → IDLE
```

### RiscvSubsystem — CPU薄封装

```
内部组件（仅3个）:
  VexRiscv (RV32IMC, Simple plugins)
  Axi4SimpleArbiter (IBus+DBus → Axi4)
  Axi4ToAxiLite4 (Axi4 → AxiLite4)

对外接口:
  axiMaster  : AxiLite4 Master (32-bit addr/data) → 连AxiInterconnect
  irq        : Bool input → 来自外部InterruptCtrl.irq（已同步到clk_core）
  timerIrq   : Bool input → 来自外部TimerCtrl（已同步到clk_core）

内部连线:
  VexRiscv.iBus → toAxi4ReadOnly() → arbiter.port0 (read-only)
  VexRiscv.dBus → toAxi4()         → arbiter.port1 (read-write)
  arbiter.output → Axi4ToAxiLite4 → io.axiMaster
  io.irq → VexRiscv.externalInterruptArray
  io.timerIrq → VexRiscv.timerInterrupt
```

## VexRiscv Plugin配置

```
IBusSimplePlugin(
  resetVector = 0x00000000,      // RiscvSram起地址
  cmdForkPersistence = true      // AXI4转换必需
)
DBusSimplePlugin(
  catchAddressMisaligned = false,
  catchAccessFault = false
)
CsrPlugin(CsrPluginConfig.smallest)   // 最小CSR：mstatus/mie/mtvec/mepc/mcause
DecoderSimplePlugin
RegFilePlugin(SYNC)
IntAluPlugin
SrcPlugin(separatedAddSub = false)
FullBarrelShifterPlugin
HazardSimplePlugin(bypassExecute=true, bypassMemory=true, bypassWriteBack=true)
BranchPlugin(earlyBranch = false)
MulPlugin                              // RV32M硬件乘法
DivPlugin                              // RV32M硬件除法
ExternalInterruptArrayPlugin(arrayWidth = 8)  // 8个外部中断源
```

注: VexRiscv的CsrPlugin.smallest包含machine timer interrupt处理（mie.MTIE/mip.MTIP）。timerIrq输入连接到VexRiscv的timerInterrupt引脚，CPU通过CSR自动处理。不需要额外的TimerInterruptPlugin。

## 验证策略

### 单元测试

| 模块 | 测试 | 数量 |
|------|------|------|
| Axi4ToAxiLite4 | 写穿透、读穿透、burst断言 | 3 |
| Axi4SimpleArbiter | DBus写优先、IBus读、交替访问、公平性(连续DBus后IBus获授权) | 4 |

### 集成测试

| 测试 | 方式 | 描述 |
|------|------|------|
| CPU启动取指 | hex预加载 | RiscvSram预置NOP指令→验证axiMaster有AR请求到0x0区间 |
| CPU执行MMIO写 | hex预加载 | 简单汇编写0x80000000→验证axiMaster输出正确AW/W |
| 中断响应 | hex预加载 | 预置中断向量→触发irq→验证PC跳转 |
| 复位后取指地址 | 无固件 | 验证首个AR请求地址=0x00000000（resetVector） |

### 验收标准

1. Axi4ToAxiLite4: 写读穿透正确，burst=0断言不触发
2. Axi4SimpleArbiter: DBus优先仲裁，连续4次后IBus获授权
3. RiscvSubsystem: VexRiscv从地址0取指，axiMaster输出AR请求
4. 全部cocotb测试通过 + 已有模块回归不破坏
